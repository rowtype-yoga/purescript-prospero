-- | Prospero served on Go with resolvers in `Mog`: the queries `test/Server.purs` sends a Fastify
-- | server, sent to a yoga-http-mog server with the same answers, what Go adds (goroutines per
-- | field, the request's Go context, variant errors), and a graphql-ws conversation over a real
-- | go-websocket connection.
module Test.Go.Main where

import Prelude

import Control.Monad.Error.Class (throwError)
import Control.Monad.Reader (asks)
import Data.DateTime.Instant (unInstant)
import Data.Either (Either(..))
import Data.Foldable (for_)
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype, unwrap)
import Data.String (Pattern(..), contains)
import Data.Time.Duration (Milliseconds(..))
import Data.Variant (inj)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Exception as Exn
import Effect.Now (now)
import Effect.Ref (Ref)
import Go.IO (IO, threadDelay, throwIO, toAff)
import Go.IO.Context (Context, background)
import Go.Net.HTTP (Address(..), Method(..), Response, URL(..), clientRequest, responseBody, responseHeader, send, serverAddress, shutdown, start)
import Go.Net.HTTP as HTTP
import Go.Net.WebSocket (CloseReason(..), Message(..), Subprotocol(..), defaultDialOptions, dialWith, normalClosure)
import Go.Net.WebSocket as Socket
import Prospero (class IsGql, GraphQL, Object, mkGraphQL)
import Prospero.GoHTTP (RequestHeaders, ResponseHeaders, defaultGraphQLOptions, graphQLWebSocket, serveGraphQL, serveGraphQLWith)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual, shouldSatisfy)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)
import Type.Proxy (Proxy(..))
import Yoga.HTTP.Mog (Host(..), Port(..), closeAff, createServer, defaultServerOptions, listenAff)
import Mog (Mog, mog)

main :: Effect Unit
main = launchAff_ do
  server <- createServer defaultServerOptions # liftEffect
  serveGraphQL schema { greeting: "hi" } server # liftEffect
  bound <- listenAff { host: Host "127.0.0.1", port: Port 0 } server
  withoutSandbox <- createServer defaultServerOptions # liftEffect
  serveGraphQLWith defaultGraphQLOptions { sandbox = false } schema { greeting: "hi" } withoutSandbox # liftEffect
  boundWithoutSandbox <- listenAff { host: Host "127.0.0.1", port: Port 0 } withoutSandbox
  runSpec [ consoleReporter ] do
    spec ("http://127.0.0.1:" <> showPort bound.port)
    sandboxSpec ("http://127.0.0.1:" <> showPort bound.port) ("http://127.0.0.1:" <> showPort boundWithoutSandbox.port)
  closeAff server
  closeAff withoutSandbox
  where
  showPort (Port port) = show port

spec :: String -> Spec Unit
spec address = do
  describe "GraphQL Server (Go, Mog)" do
    it "serves a simple query" do
      post address """{"query":"{ hello }"}""" >>= shouldEqual """{"data":{"hello":"world"}}"""

    it "serves a query with arguments" do
      post address """{"query":"{ character(name: \"Alice\") { name age } }"}"""
        >>= shouldEqual """{"data":{"character":{"name":"Alice","age":30}}}"""

    it "serves a list query" do
      post address """{"query":"{ characters { name } }"}"""
        >>= shouldEqual """{"data":{"characters":[{"name":"Alice"},{"name":"Bob"}]}}"""

    it "serves a query with variables" do
      post address """{"query":"query($n: String!) { character(name: $n) { name } }","variables":{"n":"Bob"}}"""
        >>= shouldEqual """{"data":{"character":{"name":"Bob"}}}"""

    it "returns error for invalid query" do
      response <- post address """{"query":"{ invalid !@# }"}"""
      contains (Pattern "errors") response `shouldEqual` true

    it "serves introspection __typename" do
      post address """{"query":"{ __typename }"}""" >>= shouldEqual """{"data":{"__typename":"Query"}}"""

    it "serves a GET query" do
      fetchText (clientRequest (Method "GET") (URL (address <> "/graphql?query=%7B%20hello%20%7D")))
        >>= shouldEqual """{"data":{"hello":"world"}}"""

    it "answers a body that is not JSON with 400" do
      post address "not json" >>= shouldEqual """{"errors":[{"message":"Missing request body"}]}"""

    it "gives resolvers the context, with the request's goContext" do
      post address """{"query":"{ greeting hasGoContext }"}"""
        >>= shouldEqual """{"data":{"greeting":"hi","hasGoContext":true}}"""

    it "gives resolvers the request's headers" do
      postWithHeader address "Authorization" "Bearer abc" """{"query":"{ authorization }"}"""
        >>= shouldEqual """{"data":{"authorization":"Bearer abc"}}"""
      post address """{"query":"{ authorization }"}"""
        >>= shouldEqual """{"data":{"authorization":null}}"""

    it "gives resolvers the request's cookies" do
      postWithHeader address "Cookie" "theme=dark; session=abc" """{"query":"{ session }"}"""
        >>= shouldEqual """{"data":{"session":"abc"}}"""
      post address """{"query":"{ session }"}"""
        >>= shouldEqual """{"data":{"session":null}}"""

    it "sends the headers resolvers set with the answer" do
      answer <- answerTo address """{"query":"{ remembered }"}"""
      answer.body `shouldEqual` """{"data":{"remembered":true}}"""
      answer.setCookie `shouldEqual` Just "session=abc; Path=/; HttpOnly"

    it "answers a variant a resolver throws as a GraphQL error" do
      post address """{"query":"{ notFound }"}"""
        >>= shouldEqual """{"data":null,"errors":[{"message":"no such thing"}]}"""

    it "answers an exception a resolver throws as a GraphQL error" do
      post address """{"query":"{ broken }"}"""
        >>= shouldEqual """{"data":null,"errors":[{"message":"the resolver broke"}]}"""

    it "resolves the fields of an object at the same time, each on a goroutine of its own" do
      started <- millisecondsNow
      response <- post address """{"query":"{ slowA slowB slowC }"}"""
      finished <- millisecondsNow
      response `shouldEqual` """{"data":{"slowA":"a","slowB":"b","slowC":"c"}}"""
      (finished - started) `shouldSatisfy` (_ < 2.0 * slowMilliseconds)

  describe "graphql-ws (Go, Mog)" do
    it "acknowledges, answers a query and completes it over a websocket" do
      messages <- graphQLWSConversation
        [ """{"type":"connection_init"}"""
        , """{"type":"subscribe","id":"1","payload":{"query":"{ hello }"}}"""
        ]
        3
      messages `shouldEqual`
        [ """{"type":"connection_ack"}"""
        , """{"type":"next","payload":{"data":{"hello":"world"}},"id":"1"}"""
        , """{"type":"complete","id":"1"}"""
        ]

    it "answers ping with pong" do
      graphQLWSConversation [ """{"type":"ping"}""" ] 1 >>= shouldEqual [ """{"type":"pong"}""" ]

newtype Character = Character { name :: String, age :: Int }

sandboxSpec :: String -> String -> Spec Unit
sandboxSpec address addressWithoutSandbox = describe "Apollo Sandbox (Go)" do
  it "shows the Sandbox to a browser that opens /graphql" do
    page <- fetchText (fromABrowser address "/graphql")
    page `shouldSatisfy` contains (Pattern "@apollo/sandbox@2.7.4/+esm")
    page `shouldSatisfy` contains (Pattern "initialEndpoint: location.origin + \"/graphql\"")

  it "still answers a GET query from a browser-less client with JSON" do
    fetchText (clientRequest (Method "GET") (URL (address <> "/graphql?query=%7B%20hello%20%7D")))
      >>= shouldEqual """{"data":{"hello":"world"}}"""

  it "shows no page when the Sandbox is off" do
    answer <- fetchText (fromABrowser addressWithoutSandbox "/graphql")
    answer `shouldEqual` """{"errors":[{"message":"Missing query parameter"}]}"""

  it "still answers queries when the Sandbox is off" do
    post addressWithoutSandbox """{"query":"{ hello }"}""" >>= shouldEqual """{"data":{"hello":"world"}}"""
  where
  fromABrowser base path = (clientRequest (Method "GET") (URL (base <> path)))
    { headers = [ { name: HTTP.HeaderName "accept", value: HTTP.HeaderValue "text/html,application/xhtml+xml" } ] }

derive instance Newtype Character _
instance IsGql Object "Character" Character

type Resolver = Mog { greeting :: String, goContext :: Ref Context, requestHeaders :: RequestHeaders, responseHeaders :: ResponseHeaders } (notFound :: String, wrongArgumentType :: String)

schema :: forall gql. GraphQL Resolver gql
schema = mkGraphQL
  { characters: pure [ alice, bob ] :: Resolver (Array Character)
  , character: (\{ name } -> pure (characterNamed name)) :: { name :: String } -> Resolver (Maybe Character)
  , hello: pure "world" :: Resolver String
  , greeting: asks _.greeting :: Resolver String
  , hasGoContext: asks _.goContext $> true :: Resolver Boolean
  , authorization: asks (\{ requestHeaders } -> requestHeaders.header "Authorization") :: Resolver (Maybe String)
  , session: asks (\{ requestHeaders } -> requestHeaders.cookie "session") :: Resolver (Maybe String)
  , remembered: (asks _.responseHeaders >>= \{ set } -> mog (set "Set-Cookie" "session=abc; Path=/; HttpOnly") $> true) :: Resolver Boolean
  , notFound: throwError (inj (Proxy :: _ "notFound") "no such thing") :: Resolver String
  , broken: mog (throwIO (Exn.error "the resolver broke")) :: Resolver String
  , slowA: mog (slowly "a") :: Resolver String
  , slowB: mog (slowly "b") :: Resolver String
  , slowC: mog (slowly "c") :: Resolver String
  }
  where
  alice = Character { name: "Alice", age: 30 }
  bob = Character { name: "Bob", age: 25 }
  characterNamed = case _ of
    "Alice" -> Just alice
    "Bob" -> Just bob
    _ -> Nothing

slowMilliseconds :: Number
slowMilliseconds = 200.0

slowly :: String -> IO String
slowly answer = threadDelay (Milliseconds slowMilliseconds) $> answer

millisecondsNow :: Aff Number
millisecondsNow = liftEffect now <#> unInstant >>> unwrap

post :: String -> String -> Aff String
post address body = fetchText
  ((clientRequest (Method "POST") (URL (address <> "/graphql")))
    { body = body, headers = [ { name: HTTP.HeaderName "content-type", value: HTTP.HeaderValue "application/json" } ] }
  )

postWithHeader :: String -> String -> String -> String -> Aff String
postWithHeader address name value body = fetchText
  ((clientRequest (Method "POST") (URL (address <> "/graphql")))
    { body = body
    , headers =
        [ { name: HTTP.HeaderName "content-type", value: HTTP.HeaderValue "application/json" }
        , { name: HTTP.HeaderName name, value: HTTP.HeaderValue value }
        ]
    }
  )

-- | The body of the answer to a POST, and its `Set-Cookie` header.
answerTo :: String -> String -> Aff { body :: String, setCookie :: Maybe String }
answerTo address body = toAff (send request) <#> case _ of
  Left _ -> { body: "request failed", setCookie: Nothing }
  Right response -> { body: responseBody response, setCookie: responseHeader (HTTP.HeaderName "Set-Cookie") response <#> \(HTTP.HeaderValue value) -> value }
  where
  request = (clientRequest (Method "POST") (URL (address <> "/graphql")))
    { body = body, headers = [ { name: HTTP.HeaderName "content-type", value: HTTP.HeaderValue "application/json" } ] }

fetchText :: HTTP.ClientRequest -> Aff String
fetchText request = toAff (send request) >>= case _ of
  Left _ -> pure "request failed"
  Right response -> pure (responseBody response)

-- | Sends each message over a graphql-ws connection to a go-http server that answers with
-- | `graphQLWebSocket`, and answers the first `count` text messages the server sends back.
graphQLWSConversation :: Array String -> Int -> Aff (Array String)
graphQLWSConversation outgoing count = do
  started <- start (Address "127.0.0.1:0") (\_ -> pure webSocket) # liftEffect
  case started of
    Left _ -> fail "could not start the websocket server" $> []
    Right server -> do
      let Address address = serverAddress server
      received <- toAff do
        dialed <- dialWith defaultDialOptions { subprotocols = [ Subprotocol "graphql-transport-ws" ] } background (URL ("ws://" <> address <> "/"))
        case dialed of
          Left _ -> pure []
          Right connection -> do
            for_ outgoing \message -> Socket.sendText connection message
            answers <- receiveTexts connection count []
            _ <- Socket.close normalClosure (CloseReason "done") connection
            pure answers
      toAff (shutdown server)
      pure received
  where
  webSocket :: Response
  webSocket = graphQLWebSocket schema { greeting: "hi" } (\_ -> pure (pure unit))

  receiveTexts connection remaining answers
    | remaining <= 0 = pure answers
    | otherwise = Socket.receive connection >>= case _ of
        Right (Text text) -> receiveTexts connection (remaining - 1) (answers <> [ text ])
        Right (Binary _) -> receiveTexts connection remaining answers
        Left _ -> pure answers
