-- | Prospero served on Go: the queries `test/Server.purs` sends a Fastify server, sent to a
-- | yoga-go-http-om server with the same answers, and a graphql-ws conversation over a real
-- | go-websocket connection.
module Test.Go.Main where

import Prelude

import Data.Either (Either(..))
import Data.Foldable (for_)
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.String (Pattern(..), contains)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Effect.Exception as Exn
import Go.IO (toAff)
import Go.Net.HTTP (Address(..), Method(..), URL(..), clientRequest, responseBody, send, serverAddress, shutdown, start)
import Go.Net.HTTP as HTTP
import Go.Net.WebSocket (CloseReason(..), Message(..), Subprotocol(..), defaultDialOptions, dialWith, normalClosure)
import Go.Net.WebSocket as Socket
import Go.IO.Context (background)
import Prospero (class IsGql, GraphQL, Object, mkGraphQL)
import Prospero.GoHTTP (graphQLWS, runServeGraphQL)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)
import Yoga.Go.HTTP.Om (Host(..), Port(..), closeAff, createServer, defaultServerOptions, listenAff)
import Yoga.Om (Om, runOm)

-- | One server for every HTTP spec: yoga-go-http-om's `createServer` is a pure function of its
-- | options, so on Go two calls with the same options are the same server, whose `/graphql` route
-- | could be registered only once.
main :: Effect Unit
main = launchAff_ do
  server <- createServer defaultServerOptions # liftEffect
  runServeGraphQL schema {} handleErrors server # liftEffect
  bound <- listenAff { host: Host "127.0.0.1", port: Port 0 } server
  runSpec [ consoleReporter ] (spec ("http://127.0.0.1:" <> showPort bound.port))
  closeAff server
  where
  showPort (Port port) = show port

spec :: String -> Spec Unit
spec address = do
  describe "GraphQL Server (Go)" do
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

  describe "graphql-ws (Go)" do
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

derive instance Newtype Character _
instance IsGql Object "Character" Character

type Errs = (wrongArgumentType :: String)

type Queries ctx errs =
  { characters :: Om ctx errs (Array Character)
  , character :: { name :: String } -> Om ctx errs (Maybe Character)
  , hello :: Om ctx errs String
  }

queries :: forall ctx errs. Queries ctx errs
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

schema :: forall gql. GraphQL {} Errs gql
schema = mkGraphQL (queries :: Queries {} Errs)

handleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \error -> throwException error # liftEffect
  , wrongArgumentType: \error -> throwException (Exn.error error) # liftEffect
  }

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
-- | `graphQLWS`, and answers the first `count` text messages the server sends back.
graphQLWSConversation :: Array String -> Int -> Aff (Array String)
graphQLWSConversation outgoing count = do
  started <- start (Address "127.0.0.1:0") (\_ -> pure (graphQLWS schema runTest (\_ -> pure (pure unit)))) # liftEffect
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

runTest :: forall a. Om {} Errs a -> Aff a
runTest = runOm {} handleErrors
