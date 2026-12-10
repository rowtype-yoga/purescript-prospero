module Test.Server
  ( serverSpec
  ) where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.String (contains, Pattern(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Fetch (Method(..), fetch)
import Effect.Exception as Exn
import Prospero (class IsGql, Object, GraphQL, mkGraphQL, runServeGraphQL)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om)

-- Domain types

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }

-- Resolvers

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

-- Schema

schema :: forall gql. GraphQL (Om {} Errs) gql
schema = mkGraphQL (queries :: Queries {} Errs)

handleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  }

-- Server

startServer :: Effect F.Fastify
startServer = do
  server <- F.fastify {}
  server # runServeGraphQL schema {} handleErrors
  pure server

-- Integration tests

serverSpec :: Spec Unit
serverSpec =
  describe "GraphQL Server (Fastify)" do
    it "serves a simple query" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ hello }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"hello":"world"}}"""

    it "serves a query with arguments" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ character(name: \"Alice\") { name age } }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"character":{"name":"Alice","age":30}}}"""

    it "serves a list query" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ characters { name } }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"characters":[{"name":"Alice"},{"name":"Bob"}]}}"""

    it "serves a query with variables" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"query($n: String!) { character(name: $n) { name } }","variables":{"n":"Bob"}}"""
      F.close server
      resp `shouldEqual` """{"data":{"character":{"name":"Bob"}}}"""

    it "returns error for invalid query" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ invalid !@# }"}"""
      F.close server
      contains (Pattern "errors") resp `shouldEqual` true

    it "serves introspection __typename" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ __typename }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"__typename":"Query"}}"""

    it "serves a GET query" do
      server <- liftEffect startServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpGet (address <> "/graphql?query=%7B%20hello%20%7D")
      F.close server
      resp `shouldEqual` """{"data":{"hello":"world"}}"""

httpPost :: String -> String -> Aff String
httpPost url body = do
  { text } <- fetch url { method: POST, body, headers: { "Content-Type": "application/json" } }
  text

httpGet :: String -> Aff String
httpGet url = do
  { text } <- fetch url {}
  text
