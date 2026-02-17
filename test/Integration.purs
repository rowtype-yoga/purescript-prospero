module Test.Integration
  ( integrationSpec
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.String (contains, Pattern(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Fetch (Method(..), fetch) as Fetch
import Prospero.Client (Selection(..), QueryResult(..), query, runQuery, runSelection) as Client
import Prospero.Fastify (runSimple, serveGraphQL)
import Prospero.Federation (EntityResolvers)
import Prospero.GqlQuery (GqlQuery)
import Prospero.InputValue (InputValue(..)) as IV
import Prospero.Metadata (class IsGql, Object)
import Prospero.RootResolver (Schema, makeSchema, withMutations, withFederation)
import Prospero.SDL (toSDL, federationSDL)
import Prospero.Schema (resolve)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om)

-- Domain types

newtype User = User { name :: String, email :: String }

derive instance Newtype User _
instance IsGql Object "User" User

-- Shared GqlQuery schema — used by both client and server

type Queries =
  { users :: GqlQuery Unit (Array User)
  , user :: GqlQuery { name :: String } (Maybe User)
  , greeting :: GqlQuery Unit String
  }

type Mutations =
  { createUser :: { name :: String, email :: String } -> Om {} () String
  }

-- Schema construction

integrationSchema :: forall gql. Schema {} () gql
integrationSchema = makeSchema @Queries
  { users: pure [ User { name: "Alice", email: "alice@test.com" }, User { name: "Bob", email: "bob@test.com" } ]
  , user: \{ name } -> pure case name of
      "Alice" -> Just (User { name: "Alice", email: "alice@test.com" })
      "Bob" -> Just (User { name: "Bob", email: "bob@test.com" })
      _ -> Nothing
  , greeting: pure "Hello, world!"
  }

type IntegrationMutations ctx errs =
  { createUser :: { name :: String, email :: String } -> Om ctx errs String
  }

schemaWithMutations :: forall gql. Schema {} () gql
schemaWithMutations = integrationSchema
  # withMutations
      ( { createUser: \{ name, email } -> pure ("Created " <> name <> " <" <> email <> ">")
        } :: IntegrationMutations {} ()
      )

federatedIntegrationSchema :: forall gql. Schema {} () gql
federatedIntegrationSchema = do
  let
    resolvers :: EntityResolvers {} ()
    resolvers = Map.fromFoldable
      [ "User" /\
          { keys: [ "name" ]
          , resolver: \rep -> case Map.lookup "name" rep of
              Just (IV.InputString n) ->
                resolve @{} @() (User { name: n, email: n <> "@resolved.com" })
              _ -> PureStep NullValue
          }
      ]
  integrationSchema # withFederation resolvers

-- Servers

startIntegrationServer :: Effect F.Fastify
startIntegrationServer = do
  server <- F.fastify {}
  serveGraphQL integrationSchema runSimple server
  pure server

startMutationServer :: Effect F.Fastify
startMutationServer = do
  server <- F.fastify {}
  serveGraphQL schemaWithMutations runSimple server
  pure server

startFederatedServer :: Effect F.Fastify
startFederatedServer = do
  server <- F.fastify {}
  serveGraphQL federatedIntegrationSchema runSimple server
  pure server

-- Spec

integrationSpec :: Spec Unit
integrationSpec = describe "Integration (end-to-end)" do

  describe "GqlQuery → makeSchema → Fastify → Client" do
    it "client queries scalar field" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      result <- Client.runQuery @Queries @"greeting" (address <> "/graphql")
      F.close server
      case result of
        Client.Success d -> d.greeting `shouldEqual` "Hello, world!"
        _ -> fail "expected Success"

    it "client queries list with nested fields" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      result <- Client.runQuery @Queries @"users { name email }" (address <> "/graphql")
      F.close server
      case result of
        Client.Success d -> do
          Array.length d.users `shouldEqual` 2
          (map _.name d.users) `shouldEqual` [ "Alice", "Bob" ]
          (map _.email d.users) `shouldEqual` [ "alice@test.com", "bob@test.com" ]
        _ -> fail "expected Success"

    it "client queries field with arguments via raw HTTP" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ user(name: \"Alice\") { name email } }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"user":{"name":"Alice","email":"alice@test.com"}}}"""

    it "client gets null for missing entity" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ user(name: \"Nobody\") { name } }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"user":null}}"""

    it "invalid query returns Failure via client" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      result <- Client.runSelection (address <> "/graphql")
        (Client.Selection "{ !bad syntax }" :: Client.Selection Unit { greeting :: String })
      F.close server
      case result of
        Client.Failure _ -> pure unit
        _ -> fail "expected Failure"

    it "GET request with query param works" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpGet (address <> "/graphql?query=%7B%20greeting%20%7D")
      F.close server
      resp `shouldEqual` """{"data":{"greeting":"Hello, world!"}}"""

    it "introspection via client returns __typename" do
      server <- liftEffect startIntegrationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ __typename }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"__typename":"Query"}}"""

  describe "Mutations end-to-end" do
    it "executes mutation via HTTP POST" do
      server <- liftEffect startMutationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"mutation { createUser(name: \"Eve\", email: \"eve@test.com\") }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"createUser":"Created Eve <eve@test.com>"}}"""

    it "queries still work alongside mutations" do
      server <- liftEffect startMutationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ greeting }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"greeting":"Hello, world!"}}"""

    it "mutation with variables" do
      server <- liftEffect startMutationServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql")
        """{"query":"mutation($n: String!, $e: String!) { createUser(name: $n, email: $e) }","variables":{"n":"Zoe","e":"zoe@test.com"}}"""
      F.close server
      resp `shouldEqual` """{"data":{"createUser":"Created Zoe <zoe@test.com>"}}"""

  describe "Federation end-to-end" do
    it "_service SDL includes @key directive" do
      server <- liftEffect startFederatedServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ _service { sdl } }"}"""
      F.close server
      (contains (Pattern "@key") resp) `shouldEqual` true

    it "_entities resolves user by key" do
      server <- liftEffect startFederatedServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql")
        """{"query":"query($reps: [_Any!]!) { _entities(representations: $reps) { ... on User { name email } } }","variables":{"reps":[{"__typename":"User","name":"Alice"}]}}"""
      F.close server
      (contains (Pattern "Alice") resp) `shouldEqual` true

    it "normal queries work alongside federation" do
      server <- liftEffect startFederatedServer
      address <- F.listen { port: F.Port 0 } server
      resp <- httpPost (address <> "/graphql") """{"query":"{ greeting }"}"""
      F.close server
      resp `shouldEqual` """{"data":{"greeting":"Hello, world!"}}"""

  describe "SDL from GqlQuery schema" do
    it "generates correct SDL for query types" do
      let sdl = toSDL integrationSchema
      (contains (Pattern "type Query") sdl) `shouldEqual` true
      (contains (Pattern "greeting: String!") sdl) `shouldEqual` true
      (contains (Pattern "users: [User!]!") sdl) `shouldEqual` true
      (contains (Pattern "user(name: String!): User") sdl) `shouldEqual` true

    it "generates correct SDL for User type" do
      let sdl = toSDL integrationSchema
      (contains (Pattern "type User") sdl) `shouldEqual` true
      (contains (Pattern "name: String!") sdl) `shouldEqual` true
      (contains (Pattern "email: String!") sdl) `shouldEqual` true

    it "SDL includes mutation type when added" do
      let sdl = toSDL schemaWithMutations
      (contains (Pattern "type Mutation") sdl) `shouldEqual` true
      (contains (Pattern "createUser") sdl) `shouldEqual` true

    it "federation SDL includes extend schema" do
      let sdl = federationSDL federatedIntegrationSchema
      (contains (Pattern "extend schema @link") sdl) `shouldEqual` true
      (contains (Pattern "@key(fields: \"name\")") sdl) `shouldEqual` true

-- HTTP helpers

httpPost :: String -> String -> Aff String
httpPost url body = do
  { text } <- Fetch.fetch url { method: Fetch.POST, body, headers: { "Content-Type": "application/json" } }
  text

httpGet :: String -> Aff String
httpGet url = do
  { text } <- Fetch.fetch url {}
  text
