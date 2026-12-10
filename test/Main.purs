module Test.Main where

import Prelude

import Data.Generic.Rep (class Generic)
import Data.Variant (Variant)
import Data.Array as Array
import Data.Map as Map
import Foreign (unsafeToForeign)
import Foreign.Object as Object
import Data.Maybe (Maybe(..), isJust)
import Data.Newtype (class Newtype)
import Data.String.Common (joinWith)
import Data.String as String
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Aff (Aff, launchAff_, delay)
import Data.Time.Duration (Milliseconds(..))
import Effect.Class (liftEffect)
import Prospero.Fastify (runSimple, simpleHandlers, runServeGraphQL)
import Yoga.Fastify.Fastify as F
import Effect.Ref as Ref
import Data.Either (Either(..), isLeft)
import Prospero.Execution (Selection(..), executeStep, field, fieldWithArgs)
import Prospero.InputValue (class FromInputValue, fromInputValue, newtypeFromInputValue, InputValue(InputString, InputInt, InputNumber, InputBoolean, InputEnum, InputList, InputNull), InputError)
import Prospero.InputValue (InputValue(..)) as IV
import Prospero.Parser (parseQuery, parseOperation)
import Prospero.Parser.AST (OperationType(..))
import Prospero.DataLoader as DL
import Prospero.Metadata (class IsGql, Object, Enum, Union, Interface, Scalar, InputObject, Described, Deprecated, Cost, MaxAge, Private, Named, Name, Excluded, described, deprecated, cost, maxAge, private, named, nameType, excluded)
import Type.Function (type (#))
import Prospero.CacheControl as CC
import Prospero.Subscription as Sub
import Prospero.SDL (toSDL, federationSDL)
import Prospero.Schema (resolve, genericFromInputValue)
import Prospero.Scalars (ID(..))
import Prospero.GraphQLError as GE
import Prospero.Validation as V
import Prospero.Wrapper as W
import Prospero.Crypto as Crypto
import Prospero.PersistedQueries as PQ
import Prospero.Tracing as Tracing
import Prospero.GraphQLWS as GQLWS
import Test.FakeWS as FakeWS
import Prospero.Defer as Defer
import Prospero.Upload (Upload(..))
import Prospero.SchemaTransform as ST
import Prospero.Relay as Relay
import Prospero.Directive as Dir
import Prospero.Http as Http
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (GraphQL, graphql, mkGraphQL, mkGraphQL', mkGraphQLWithMutations, mkGraphQLWithSubscriptions, withFederation, executeQuery, executeOperation)
import Prospero.Federation (EntityResolvers)
import Prospero.Step (Step(..))
import Prospero.VariantHelper (tag)
import Test.Spec (describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)
import Yoga.JSON (class WriteForeign, readJSON_)
import Yoga.Om (Om, toOm, inParallel)
import Prospero.GqlQuery (Query, Mutation, Subscription) as Gql
import Prospero.Client (runMutation, mutationSelection) as Client
import Data.Array.NonEmpty as NEA
import Fetch (Method(..), fetch) as Fetch
import Prospero.Client (GqlUnion(..), Selection(..), QueryResult(..), withArgs, selection, subscriptionSelection, subscribe, runQuery, runSelection) as Client
import Effect.Aff.AVar as AVar
import Test.TestWSServer as TWSS
import Test.Server (serverSpec)
import Test.BunServer (bunServerSpec)
import Test.Example (exampleSpec)
import Test.Integration (integrationSpec)
import Prospero.Codegen (generateModule) as Codegen
import Test.Golden as Golden

import Test.Core
import Test.Core as Core

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  Core.spec
  describe "Prospero" do

    describe "Client" do
      it "selects scalar fields" do
        let Client.Selection q = Client.selection @CharacterFields @"name age"
        q `shouldEqual` "{ name age }"

      it "selects a single scalar field" do
        let Client.Selection q = Client.selection @CharacterFields @"name"
        q `shouldEqual` "{ name }"

      it "selects with comma separators" do
        let Client.Selection q = Client.selection @CharacterFields @"name, age"
        q `shouldEqual` "{ name age }"

      it "handles extra whitespace" do
        let Client.Selection q = Client.selection @CharacterFields @"  name ,  age  "
        q `shouldEqual` "{ name age }"

      it "handles tabs in selection" do
        let Client.Selection q = Client.selection @CharacterFields @"name\tage"
        q `shouldEqual` "{ name\tage }"

      it "handles carriage returns in selection" do
        let Client.Selection q = Client.selection @CharacterFields @"name\r\nage"
        q `shouldEqual` "{ name\r\nage }"

      it "handles newlines in arguments" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name:\n$name)\n{\nname\n}"
        q `shouldEqual` "{ character(name:\n$name)\n{\nname\n} }"

      it "handles tabs in arguments" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name:\t$name)\t{\tname\t}"
        q `shouldEqual` "{ character(name:\t$name)\t{\tname\t} }"

      it "selects nested object fields" do
        let Client.Selection q = Client.selection @TeamFields @"members { name age }"
        q `shouldEqual` "{ members { name age } }"

      it "selects nested with partial fields" do
        let Client.Selection q = Client.selection @TeamFields @"name members { name }"
        q `shouldEqual` "{ name members { name } }"

      it "withArgs prepends arguments" do
        let Client.Selection q = Client.withArgs { name: "Alice" } (Client.selection @CharacterFields @"name")
        q `shouldEqual` """(name: "Alice") { name }"""

      it "builds query for root query type" do
        let Client.Selection q = Client.selection @ClientQueries @"characters { name age }"
        q `shouldEqual` "{ characters { name age } }"

      it "builds query for function-typed field" do
        let Client.Selection q = Client.selection @ClientQueries @"character { name }"
        q `shouldEqual` "{ character { name } }"

      it "builds query for scalar root field" do
        let Client.Selection q = Client.selection @ClientQueries @"hello"
        q `shouldEqual` "{ hello }"

      it "runs query against server" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runSelection (address <> "/graphql") {} (Client.selection @ClientQueries @"hello")
        F.close server
        case result of
          Client.Success d -> d.hello `shouldEqual` "world"
          _ -> fail "expected Success"

      it "runs nested query against server" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runSelection (address <> "/graphql") {} (Client.selection @ClientQueries @"characters { name age }")
        F.close server
        case result of
          Client.Success d -> d.characters `shouldEqual` [ { name: "Alice", age: 30 }, { name: "Bob", age: 25 } ]
          _ -> fail "expected Success"

      it "returns errors from server" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runSelection (address <> "/graphql") {} (Client.Selection "{ !invalid }" :: Client.Selection Unit { hello :: String } ())
        F.close server
        case result of
          Client.Failure _ -> pure unit
          _ -> fail "expected Failure"

      it "returns partial data with errors" do
        server <- liftEffect (F.fastify {})
        liftEffect $ F.post (F.RouteURL "/graphql") partialHandler server
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runSelection (address <> "/graphql") {} (Client.selection @ClientQueries @"hello")
        F.close server
        case result of
          Client.PartialSuccess d _ -> d.hello `shouldEqual` "world"
          _ -> fail "expected PartialSuccess"

      it "PartialSuccess carries error messages" do
        server <- liftEffect (F.fastify {})
        liftEffect $ F.post (F.RouteURL "/graphql") partialHandler server
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runSelection (address <> "/graphql") {} (Client.selection @ClientQueries @"hello")
        F.close server
        case result of
          Client.PartialSuccess _ errs ->
            (NEA.head errs).message `shouldEqual` "something broke"
          _ -> fail "expected PartialSuccess"

      it "runQuery works as convenience wrapper" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runQuery @ClientQueries @"hello" (address <> "/graphql") {}
        F.close server
        case result of
          Client.Success d -> d.hello `shouldEqual` "world"
          _ -> fail "expected Success"

      it "runQuery with nested fields" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runQuery @ClientQueries @"characters { name }" (address <> "/graphql") {}
        F.close server
        case result of
          Client.Success d -> (map _.name d.characters) `shouldEqual` [ "Alice", "Bob" ]
          _ -> fail "expected Success"

      it "builds query for Gql.Query with Record args" do
        let Client.Selection q = Client.selection @ClientQueries @"character { name }"
        q `shouldEqual` "{ character { name } }"

      it "selects union with single fragment spread" do
        let Client.Selection q = Client.selection @UnionQueries @"search(term: $term) { ... on Human { name } }"
        q `shouldEqual` "{ search(term: $term) { __typename  ... on Human { name } } }"

      it "selects union with multiple fragment spreads" do
        let Client.Selection q = Client.selection @UnionQueries @"search(term: $term) { ... on Human { name homePlanet } ... on Droid { name primaryFunction } }"
        q `shouldEqual` "{ search(term: $term) { __typename  ... on Human { name homePlanet } ... on Droid { name primaryFunction } } }"

      it "union result is a GqlUnion Variant keyed by type name" do
        let
          _ =
            Client.selection @UnionQueries @"search(term: $term) { ... on Human { homePlanet } ... on Droid { primaryFunction } }"
              :: Client.Selection UnionQueries { search :: Array (Client.GqlUnion (human :: { homePlanet :: String }, droid :: { primaryFunction :: String })) } (term :: String)
        pure unit

      it "union with same-shape branches produces GqlUnion" do
        let
          _ =
            Client.selection @UnionQueries @"search(term: $term) { ... on Human { name } ... on Droid { name } }"
              :: Client.Selection UnionQueries { search :: Array (Client.GqlUnion (human :: { name :: String }, droid :: { name :: String })) } (term :: String)
        pure unit

      it "union with single branch unwraps to plain record" do
        let
          sel =
            Client.selection @UnionQueries @"search(term: $term) { ... on Droid { primaryFunction } }"
              :: Client.Selection UnionQueries { search :: Array { primaryFunction :: String } } (term :: String)
          Client.Selection q = sel
        q `shouldEqual` "{ search(term: $term) { __typename  ... on Droid { primaryFunction } } }"

      it "aliases a scalar field" do
        let Client.Selection q = Client.selection @ClientQueries @"h: hello"
        q `shouldEqual` "{ h: hello }"

      it "aliases a nested field" do
        let Client.Selection q = Client.selection @ClientQueries @"c: characters { name }"
        q `shouldEqual` "{ c: characters { name } }"

      it "aliases a field with args" do
        let Client.Selection q = Client.selection @ClientQueries @"c: character(name: $name) { name }"
        q `shouldEqual` "{ c: character(name: $name) { name } }"

      it "aliases inside nested braces" do
        let Client.Selection q = Client.selection @ClientQueries @"characters { n: name }"
        q `shouldEqual` "{ characters { n: name } }"

      it "alias result uses alias as label" do
        let
          _ =
            Client.selection @ClientQueries @"h: hello"
              :: Client.Selection ClientQueries { h :: String } ()
        pure unit

      it "nested alias result uses alias as label" do
        let
          _ =
            Client.selection @ClientQueries @"c: characters { n: name }"
              :: Client.Selection ClientQueries { c :: Array { n :: String } } ()
        pure unit

      it "alias with args and nested alias" do
        let
          _ =
            Client.selection @ClientQueries @"c: character(name: $n) { a: age }"
              :: Client.Selection ClientQueries { c :: Maybe { a :: Int } } (n :: String)
        pure unit

    describe "Client (literal arguments)" do
      it "string literal argument" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: \"Alice\") { name }"
        q `shouldEqual` "{ character(name: \"Alice\") { name } }"

      it "string literal has no params" do
        let
          _ =
            Client.selection @ClientQueries @"character(name: \"Alice\") { name }"
              :: Client.Selection ClientQueries { character :: Maybe { name :: String } } ()
        pure unit

      it "bareword literal argument (boolean)" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: true) { name }"
        q `shouldEqual` "{ character(name: true) { name } }"

      it "bareword literal argument (null)" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: null) { name }"
        q `shouldEqual` "{ character(name: null) { name } }"

      it "bareword literal argument (number)" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: 42) { name }"
        q `shouldEqual` "{ character(name: 42) { name } }"

      it "bareword literal argument (enum)" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: ACTIVE) { name }"
        q `shouldEqual` "{ character(name: ACTIVE) { name } }"

      it "string literal with union field" do
        let
          _ =
            Client.selection @UnionQueries @"search(term: \"hello\") { ... on Human { name } ... on Droid { primaryFunction } }"
              :: Client.Selection UnionQueries { search :: Array (Client.GqlUnion (human :: { name :: String }, droid :: { primaryFunction :: String })) } ()
        pure unit

      it "string literal with spaces inside" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: \"hello world\") { name }"
        q `shouldEqual` "{ character(name: \"hello world\") { name } }"

      it "literal argument with space before closing paren" do
        let Client.Selection q = Client.selection @ClientQueries @"character(name: true ) { name }"
        q `shouldEqual` "{ character(name: true ) { name } }"

    describe "Client (subscriptionSelection)" do
      it "builds subscription selection string" do
        let Client.Selection q = Client.subscriptionSelection @SubscriptionQueries @"newMessage { text }"
        q `shouldEqual` "{ newMessage { text } }"

      it "infers correct subscription result type" do
        let
          _ =
            Client.subscriptionSelection @SubscriptionQueries @"newMessage { text }"
              :: Client.Selection SubscriptionQueries { newMessage :: { text :: String } } ()
        pure unit

      it "infers subscription with multiple fields" do
        let
          _ =
            Client.subscriptionSelection @SubscriptionQueries @"newMessage { text from }"
              :: Client.Selection SubscriptionQueries { newMessage :: { text :: String, from :: String } } ()
        pure unit

      it "streams data end-to-end via subscribe" do
        source <- Sub.mkEventSource # liftEffect
        subscribedVar <- AVar.empty
        let
          schema = mkGraphQLWithSubscriptions (queries :: Queries Ctx Errs) ({ newMessage: source } :: { newMessage :: Sub.EventSource Message })
          handler info = do
            unsub <- Sub.subscribe source \(Message msg) ->
              info.send (ObjectValue (Object.fromFoldable [ "text" /\ StringValue msg.text, "from" /\ StringValue msg.from ]))
            launchAff_ (void $ AVar.tryPut unit subscribedVar)
            pure unsub
        server <- TWSS.startWSServer (\ws ->
          GQLWS.handleGraphQLWS schema (\action -> launchAff_ (runTestAff action)) handler ws) # liftEffect
        let url = TWSS.wsServerUrl server
        resultVar <- AVar.empty
        unsub <- Client.subscribe @SubscriptionQueries @"newMessage { text }" url {}
          \result -> launchAff_ (void $ AVar.tryPut result resultVar)
        AVar.take subscribedVar
        Sub.emit source (Message { text: "hello world", from: "Alice" }) # liftEffect
        result <- AVar.take resultVar
        unsub # liftEffect
        TWSS.closeWSServer server
        case result of
          Client.Success d -> d.newMessage.text `shouldEqual` "hello world"
          _ -> fail "expected Success"

    describe "Client (graphql @Gql.Query)" do
      it "serves queries via graphql" do
        server <- liftEffect startGqlTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runQuery @ClientQueries @"hello" (address <> "/graphql") {}
        F.close server
        case result of
          Client.Success d -> d.hello `shouldEqual` "world"
          _ -> fail "expected Success"

      it "serves nested queries via graphql" do
        server <- liftEffect startGqlTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runQuery @ClientQueries @"characters { name age }" (address <> "/graphql") {}
        F.close server
        case result of
          Client.Success d -> d.characters `shouldEqual` [ { name: "Alice", age: 30 }, { name: "Bob", age: 25 } ]
          _ -> fail "expected Success"

      it "generates SDL from graphql" do
        let sdl = toSDL gqlTestSchema
        (sdl # contains "type Query") `shouldEqual` true
        (sdl # contains "hello: String!") `shouldEqual` true
        (sdl # contains "characters: [Character!]!") `shouldEqual` true
        (sdl # contains "character(name: String!): Character") `shouldEqual` true

    describe "Client mutations (graphql)" do
      it "runs mutation via runMutation" do
        server <- liftEffect startMutationTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runMutation @MutationSchema @"greet(name: $name)" (address <> "/graphql") { name: "Alice" }
        F.close server
        case result of
          Client.Success d -> d.greet `shouldEqual` "Hello, Alice!"
          Client.Failure errs -> fail (NEA.head errs).message
          _ -> fail "expected Success"

      it "runs mutation with enum parameter" do
        server <- liftEffect startMutationTestServer
        address <- F.listen { port: F.Port 0 } server
        result <- Client.runMutation @MutationSchema @"setEpisode(episode: $episode)" (address <> "/graphql") { episode: Empire }
        F.close server
        case result of
          Client.Success d -> d.setEpisode `shouldEqual` "Empire"
          Client.Failure errs -> fail (NEA.head errs).message
          _ -> fail "expected Success"

    describe "Server error handling" do
      it "returns 400 for missing body" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        { status } <- Fetch.fetch (address <> "/graphql") { method: Fetch.POST, headers: { "Content-Type": "application/json" } }
        F.close server
        status `shouldEqual` 400

      it "returns 400 for GET without query param" do
        server <- liftEffect startTestServer
        address <- F.listen { port: F.Port 0 } server
        { status } <- Fetch.fetch (address <> "/graphql") {}
        F.close server
        status `shouldEqual` 400

    describe "Codegen" do
      let golden = Golden.goldenTest { goldenDir: "test/golden/codegen", diffDir: "test/golden/codegen/diff" }

      golden "scalar" $ Codegen.generateModule "Test.Gen" "scalar Email\ntype Query { hello: String! }"

      golden "enum" $ Codegen.generateModule "Test.Gen" "enum Role { ADMIN EDITOR }\ntype Query { hello: String! }"

      golden "object" $ Codegen.generateModule "Test.Gen" "type User { name: String!, age: Int! }\ntype Query { user: User! }"

      golden "union" $ Codegen.generateModule "Test.Gen" "type Cat { name: String! }\ntype Dog { name: String! }\nunion Animal = Cat | Dog\ntype Query { animal: Animal! }"

      golden "schema" $ Codegen.generateModule "Test.Gen" "type Query { hello: String!, count: Int! }"

      golden "nullable" $ Codegen.generateModule "Test.Gen" "type Query { user: String }"

      golden "list" $ Codegen.generateModule "Test.Gen" "type Query { users: [String!]! }"

      golden "args" $ Codegen.generateModule "Test.Gen" "type Query { user(name: String!): String }"

      golden "module-name" $ Codegen.generateModule "My.Schema" "type Query { hello: String! }"

      golden "input-object" $ Codegen.generateModule "Test.Gen" "input CreateUser { name: String!, email: String! }\ntype Query { hello: String! }"

      golden "mutation" $ Codegen.generateModule "Test.Gen" "type Query { hello: String! }\ntype Mutation { addUser(name: String!): String! }"

      golden "described-field" $ Codegen.generateModule "Test.Gen" "type User {\n  \"\"\"The user name\"\"\"\n  name: String!\n}\ntype Query { user: User! }"

      golden "deprecated-field" $ Codegen.generateModule "Test.Gen" "type User {\n  name: String!\n  oldName: String @deprecated(reason: \"Use name instead\")\n}\ntype Query { user: User! }"

      golden "described-and-deprecated" $ Codegen.generateModule "Test.Gen" "type User {\n  \"\"\"A short bio\"\"\"\n  bio: String @deprecated(reason: \"No longer supported\")\n}\ntype Query { user: User! }"

      golden "plain-no-metadata" $ Codegen.generateModule "Test.Gen" "type User { name: String! }\ntype Query { user: User! }"

      golden "described-query-field" $ Codegen.generateModule "Test.Gen" "type Query {\n  \"\"\"Get greeting\"\"\"\n  hello: String!\n}"

      golden "roundtrip-profile" $ Codegen.generateModule "Test.Gen" (toSDL profileSchema)

      golden "full-schema" $ Codegen.generateModule "Test.Gen" fullSchemaSDL

      golden "subscription" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "type Query { hello: String! }"
        , "type Subscription { onMessage: String!, onCount: Int! }"
        ]

      golden "interface" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "interface Node { id: ID! }"
        , "type User implements Node { id: ID!, name: String! }"
        , "type Query { node: Node! }"
        ]

      golden "id-scalar" $ Codegen.generateModule "Test.Gen" "type Query { id: ID!, optionalId: ID }"

      golden "nullable-list" $ Codegen.generateModule "Test.Gen" "type Query { tags: [String] }"

      golden "nested-list" $ Codegen.generateModule "Test.Gen" "type Query { matrix: [[Int!]!]! }"

      golden "deprecated-enum-value" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "enum Status { ACTIVE INACTIVE ARCHIVED @deprecated(reason: \"Use INACTIVE\") }"
        , "type Query { status: Status! }"
        ]

      golden "all-root-types" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "type Query { hello: String! }"
        , "type Mutation { setHello(value: String!): String! }"
        , "type Subscription { onHello: String! }"
        ]

      golden "multiple-args" $ Codegen.generateModule "Test.Gen"
        "type Query { search(query: String!, limit: Int!, offset: Int): [String!]! }"

      golden "described-enum" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "\"\"\"User permission level\"\"\""
        , "enum Role { ADMIN EDITOR VIEWER }"
        , "type Query { role: Role! }"
        ]

      golden "float-and-boolean" $ Codegen.generateModule "Test.Gen"
        "type Query { price: Float!, rating: Float, active: Boolean!, published: Boolean }"

      golden "keyword-fields" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "type User { type: String!, data: Int!, class: Boolean! }"
        , "type Query { user: User! }"
        ]

      golden "list-nullability-variants" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "type Query {"
        , "  a: [String!]!"
        , "  b: [String]!"
        , "  c: [String!]"
        , "  d: [String]"
        , "}"
        ]

      golden "recursive-type" $ Codegen.generateModule "Test.Gen" $ joinWith "\n"
        [ "type TreeNode { value: String!, children: [TreeNode!]! }"
        , "type Query { root: TreeNode! }"
        ]

      golden "default-args" $ Codegen.generateModule "Test.Gen"
        "type Query { search(query: String!, limit: Int = 10, offset: Int): [String!]! }"

    serverSpec

    bunServerSpec

    exampleSpec

type ClientQueries =
  { hello :: Gql.Query Unit String
  , characters :: Gql.Query Unit (Array Character)
  , character :: Gql.Query { name :: String } (Maybe Character)
  }

type UnionQueries =
  { search :: Gql.Query { term :: String } (Array ClientSearchResult)
  }

type SubscriptionQueries =
  { newMessage :: Gql.Subscription Message
  }

-- Field-level types for selection string tests
type CharacterFields = { name :: String, age :: Int }
type TeamFields = { name :: String, members :: Array CharacterFields }

-- Server-side queries (used by startTestServer)

type ServerQueries ctx errs =
  { hello :: Om ctx errs String
  , characters :: Om ctx errs (Array Character)
  , character :: { name :: String } -> Om ctx errs (Maybe Character)
  }

serverQueries :: forall ctx errs. ServerQueries ctx errs
serverQueries =
  { hello: pure "world"
  , characters: pure [ alice, bob ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        _ -> Nothing
  }

startTestServer :: Effect F.Fastify
startTestServer = do
  server <- F.fastify {}
  server # runServeGraphQL (mkGraphQL (serverQueries :: ServerQueries Ctx Errs)) {} simpleHandlers
  pure server

partialHandler :: F.FastifyRequest -> F.FastifyReply -> Aff Unit
partialHandler _ reply =
  F.sendJson (unsafeToForeign { "data": { hello: "world" }, errors: [ { message: "something broke" } ] }) reply

gqlTestSchema :: forall gql. GraphQL (Om Ctx Errs) gql
gqlTestSchema = graphql @ClientQueries
  { hello: pure "world"
  , characters: pure [ alice, bob ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        _ -> Nothing
  }

startGqlTestServer :: Effect F.Fastify
startGqlTestServer = do
  server <- F.fastify {}
  server # runServeGraphQL gqlTestSchema {} simpleHandlers
  pure server

type MutationSchema =
  { hello :: Gql.Query Unit String
  , greet :: Gql.Mutation { name :: String } String
  , setEpisode :: Gql.Mutation { episode :: Episode } String
  }

mutationGqlSchema :: forall gql. GraphQL (Om {} Errs) gql
mutationGqlSchema = graphql @MutationSchema
  { hello: pure "world"
  , greet: \{ name } -> pure ("Hello, " <> name <> "!")
  , setEpisode: \{ episode } -> pure (show episode)
  }

startMutationTestServer :: Effect F.Fastify
startMutationTestServer = do
  server <- F.fastify {}
  server # runServeGraphQL mutationGqlSchema {} simpleHandlers
  pure server
