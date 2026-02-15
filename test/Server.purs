module Test.Server
  ( serverSpec
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\), type (/\))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Foreign (Foreign, unsafeToForeign)
import Promise (Promise)
import Promise.Aff (toAffE)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.Metadata (GqlName)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema, mkSchema)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)
import Type.Function (type (#))
import Unsafe.Coerce (unsafeCoerce)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, runOm)

-- ============================================================
-- Example: Building a GraphQL server with Prospero + Fastify
-- ============================================================

-- Step 1: Define your domain types

type Character = { name :: String, age :: Int } # GqlName "Character"

alice :: Character
alice = unsafeCoerce { name: "Alice", age: 30 }

bob :: Character
bob = unsafeCoerce { name: "Bob", age: 25 }

-- Step 2: Define your resolvers as a record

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

-- Step 3: Build the schema (once, at startup)

type Ctx = {}

type Errs :: Row Type
type Errs = ()

schema :: forall gql. Schema Ctx Errs gql
schema = mkSchema (queries :: Queries Ctx Errs)

-- Step 4: Wire up a Fastify POST /graphql endpoint

startServer :: Effect F.Fastify
startServer = do
  server <- F.fastify {}
  F.post (F.RouteURL "/graphql") handler server
  pure server
  where
  handler req reply = do
    bodyForeign <- F.body req # liftEffect
    case bodyForeign of
      Nothing -> do
        _ <- F.status (F.StatusCode 400) reply # liftEffect
        F.sendJson (unsafeToForeign { errors: [ { message: "Missing request body" } ] }) reply
      Just b -> do
        let decoded = Http.decodeRequest (foreignToResponseValue b)
        case decoded of
          Left err -> do
            _ <- F.status (F.StatusCode 400) reply # liftEffect
            F.sendJson (unsafeToForeign { errors: [ { message: err } ] }) reply
          Right req' -> do
            resp <- runServerOm $ Http.executeRequest schema req'
            F.sendJson (responseValueToForeign (GE.responseToResponseValue resp)) reply

runServerOm :: forall a. Om Ctx Errs a -> Aff a
runServerOm = runOm {} { exception: \err -> liftEffect (throwException err) }

-- ============================================================
-- ResponseValue <-> Foreign conversion
-- ============================================================

responseValueToForeign :: ResponseValue -> Foreign
responseValueToForeign = case _ of
  StringValue s -> unsafeToForeign s
  IntValue i -> unsafeToForeign i
  NumberValue n -> unsafeToForeign n
  BooleanValue b -> unsafeToForeign b
  EnumValue s -> unsafeToForeign s
  NullValue -> jsNull
  ListValue arr -> unsafeToForeign (map responseValueToForeign arr)
  ObjectValue m -> do
    let entries = Map.toUnfoldable m :: Array (String /\ ResponseValue)
    let pairs = map (\(k /\ v) -> { key: k, value: responseValueToForeign v }) entries
    jsFromEntries pairs

foreign import jsFromEntries :: Array { key :: String, value :: Foreign } -> Foreign

foreign import jsNull :: Foreign

foreignToResponseValue :: Foreign -> ResponseValue
foreignToResponseValue f
  | jsIsNull f = NullValue
  | jsTypeOf f == "string" = StringValue (jsToString f)
  | jsTypeOf f == "number" =
      if jsIsInteger f then IntValue (jsToInt f)
      else NumberValue (jsToNumber f)
  | jsTypeOf f == "boolean" = BooleanValue (jsToBoolean f)
  | jsIsArray f = ListValue (map foreignToResponseValue (jsToArray f))
  | jsTypeOf f == "object" = do
      let ks = jsKeys f
      let entries = map (\k -> k /\ foreignToResponseValue (jsIndex k f)) ks
      ObjectValue (Map.fromFoldable entries)
  | otherwise = NullValue

foreign import jsTypeOf :: Foreign -> String
foreign import jsIsArray :: Foreign -> Boolean
foreign import jsIsNull :: Foreign -> Boolean
foreign import jsIsInteger :: Foreign -> Boolean
foreign import jsKeys :: Foreign -> Array String
foreign import jsIndex :: String -> Foreign -> Foreign
foreign import jsToString :: Foreign -> String
foreign import jsToNumber :: Foreign -> Number
foreign import jsToInt :: Foreign -> Int
foreign import jsToBoolean :: Foreign -> Boolean
foreign import jsToArray :: Foreign -> Array Foreign

-- ============================================================
-- Integration tests
-- ============================================================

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
      resp `shouldEqual` """{"data":{"__typename":"Object"}}"""

httpPost :: String -> String -> Aff String
httpPost url body = httpPostImpl url body # toAffE

assertContains :: String -> String -> Aff Unit
assertContains needle haystack = assertContainsImpl needle haystack # toAffE

foreign import httpPostImpl :: String -> String -> Effect (Promise String)
foreign import assertContainsImpl :: String -> String -> Effect (Promise Unit)
