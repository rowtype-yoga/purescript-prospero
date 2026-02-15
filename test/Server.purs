module Test.Server
  ( serverSpec
  ) where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Promise (Promise)
import Promise.Aff (toAffE)
import Prospero.Fastify as PF
import Prospero.Metadata (class IsGql, GqlObjectKind)
import Prospero.RootResolver (Schema, mkSchema)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)

import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, runOm)

-- Domain types

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql GqlObjectKind "Character" Character

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }

-- Resolvers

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

schema :: forall gql. Schema {} () gql
schema = mkSchema (queries :: Queries {} ())

runOm' :: forall a. Om {} () a -> Aff a
runOm' = runOm {} { exception: \err -> liftEffect (throwException err) }

-- Server

startServer :: Effect F.Fastify
startServer = do
  server <- F.fastify {}
  PF.serveGraphQL schema runOm' server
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
      resp `shouldEqual` """{"data":{"character":{"age":30,"name":"Alice"}}}"""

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
      assertContains "errors" resp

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
httpPost url body = httpPostImpl url body # toAffE

httpGet :: String -> Aff String
httpGet url = httpGetImpl url # toAffE

assertContains :: String -> String -> Aff Unit
assertContains needle haystack = assertContainsImpl needle haystack # toAffE

foreign import httpPostImpl :: String -> String -> Effect (Promise String)
foreign import httpGetImpl :: String -> Effect (Promise String)
foreign import assertContainsImpl :: String -> String -> Effect (Promise Unit)
