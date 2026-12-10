module Test.BunServer
  ( bunServerSpec
  ) where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.String (contains, Pattern(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Fetch (Method(..), fetch) as Fetch
import Prospero.Bun as Bun
import Prospero.Metadata (class IsGql, Object)
import Prospero.RootResolver (GraphQL, mkGraphQL)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)
import Yoga.Bun.HTTP as BunHTTP
import Yoga.Om (Om, runOm)

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }

type Errs = (wrongArgumentType :: String)

type Queries ctx errs =
  { characters :: Om ctx errs (Array Character)
  , character :: { name :: String } -> Om ctx errs (Maybe Character)
  , hello :: Om ctx errs String
  }

queries :: forall ctx errs. Queries ctx errs
queries =
  { characters: pure [ alice, bob ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        _ -> Nothing
  , hello: pure "world"
  }

schema :: forall gql. GraphQL (Om {} Errs) gql
schema = mkGraphQL (queries :: Queries {} Errs)

handleErrors :: forall a. { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  }

startServer :: Effect { port :: Int, stop :: Aff Unit }
startServer = do
  let run :: forall a. Om {} Errs a -> Aff a
      run om = runOm {} handleErrors om
  server <- Bun.serve schema run (\_ -> pure (pure unit)) { port: 0 }
  pure { port: server.port, stop: server.stop BunHTTP.ForceTerminateAllOpenConnections }

bunServerSpec :: Spec Unit
bunServerSpec =
  describe "GraphQL Server (Bun)" do
    it "serves a simple query" do
      server <- liftEffect startServer
      resp <- httpPost ("http://localhost:" <> show server.port <> "/graphql") """{"query":"{ hello }"}"""
      server.stop
      resp `shouldEqual` """{"data":{"hello":"world"}}"""

    it "serves a query with arguments" do
      server <- liftEffect startServer
      resp <- httpPost ("http://localhost:" <> show server.port <> "/graphql") """{"query":"{ character(name: \"Alice\") { name age } }"}"""
      server.stop
      resp `shouldEqual` """{"data":{"character":{"name":"Alice","age":30}}}"""

    it "serves a list query" do
      server <- liftEffect startServer
      resp <- httpPost ("http://localhost:" <> show server.port <> "/graphql") """{"query":"{ characters { name } }"}"""
      server.stop
      resp `shouldEqual` """{"data":{"characters":[{"name":"Alice"},{"name":"Bob"}]}}"""

    it "serves a query with variables" do
      server <- liftEffect startServer
      resp <- httpPost ("http://localhost:" <> show server.port <> "/graphql") """{"query":"query($n: String!) { character(name: $n) { name } }","variables":{"n":"Bob"}}"""
      server.stop
      resp `shouldEqual` """{"data":{"character":{"name":"Bob"}}}"""

    it "returns error for invalid query" do
      server <- liftEffect startServer
      resp <- httpPost ("http://localhost:" <> show server.port <> "/graphql") """{"query":"{ invalid !@# }"}"""
      server.stop
      contains (Pattern "errors") resp `shouldEqual` true

    it "serves introspection __typename" do
      server <- liftEffect startServer
      resp <- httpPost ("http://localhost:" <> show server.port <> "/graphql") """{"query":"{ __typename }"}"""
      server.stop
      resp `shouldEqual` """{"data":{"__typename":"Query"}}"""

    it "serves a GET query" do
      server <- liftEffect startServer
      resp <- httpGet ("http://localhost:" <> show server.port <> "/graphql?query=%7B%20hello%20%7D")
      server.stop
      resp `shouldEqual` """{"data":{"hello":"world"}}"""

httpPost :: String -> String -> Aff String
httpPost url body = do
  { text } <- Fetch.fetch url { method: Fetch.POST, body, headers: { "Content-Type": "application/json" } }
  text

httpGet :: String -> Aff String
httpGet url = do
  { text } <- Fetch.fetch url {}
  text
