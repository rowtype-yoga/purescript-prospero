-- | Prospero served on Go: the queries `test/Server.purs` sends a Fastify server, sent to
-- | yoga-go-http-om servers whose resolvers run in `Om` (on `Aff`), in `IO` and in `OmIO`, with the
-- | same answers, and a graphql-ws conversation over a real go-websocket connection for each.
module Test.Go.Main where

import Prelude

import Control.Monad.Error.Class (throwError)
import Control.Monad.Reader (asks)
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
import Effect.Exception (throwException)
import Effect.Exception as Exn
import Effect.Now (now)
import Data.DateTime.Instant (unInstant)
import Effect.Ref as Ref
import Go.IO (IO, threadDelay, toAff)
import Go.IO.Context (Context, background)
import Go.Net.HTTP (Address(..), Method(..), Response, URL(..), clientRequest, responseBody, send, serverAddress, shutdown, start)
import Go.Net.HTTP as HTTP
import Go.Net.WebSocket (CloseReason(..), Message(..), Subprotocol(..), defaultDialOptions, dialWith, normalClosure)
import Go.Net.WebSocket as Socket
import Prospero (class IsGql, GraphQL, Object, mkGraphQL)
import Prospero.GoHTTP (graphQLWS, graphQLWSIO, graphQLWSOmIO, runServeGraphQL, serveGraphQLIO, serveGraphQLOmIO)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual, shouldSatisfy)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)
import Type.Proxy (Proxy(..))
import Yoga.Go.HTTP.Om (Host(..), Port(..), Server, closeAff, createServer, defaultServerOptions, listenAff)
import Yoga.Go.HTTP.OmIO (OmIO, liftIO)
import Yoga.Om (Om, runOm)

main :: Effect Unit
main = launchAff_ do
  omServer <- serving \server -> runServeGraphQL omSchema {} handleErrors server
  ioServer <- serving (serveGraphQLIO ioSchema)
  omIOServer <- serving (serveGraphQLOmIO omIOSchema { greeting: "hi" })
  runSpec [ consoleReporter ] do
    queriesSpec "Om on Aff" omServer.address
    queriesSpec "IO" ioServer.address
    queriesSpec "OmIO" omIOServer.address
    ioSpec ioServer.address
    omIOSpec omIOServer.address
    graphQLWSSpec "Om on Aff" (graphQLWS omSchema runTest (\_ -> pure (pure unit)))
    graphQLWSSpec "IO" (graphQLWSIO ioSchema (\_ -> pure (pure unit)))
    graphQLWSSpec "OmIO" (graphQLWSOmIO omIOSchema { greeting: "hi" } (\_ -> pure (pure unit)))
  for_ [ omServer, ioServer, omIOServer ] \{ server } -> closeAff server

-- | A server answering on a free port, with `/graphql` registered by `register`.
serving :: (Server -> Effect Unit) -> Aff { server :: Server, address :: String }
serving register = do
  server <- createServer defaultServerOptions # liftEffect
  register server # liftEffect
  bound <- listenAff { host: Host "127.0.0.1", port: Port 0 } server
  pure { server, address: "http://127.0.0.1:" <> showPort bound.port }
  where
  showPort (Port port) = show port

queriesSpec :: String -> String -> Spec Unit
queriesSpec monad address = describe ("GraphQL Server (Go, " <> monad <> ")") do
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

ioSpec :: String -> Spec Unit
ioSpec address = describe "GraphQL Server (Go, IO resolvers)" do
  it "resolves the fields of an object at the same time, each on a goroutine of its own" do
    started <- millisecondsNow
    response <- post address """{"query":"{ slowA slowB slowC }"}"""
    finished <- millisecondsNow
    response `shouldEqual` """{"data":{"slowA":"a","slowB":"b","slowC":"c"}}"""
    (finished - started) `shouldSatisfy` (_ < 2.0 * slowMilliseconds)

  it "answers an exception a resolver throws as a GraphQL error" do
    post address """{"query":"{ broken }"}""" >>= shouldEqual """{"data":null,"errors":[{"message":"the resolver broke"}]}"""

omIOSpec :: String -> Spec Unit
omIOSpec address = describe "GraphQL Server (Go, OmIO resolvers)" do
  it "gives resolvers the context, with the request's goContext" do
    post address """{"query":"{ greeting hasGoContext }"}"""
      >>= shouldEqual """{"data":{"greeting":"hi","hasGoContext":true}}"""

  it "answers a variant a resolver throws as a GraphQL error" do
    post address """{"query":"{ notFound }"}""" >>= shouldEqual """{"data":null,"errors":[{"message":"no such thing"}]}"""

  it "resolves the fields of an object at the same time" do
    started <- millisecondsNow
    _ <- post address """{"query":"{ slowA slowB slowC }"}"""
    finished <- millisecondsNow
    (finished - started) `shouldSatisfy` (_ < 2.0 * slowMilliseconds)

graphQLWSSpec :: String -> Response -> Spec Unit
graphQLWSSpec monad response = describe ("graphql-ws (Go, " <> monad <> ")") do
  it "acknowledges, answers a query and completes it over a websocket" do
    messages <- graphQLWSConversation response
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
    graphQLWSConversation response [ """{"type":"ping"}""" ] 1 >>= shouldEqual [ """{"type":"pong"}""" ]

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character

type Errs = (wrongArgumentType :: String)

type Queries m =
  { characters :: m (Array Character)
  , character :: { name :: String } -> m (Maybe Character)
  , hello :: m String
  }

queries :: forall m. Applicative m => Queries m
queries =
  { characters: pure [ alice, bob ]
  , character: \{ name } -> pure case name of
      "Alice" -> Just alice
      "Bob" -> Just bob
      _ -> Nothing
  , hello: pure "world"
  }
  where
  alice = Character { name: "Alice", age: 30 }
  bob = Character { name: "Bob", age: 25 }

omSchema :: forall gql. GraphQL (Om {} Errs) gql
omSchema = mkGraphQL (queries :: Queries (Om {} Errs))

slowMilliseconds :: Number
slowMilliseconds = 200.0

slowly :: String -> IO String
slowly answer = threadDelay (Milliseconds slowMilliseconds) $> answer

ioSchema :: forall gql. GraphQL IO gql
ioSchema = mkGraphQL
  { characters: ioQueries.characters
  , character: ioQueries.character
  , hello: ioQueries.hello
  , slowA: slowly "a"
  , slowB: slowly "b"
  , slowC: slowly "c"
  , broken: (throwError (Exn.error "the resolver broke") :: IO String)
  }
  where
  ioQueries = queries :: Queries IO

type OmIOResolver = OmIO { greeting :: String, goContext :: Ref.Ref Context } (notFound :: String, wrongArgumentType :: String)

omIOSchema :: forall gql. GraphQL OmIOResolver gql
omIOSchema = mkGraphQL
  { characters: omIOQueries.characters
  , character: omIOQueries.character
  , hello: omIOQueries.hello
  , greeting: asks _.greeting :: OmIOResolver String
  , hasGoContext: asks _.goContext $> true :: OmIOResolver Boolean
  , notFound: throwError (inj (Proxy :: _ "notFound") "no such thing") :: OmIOResolver String
  , slowA: liftIO (slowly "a") :: OmIOResolver String
  , slowB: liftIO (slowly "b") :: OmIOResolver String
  , slowC: liftIO (slowly "c") :: OmIOResolver String
  }
  where
  omIOQueries = queries :: Queries OmIOResolver

handleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \error -> throwException error # liftEffect
  , wrongArgumentType: \error -> throwException (Exn.error error) # liftEffect
  }

runTest :: forall a. Om {} Errs a -> Aff a
runTest = runOm {} handleErrors

millisecondsNow :: Aff Number
millisecondsNow = liftEffect now <#> unInstant >>> unwrap

post :: String -> String -> Aff String
post address body = fetchText
  ((clientRequest (Method "POST") (URL (address <> "/graphql")))
    { body = body, headers = [ { name: HTTP.HeaderName "content-type", value: HTTP.HeaderValue "application/json" } ] }
  )

fetchText :: HTTP.ClientRequest -> Aff String
fetchText request = toAff (send request) >>= case _ of
  Left _ -> pure "request failed"
  Right response -> pure (responseBody response)

-- | Sends each message over a graphql-ws connection to a go-http server that answers with
-- | `response`, and answers the first `count` text messages the server sends back.
graphQLWSConversation :: Response -> Array String -> Int -> Aff (Array String)
graphQLWSConversation response outgoing count = do
  started <- start (Address "127.0.0.1:0") (\_ -> pure response) # liftEffect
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
  receiveTexts connection remaining answers
    | remaining <= 0 = pure answers
    | otherwise = Socket.receive connection >>= case _ of
        Right (Text text) -> receiveTexts connection (remaining - 1) (answers <> [ text ])
        Right (Binary _) -> receiveTexts connection remaining answers
        Left _ -> pure answers
