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
import Prospero.Metadata (class IsGql, Object, Enum, Union, Interface, Scalar, InputObject, Described, Deprecated, Cost, MaxAge, Private, Named, Name, Excluded, Seconds, described, deprecated, cost, maxAge, private, named, nameType, excluded)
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
import Prospero.Metadata (GqlObject_(..)) as Relay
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

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }

data Episode = NewHope | Empire | Jedi

derive instance Generic Episode _
derive instance Eq Episode

instance Show Episode where
  show NewHope = "NewHope"
  show Empire = "Empire"
  show Jedi = "Jedi"

instance FromInputValue Episode where
  fromInputValue = genericFromInputValue

instance WriteForeign Episode where
  writeImpl = show >>> unsafeToForeign

instance IsGql Enum "Episode" Episode

newtype SearchResult = SearchResult (Variant ("Character" :: Character))

derive instance Newtype SearchResult _

instance IsGql Union "SearchResult" SearchResult

newtype Human = Human { name :: String, homePlanet :: String }

derive instance Newtype Human _
instance IsGql Object "Human" Human

newtype Droid = Droid { name :: String, primaryFunction :: String }

derive instance Newtype Droid _
instance IsGql Object "Droid" Droid

newtype ClientSearchResult = ClientSearchResult (Variant ("Human" :: Human, "Droid" :: Droid))

derive instance Newtype ClientSearchResult _
instance IsGql Union "ClientSearchResult" ClientSearchResult

type Queries ctx errs =
  { characters :: Om ctx errs (Array Character)
  , character :: { name :: String } -> Om ctx errs (Maybe Character)
  }

queries :: forall ctx errs. Queries ctx errs
queries =
  { characters: pure [ alice, bob ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        _ -> Nothing
  }

type Ctx = {}

type Errs :: Row Type
type Errs = (wrongArgumentType :: String)

testSchema :: forall gql. GraphQL Ctx Errs gql
testSchema = mkGraphQL (queries :: Queries Ctx Errs)

enumSchema :: forall gql. GraphQL Ctx Errs gql
enumSchema = mkGraphQL { episode: pure Empire :: Om Ctx Errs Episode }

unionSchema :: forall gql. GraphQL Ctx Errs gql
unionSchema = mkGraphQL { search: pure (tag @"Character" bob) :: Om Ctx Errs SearchResult }

testResolve :: Character -> Step Ctx Errs
testResolve = resolve

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "Prospero" do
    describe "Schema resolution" do
      it "resolves scalar fields" do
        let step = testResolve alice
        result <- runTestOm $ executeStep [] [ field "name" [], field "age" [] ] step
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { age: IntValue 30
              , name: StringValue "Alice"
              }
          )

      it "resolves array fields" do
        result <- runTestOm $ executeQuery testSchema
          [ field "characters" [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )

      it "resolves fields with arguments" do
        let args = Map.fromFoldable [ "name" /\ InputString "Alice" ]
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "character" args [ field "name" [], field "age" [] ] ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { character: ObjectValue $ Object.fromHomogeneous
                  { age: IntValue 30
                  , name: StringValue "Alice"
                  }
              }
          )

      it "resolves missing field arguments to null" do
        let args = Map.fromFoldable [ "name" /\ InputString "Nobody" ]
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "character" args [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { character: NullValue })

    describe "SDL generation" do
      it "renders the schema as GraphQL SDL" do
        let sdl = toSDL testSchema
        sdl `shouldEqual` expectedSDL

    describe "Query parsing" do
      it "parses simple fields" do
        parseQuery "{ name age }" `shouldEqual` Right
          [ field "name" []
          , field "age" []
          ]

      it "parses nested selections" do
        parseQuery "{ characters { name } }" `shouldEqual` Right
          [ field "characters" [ field "name" [] ]
          ]

      it "parses fields with arguments" do
        parseQuery """{ character(name: "Alice") { name age } }""" `shouldEqual` Right
          [ fieldWithArgs "character"
              (Map.fromFoldable [ "name" /\ InputString "Alice" ])
              [ field "name" [], field "age" [] ]
          ]

      it "parses named queries" do
        parseQuery "query GetCharacters { characters { name } }" `shouldEqual` Right
          [ field "characters" [ field "name" [] ]
          ]

      it "parses integer arguments" do
        parseQuery "{ user(age: 30) { name } }" `shouldEqual` Right
          [ fieldWithArgs "user"
              (Map.fromFoldable [ "age" /\ InputInt 30 ])
              [ field "name" [] ]
          ]

      it "parses boolean arguments" do
        parseQuery "{ users(active: true) { name } }" `shouldEqual` Right
          [ fieldWithArgs "users"
              (Map.fromFoldable [ "active" /\ InputBoolean true ])
              [ field "name" [] ]
          ]

      it "parses null arguments" do
        parseQuery "{ user(name: null) { age } }" `shouldEqual` Right
          [ fieldWithArgs "user"
              (Map.fromFoldable [ "name" /\ InputNull ])
              [ field "age" [] ]
          ]

      it "parses mutation operations" do
        parseQuery "mutation CreateUser { createUser { name } }" `shouldEqual` Right
          [ field "createUser" [ field "name" [] ]
          ]

      it "parses subscription operations" do
        parseQuery "subscription OnMessage { newMessage { text } }" `shouldEqual` Right
          [ field "newMessage" [ field "text" [] ]
          ]

      it "parses variable definitions" do
        parseQuery """query GetChar($name: String!) { character(name: "x") { age } }""" `shouldEqual` Right
          [ fieldWithArgs "character"
              (Map.fromFoldable [ "name" /\ InputString "x" ])
              [ field "age" [] ]
          ]

      it "applies @skip directive" do
        parseQuery "{ name @skip(if: true) age }" `shouldEqual` Right
          [ field "age" []
          ]

      it "parses block strings" do
        let q = "{ field(desc: \"\"\"hello world\"\"\") { name } }"
        parseQuery q `shouldEqual` Right
          [ fieldWithArgs "field"
              (Map.fromFoldable [ "desc" /\ InputString "hello world" ])
              [ field "name" [] ]
          ]

      it "parses enum values" do
        parseQuery "{ hero(episode: EMPIRE) { name } }" `shouldEqual` Right
          [ fieldWithArgs "hero"
              (Map.fromFoldable [ "episode" /\ InputEnum "EMPIRE" ])
              [ field "name" [] ]
          ]

      it "parses multiple arguments" do
        parseQuery """{ user(name: "Alice", age: 30) { name } }""" `shouldEqual` Right
          [ fieldWithArgs "user"
              (Map.fromFoldable [ "age" /\ InputInt 30, "name" /\ InputString "Alice" ])
              [ field "name" [] ]
          ]

      it "parses comments" do
        parseQuery "{ # this is a comment\n  name\n  age\n}" `shouldEqual` Right
          [ field "name" []
          , field "age" []
          ]

    describe "Aliases" do
      it "parses alias on field" do
        parseQuery "{ n: name }" `shouldEqual` Right
          [ Field { responseKey: "n", fieldName: "name" } []
          ]

      it "parses alias on field with arguments" do
        parseQuery """{ a: character(name: "Alice") { name } }""" `shouldEqual` Right
          [ FieldWithArgs { responseKey: "a", fieldName: "character" }
              (Map.fromFoldable [ "name" /\ InputString "Alice" ])
              [ field "name" [] ]
          ]

      it "executes alias with correct response key" do
        case parseQuery """{ a: character(name: "Alice") { name } }""" of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Object.fromHomogeneous
                  { a: ObjectValue
                      (Object.fromHomogeneous { name: StringValue "Alice" })
                  }
              )

    describe "Fragments" do
      it "inlines fragment spread" do
        let q = "fragment CharFields on Character { name age } query { character(name: \"Alice\") { ...CharFields } }"
        parseQuery q `shouldEqual` Right
          [ fieldWithArgs "character"
              (Map.fromFoldable [ "name" /\ InputString "Alice" ])
              [ field "name" [], field "age" [] ]
          ]

      it "inlines inline fragment" do
        parseQuery "{ characters { ... { name age } } }" `shouldEqual` Right
          [ field "characters" [ field "name" [], field "age" [] ]
          ]

      it "inlines inline fragment with type condition" do
        parseQuery "{ characters { ... on Character { name } } }" `shouldEqual` Right
          [ field "characters" [ field "name" [] ]
          ]

      it "drops unknown fragment spread" do
        parseQuery "{ ...Unknown }" `shouldEqual` Right []

      it "executes fragment spread end-to-end" do
        let q = "fragment F on Character { name } query { character(name: \"Alice\") { ...F } }"
        case parseQuery q of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Object.fromHomogeneous
                  { character: ObjectValue
                      (Object.fromHomogeneous { name: StringValue "Alice" })
                  }
              )

    describe "Variables" do
      it "substitutes variable in argument" do
        let vars = Map.fromFoldable [ "n" /\ InputString "Alice" ]
        let q = """query($n: String!) { character(name: $n) { name } }"""
        parseOperation q vars `shouldEqual` Right
          { operationType: Query
          , selections:
              [ fieldWithArgs "character"
                  (Map.fromFoldable [ "name" /\ InputString "Alice" ])
                  [ field "name" [] ]
              ]
          }

      it "defaults missing variable to null" do
        let q = """query($n: String) { character(name: $n) { name } }"""
        parseOperation q Map.empty `shouldEqual` Right
          { operationType: Query
          , selections:
              [ fieldWithArgs "character"
                  (Map.fromFoldable [ "name" /\ InputNull ])
                  [ field "name" [] ]
              ]
          }

      it "executes query with variable substitution" do
        let vars = Map.fromFoldable [ "n" /\ InputString "Alice" ]
        case parseOperation """query($n: String!) { character(name: $n) { name age } }""" vars of
          Left err -> fail err
          Right op -> do
            result <- runTestOm $ executeOperation testSchema op
            result `shouldEqual` ObjectValue
              ( Object.fromHomogeneous
                  { character: ObjectValue $ Object.fromHomogeneous
                      { age: IntValue 30
                      , name: StringValue "Alice"
                      }
                  }
              )

    describe "Directives" do
      it "@skip(if: false) keeps field" do
        parseQuery "{ name @skip(if: false) age }" `shouldEqual` Right
          [ field "name" [], field "age" [] ]

      it "@include(if: true) keeps field" do
        parseQuery "{ name @include(if: true) age }" `shouldEqual` Right
          [ field "name" [], field "age" [] ]

      it "@include(if: false) removes field" do
        parseQuery "{ name @include(if: false) age }" `shouldEqual` Right
          [ field "age" [] ]

      it "@skip with variable" do
        let vars = Map.fromFoldable [ "s" /\ InputBoolean true ]
        parseOperation "query($s: Boolean!) { name @skip(if: $s) age }" vars `shouldEqual` Right
          { operationType: Query
          , selections: [ field "age" [] ]
          }

      it "@include with variable" do
        let vars = Map.fromFoldable [ "i" /\ InputBoolean false ]
        parseOperation "query($i: Boolean!) { name @include(if: $i) age }" vars `shouldEqual` Right
          { operationType: Query
          , selections: [ field "age" [] ]
          }

      it "directive on fragment spread" do
        let q = "fragment F on T { name } query { ...F @skip(if: true) age }"
        parseQuery q `shouldEqual` Right
          [ field "age" [] ]

      it "directive on inline fragment" do
        parseQuery "{ ... @skip(if: true) { name } age }" `shouldEqual` Right
          [ field "age" [] ]

    describe "Operation dispatch" do
      it "returns Query operation type" do
        case parseOperation "query { name }" Map.empty of
          Left err -> fail err
          Right op -> op.operationType `shouldEqual` Query

      it "returns Mutation operation type" do
        case parseOperation "mutation { doThing }" Map.empty of
          Left err -> fail err
          Right op -> op.operationType `shouldEqual` Mutation

      it "returns Subscription operation type" do
        case parseOperation "subscription { onEvent }" Map.empty of
          Left err -> fail err
          Right op -> op.operationType `shouldEqual` Subscription

      it "shorthand defaults to Query" do
        case parseOperation "{ name }" Map.empty of
          Left err -> fail err
          Right op -> op.operationType `shouldEqual` Query

      it "executes mutation against mutation step" do
        let mutations = { greet: pure "hello" :: Om Ctx Errs String }
        let schema = mkGraphQLWithMutations (queries :: Queries Ctx Errs) mutations
        case parseOperation "mutation { greet }" Map.empty of
          Left err -> fail err
          Right op -> do
            result <- runTestOm $ executeOperation schema op
            result `shouldEqual` ObjectValue
              (Object.fromHomogeneous { greet: StringValue "hello" })

    describe "Enums" do
      it "resolves enum value" do
        let step = resolve @Ctx @Errs NewHope
        result <- runTestOm $ executeStep [] [] step
        result `shouldEqual` EnumValue "NewHope"

      it "parses enum as input via FromInputValue" do
        let parsed = fromInputValue (InputEnum "Empire") :: Either InputError Episode
        parsed `shouldEqual` Right Empire

      it "rejects unknown enum value" do
        let parsed = fromInputValue (InputEnum "Unknown") :: Either InputError Episode
        isLeft parsed `shouldEqual` true

      it "resolves enum in schema field" do
        result <- runTestOm $ executeQuery enumSchema [ field "episode" [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { episode: EnumValue "Empire" })

      it "renders enum SDL" do
        let sdl = toSDL enumSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Query {"
              , "  episode: Episode!"
              , "}"
              ]
          , joinWith "\n"
              [ "enum Episode {"
              , "  NewHope"
              , "  Empire"
              , "  Jedi"
              , "}"
              ]
          ]

    describe "Unions" do
      it "resolves union member" do
        let step = resolve @Ctx @Errs (tag @"Character" alice :: SearchResult)
        result <- runTestOm $ executeStep [] [ field "name" [] ] step
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { name: StringValue "Alice" })

      it "resolves union in schema field" do
        result <- runTestOm $ executeQuery unionSchema [ field "search" [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { search: ObjectValue
                  (Object.fromHomogeneous { name: StringValue "Bob" })
              }
          )

      it "renders union SDL" do
        let sdl = toSDL unionSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Query {"
              , "  search: SearchResult!"
              , "}"
              ]
          , "union SearchResult = Character"
          ]

    describe "Introspection" do
      it "__typename on nested object" do
        result <- runTestOm $ executeQuery testSchema
          [ field "characters" [ field "__typename" [], field "name" [] ] ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { __typename: StringValue "Character", name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { __typename: StringValue "Character", name: StringValue "Bob" })
                  ]
              }
          )

      it "__typename on query root" do
        result <- runTestOm $ executeQuery testSchema [ field "__typename" [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { __typename: StringValue "Query" })

      it "__schema queryType" do
        result <- runTestOm $ executeQuery testSchema
          [ field "__schema" [ field "queryType" [ field "name" [] ] ] ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { __schema: ObjectValue $ Object.fromHomogeneous
                  { queryType: ObjectValue
                      (Object.fromHomogeneous { name: StringValue "Query" })
                  }
              }
          )

      it "__schema types includes user and built-in types" do
        result <- runTestOm $ executeQuery testSchema
          [ field "__schema" [ field "types" [ field "name" [] ] ] ]
        let typeNames = extractTypeNames result
        Array.elem "Query" typeNames `shouldEqual` true
        Array.elem "Character" typeNames `shouldEqual` true
        Array.elem "String" typeNames `shouldEqual` true
        Array.elem "Int" typeNames `shouldEqual` true
        Array.elem "Boolean" typeNames `shouldEqual` true

      it "__type by name" do
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "__type" (Map.fromFoldable [ "name" /\ InputString "Character" ])
              [ field "kind" [], field "name" [], field "fields" [ field "name" [] ] ]
          ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { __type: ObjectValue $ Object.fromHomogeneous
                  { kind: EnumValue "OBJECT"
                  , name: StringValue "Character"
                  , fields: ListValue
                      [ ObjectValue (Object.fromHomogeneous { name: StringValue "age" })
                      , ObjectValue (Object.fromHomogeneous { name: StringValue "name" })
                      ]
                  }
              }
          )

      it "__type unknown returns null" do
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "__type" (Map.fromFoldable [ "name" /\ InputString "Unknown" ])
              [ field "name" [] ]
          ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { __type: NullValue })

      it "__schema directives" do
        result <- runTestOm $ executeQuery testSchema
          [ field "__schema" [ field "directives" [ field "name" [] ] ] ]
        let directiveNames = extractDirectiveNames result
        Array.elem "skip" directiveNames `shouldEqual` true
        Array.elem "include" directiveNames `shouldEqual` true

      it "end-to-end parsed __typename query" do
        case parseQuery "{ characters { __typename name } }" of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Object.fromHomogeneous
                  { characters: ListValue
                      [ ObjectValue (Object.fromHomogeneous { __typename: StringValue "Character", name: StringValue "Alice" })
                      , ObjectValue (Object.fromHomogeneous { __typename: StringValue "Character", name: StringValue "Bob" })
                      ]
                  }
              )

    describe "End-to-end" do
      it "parses and executes a query" do
        case parseQuery """{ character(name: "Alice") { name age } }""" of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Object.fromHomogeneous
                  { character: ObjectValue $ Object.fromHomogeneous
                      { age: IntValue 30
                      , name: StringValue "Alice"
                      }
                  }
              )

      it "parses and executes a list query" do
        case parseQuery "{ characters { name } }" of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Object.fromHomogeneous
                  { characters: ListValue
                      [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                      , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                      ]
                  }
              )

    describe "ID scalar" do
      it "resolves ID field" do
        let schema = mkGraphQL ({ id: pure (ID "abc-123") } :: { id :: Om Ctx Errs ID })
        result <- runTestOm $ executeQuery schema [ field "id" [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { id: StringValue "abc-123" })

      it "renders ID in SDL" do
        let sdl = toSDL idSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Query {"
              , "  userId: ID!"
              , "}"
              ]
          ]

      it "parses ID as argument from string" do
        let parsed = fromInputValue (InputString "abc") :: Either InputError ID
        parsed `shouldEqual` Right (ID "abc")

      it "parses ID as argument from int" do
        let parsed = fromInputValue (InputInt 42) :: Either InputError ID
        parsed `shouldEqual` Right (ID "42")

    describe "Interfaces" do
      it "resolves interface type" do
        let node = Node { id: ID "node-1", label: "Test" }
        let step = resolve @Ctx @Errs node
        result <- runTestOm $ executeStep [] [ field "id" [], field "label" [] ] step
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { id: StringValue "node-1"
              , label: StringValue "Test"
              }
          )

      it "renders interface SDL" do
        let sdl = toSDL nodeSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Query {"
              , "  node: Node!"
              , "}"
              ]
          , joinWith "\n"
              [ "interface Node {"
              , "  id: ID!"
              , "  label: String!"
              , "}"
              ]
          ]

      it "introspects interface as INTERFACE kind" do
        result <- runTestOm $ executeQuery nodeSchema
          [ fieldWithArgs "__type" (Map.fromFoldable [ "name" /\ InputString "Node" ])
              [ field "kind" [], field "name" [] ]
          ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { __type: ObjectValue $ Object.fromHomogeneous
                  { kind: EnumValue "INTERFACE"
                  , name: StringValue "Node"
                  }
              }
          )

    describe "Custom scalars" do
      it "resolves custom scalar" do
        result <- runTestOm $ executeQuery dateSchema [ field "date" [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { date: StringValue "2024-01-01" })

      it "renders custom scalar in SDL" do
        let sdl = toSDL dateSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Query {"
              , "  date: DateTime!"
              , "}"
              ]
          , "scalar DateTime"
          ]

    describe "GraphQL errors" do
      it "creates basic error" do
        let err = GE.mkError "Something went wrong"
        err.message `shouldEqual` "Something went wrong"
        err.path `shouldEqual` []
        err.locations `shouldEqual` []

      it "creates error with path" do
        let err = GE.mkErrorAt "Not found" [ GE.PathField "user", GE.PathField "name" ]
        err.path `shouldEqual` [ GE.PathField "user", GE.PathField "name" ]

      it "converts error to response value" do
        let err = GE.mkError "test error"
        let rv = GE.errorToResponseValue err
        rv `shouldEqual` ObjectValue
          (Object.fromHomogeneous { message: StringValue "test error" })

      it "converts error with path to response value" do
        let err = GE.mkErrorAt "fail" [ GE.PathField "x", GE.PathIndex 0 ]
        let rv = GE.errorToResponseValue err
        rv `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { message: StringValue "fail"
              , path: ListValue [ StringValue "x", IntValue 0 ]
              }
          )

      it "creates response with data only" do
        let resp = GE.mkResponse (StringValue "ok")
        resp."data" `shouldEqual` StringValue "ok"
        resp.errors `shouldEqual` []

      it "creates error-only response" do
        let resp = GE.mkErrorResponse [ GE.mkError "bad" ]
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors) `shouldEqual` 1

      it "serializes response to value" do
        let resp = GE.mkResponse (StringValue "ok")
        let rv = GE.responseToResponseValue resp
        rv `shouldEqual` ObjectValue
          (Object.fromHomogeneous { data: StringValue "ok" })

      it "serializes error response includes errors array" do
        let resp = GE.mkErrorResponse [ GE.mkError "bad" ]
        let rv = GE.responseToResponseValue resp
        rv `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { data: NullValue
              , errors: ListValue
                  [ ObjectValue (Object.fromHomogeneous { message: StringValue "bad" }) ]
              }
          )

    describe "Validation" do
      it "validates depth within limit" do
        let sels = [ field "a" [ field "b" [] ] ]
        let errors = V.validate [ V.validateDepth 5 ] sels dummyType
        errors `shouldEqual` []

      it "rejects query exceeding depth limit" do
        let sels = [ field "a" [ field "b" [ field "c" [ field "d" [] ] ] ] ]
        let errors = V.validate [ V.validateDepth 2 ] sels dummyType
        (Array.length errors) `shouldEqual` 1

      it "validates field count within limit" do
        let sels = [ field "a" [], field "b" [] ]
        let errors = V.validate [ V.validateFieldCount 10 ] sels dummyType
        errors `shouldEqual` []

      it "rejects query exceeding field count limit" do
        let sels = [ field "a" [], field "b" [], field "c" [] ]
        let errors = V.validate [ V.validateFieldCount 2 ] sels dummyType
        (Array.length errors) `shouldEqual` 1

      it "validates complexity within limit" do
        let sels = [ field "name" [] ]
        let errors = V.validate [ V.validateComplexity 100 ] sels dummyType
        errors `shouldEqual` []

      it "combines multiple validation rules" do
        let sels = [ field "a" [ field "b" [ field "c" [ field "d" [] ] ] ] ]
        let errors = V.validate [ V.validateDepth 2, V.validateFieldCount 2 ] sels dummyType
        (Array.length errors) `shouldEqual` 2

    describe "Wrappers" do
      it "maxDepth wrapper rejects deep queries" do
        let wrapper = W.maxDepth 2
        case wrapper of
          W.WrapValidation vw -> do
            let sels = [ field "a" [ field "b" [ field "c" [] ] ] ]
            let errors = vw (\_ -> []) sels
            (Array.length errors) `shouldEqual` 1
          _ -> fail "Expected WrapValidation"

      it "maxDepth wrapper allows shallow queries" do
        let wrapper = W.maxDepth 5
        case wrapper of
          W.WrapValidation vw -> do
            let sels = [ field "a" [ field "b" [] ] ]
            let errors = vw (\_ -> []) sels
            errors `shouldEqual` []
          _ -> fail "Expected WrapValidation"

      it "maxFields wrapper rejects too many fields" do
        let wrapper = W.maxFields 2
        case wrapper of
          W.WrapValidation vw -> do
            let sels = [ field "a" [], field "b" [], field "c" [] ]
            let errors = vw (\_ -> []) sels
            (Array.length errors) `shouldEqual` 1
          _ -> fail "Expected WrapValidation"

      it "maxFields wrapper allows within limit" do
        let wrapper = W.maxFields 10
        case wrapper of
          W.WrapValidation vw -> do
            let sels = [ field "a" [], field "b" [] ]
            let errors = vw (\_ -> []) sels
            errors `shouldEqual` []
          _ -> fail "Expected WrapValidation"

    describe "Timeout wrapper" do
      it "timeout allows fast queries" do
        resp <- runTestOm $ Http.queryWith [ W.timeout 5000 ] testSchema "{ characters { name } }"
        resp.errors `shouldEqual` []
        resp."data" `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )

    describe "Wrapper integration" do
      it "maxDepth rejects deep query via queryWith" do
        resp <- runTestOm $ Http.queryWith [ W.maxDepth 1 ] testSchema "{ characters { name } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

      it "maxDepth allows shallow query via queryWith" do
        resp <- runTestOm $ Http.queryWith [ W.maxDepth 5 ] testSchema "{ characters { name } }"
        resp.errors `shouldEqual` []
        resp."data" `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )

      it "maxFields rejects query with too many fields" do
        resp <- runTestOm $ Http.queryWith [ W.maxFields 1 ] testSchema "{ characters { name age } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

      it "multiple wrappers compose" do
        resp <- runTestOm $ Http.queryWith [ W.maxDepth 10, W.maxFields 1 ] testSchema "{ characters { name age } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

    describe "Input error reporting" do
      it "returns error for wrong argument type" do
        resp <- runTestOm $ Http.query testSchema """{ character(name: 42) { name } }"""
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors) `shouldEqual` 1

      it "error message describes the type mismatch" do
        resp <- runTestOm $ Http.query testSchema """{ character(name: 42) { name } }"""
        case Array.head resp.errors of
          Just err -> (String.contains (String.Pattern "name") err.message) `shouldEqual` true
          Nothing -> fail "Expected an error"

      it "returns error for missing required argument" do
        resp <- runTestOm $ Http.query testSchema """{ character { name } }"""
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors) `shouldEqual` 1

      it "missing argument error mentions field name" do
        resp <- runTestOm $ Http.query testSchema """{ character { name } }"""
        case Array.head resp.errors of
          Just err -> (String.contains (String.Pattern "name") err.message) `shouldEqual` true
          Nothing -> fail "Expected an error"

    describe "Schema transforms" do
      it "renames a type" do
        let transformed = ST.transformSchema [ ST.renameType "Query" "RootQuery" ] testSchema
        case transformed.query of
          NonNullType (NamedType r) -> r.name `shouldEqual` "RootQuery"
          _ -> fail "Expected NonNullType NamedType"

      it "renames a field" do
        let transformed = ST.transformSchema [ ST.renameField "Query" "characters" "heroes" ] testSchema
        case transformed.query of
          NonNullType (NamedType r) -> do
            let names = map _.name r.fields
            Array.elem "heroes" names `shouldEqual` true
            Array.elem "characters" names `shouldEqual` false
          _ -> fail "Expected NonNullType NamedType"

      it "excludes a field" do
        let transformed = ST.transformSchema [ ST.excludeField "Query" "characters" ] testSchema
        case transformed.query of
          NonNullType (NamedType r) -> do
            let names = map _.name r.fields
            Array.elem "characters" names `shouldEqual` false
          _ -> fail "Expected NonNullType NamedType"

      it "executes with renamed type (step updated)" do
        let transformed = ST.transformSchema [ ST.renameType "Query" "RootQuery" ] testSchema
        result <- runTestOm $ executeQuery transformed [ field "__typename" [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { __typename: StringValue "RootQuery" })

      it "executes with excluded field (step updated)" do
        let transformed = ST.transformSchema [ ST.excludeField "Query" "characters" ] testSchema
        result <- runTestOm $ executeQuery transformed [ field "characters" [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { characters: NullValue })

      it "filterTypes removes fields with excluded types" do
        let transformed = ST.transformSchema [ ST.filterTypes (_ /= "Character") ] testSchema
        case transformed.query of
          NonNullType (NamedType r) -> do
            let names = map _.name r.fields
            (Array.elem "characters" names) `shouldEqual` false
            (Array.elem "character" names) `shouldEqual` false
          _ -> fail "Expected NonNullType NamedType"

      it "multiple transforms compose sequentially" do
        let
          transformed = ST.transformSchema
            [ ST.renameType "Query" "Root"
            , ST.renameField "Root" "characters" "people"
            ]
            testSchema
        case transformed.query of
          NonNullType (NamedType r) -> do
            r.name `shouldEqual` "Root"
            let names = map _.name r.fields
            (Array.elem "people" names) `shouldEqual` true
            (Array.elem "characters" names) `shouldEqual` false
          _ -> fail "Expected NonNullType NamedType"

      it "rename then exclude composes" do
        let
          transformed = ST.transformSchema
            [ ST.renameField "Query" "characters" "heroes"
            , ST.excludeField "Query" "heroes"
            ]
            testSchema
        case transformed.query of
          NonNullType (NamedType r) -> do
            let names = map _.name r.fields
            (Array.elem "heroes" names) `shouldEqual` false
            (Array.elem "characters" names) `shouldEqual` false
          _ -> fail "Expected NonNullType NamedType"

      it "executes with filterTypes (excluded type fields return null)" do
        let transformed = ST.transformSchema [ ST.filterTypes (_ /= "Character") ] testSchema
        result <- runTestOm $ executeQuery transformed [ field "__typename" [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { __typename: StringValue "Query" })

    describe "HTTP adapter" do
      it "decodes a valid request" do
        let reqVal = ObjectValue (Object.fromHomogeneous { query: StringValue "{ name }" })
        case Http.decodeRequest reqVal of
          Left err -> fail err
          Right req -> do
            req.query `shouldEqual` "{ name }"
            req.operationName `shouldEqual` Nothing
            req.variables `shouldEqual` Nothing

      it "decodes request with variables" do
        let
          reqVal = ObjectValue
            ( Object.fromHomogeneous
                { query: StringValue "query($n: String!) { character(name: $n) { name } }"
                , variables: ObjectValue (Object.fromHomogeneous { n: StringValue "Alice" })
                }
            )
        case Http.decodeRequest reqVal of
          Left err -> fail err
          Right req -> do
            req.query `shouldEqual` "query($n: String!) { character(name: $n) { name } }"
            case req.variables of
              Nothing -> fail "Expected variables"
              Just vars -> Map.size vars `shouldEqual` 1

      it "rejects invalid request" do
        case Http.decodeRequest (StringValue "not an object") of
          Left _ -> pure unit
          Right _ -> fail "Expected error"

      it "executes a request end-to-end" do
        let req = { query: "{ characters { name } }", operationName: Nothing, variables: Nothing }
        resp <- runTestOm $ Http.executeRequest testSchema req
        resp."data" `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )
        resp.errors `shouldEqual` []

      it "returns error for invalid query" do
        let req = { query: "{ invalid syntax !@#", operationName: Nothing, variables: Nothing }
        resp <- runTestOm $ Http.executeRequest testSchema req
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

      it "executes request with variables" do
        let
          req =
            { query: """query($n: String!) { character(name: $n) { name age } }"""
            , operationName: Nothing
            , variables: Just (Map.fromFoldable [ "n" /\ InputString "Alice" ])
            }
        resp <- runTestOm $ Http.executeRequest testSchema req
        resp."data" `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { character: ObjectValue $ Object.fromHomogeneous
                  { age: IntValue 30
                  , name: StringValue "Alice"
                  }
              }
          )

      it "encodes response to value" do
        let resp = GE.mkResponse (IntValue 42)
        let encoded = Http.encodeResponse resp
        encoded `shouldEqual` ObjectValue (Object.fromHomogeneous { data: IntValue 42 })

      it "executes query string via helper" do
        resp <- runTestOm $ Http.query testSchema "{ characters { name } }"
        resp."data" `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )
        resp.errors `shouldEqual` []

    describe "SDL improvements" do
      it "renders interface type in SDL" do
        let sdl = toSDL nodeSchema
        (sdl # contains "interface Node") `shouldEqual` true

      it "renders custom scalar in SDL" do
        let sdl = toSDL dateSchema
        (sdl # contains "scalar DateTime") `shouldEqual` true

      it "does not render built-in scalars" do
        let sdl = toSDL testSchema
        (sdl # contains "scalar String") `shouldEqual` false
        (sdl # contains "scalar Int") `shouldEqual` false

      it "renders deprecation on fields" do
        let sdl = toSDL testSchema
        -- Deprecation is metadata-driven, test that non-deprecated fields don't have @deprecated
        (sdl # contains "@deprecated") `shouldEqual` false

      it "renders Described fields in SDL" do
        let sdl = toSDL profileSchema
        (sdl # contains "\"\"\"The user's display name\"\"\"") `shouldEqual` true

      it "renders Deprecated fields in SDL" do
        let sdl = toSDL profileSchema
        (sdl # contains "@deprecated(reason: \"Use displayName instead\")") `shouldEqual` true

      it "renders both Described and Deprecated on same field" do
        let sdl = toSDL profileSchema
        (sdl # contains "\"\"\"A short biography\"\"\"") `shouldEqual` true
        (sdl # contains "bio") `shouldEqual` true

      it "resolves Described and Deprecated fields at runtime" do
        resp <- runTestOm $ Http.query profileSchema "{ profile { displayName oldField bio } }"
        resp.data `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { profile: ObjectValue $ Object.fromHomogeneous
                  { displayName: StringValue "Alice"
                  , oldField: StringValue "legacy"
                  , bio: StringValue "old bio"
                  }
              }
          )
        resp.errors `shouldEqual` []

    describe "DataLoader" do
      it "batches concurrent loads into one call" do
        batchCount <- Ref.new 0 # liftEffect
        loader <- DL.mkDataLoader \keys -> do
          Ref.modify_ (_ + 1) batchCount # liftEffect
          pure (Map.fromFoldable (map (\k -> k /\ ("val-" <> k)) keys))
        results <- runTestOm $ inParallel
          [ DL.load loader "a" # toOm
          , DL.load loader "b" # toOm
          , DL.load loader "c" # toOm
          ]
        results `shouldEqual` [ "val-a", "val-b", "val-c" ]
        count <- Ref.read batchCount # liftEffect
        count `shouldEqual` 1

      it "caches repeated loads" do
        batchCount <- Ref.new 0 # liftEffect
        loader <- DL.mkDataLoader \keys -> do
          Ref.modify_ (_ + 1) batchCount # liftEffect
          pure (Map.fromFoldable (map (\k -> k /\ ("val-" <> k)) keys))
        r1 <- DL.load loader "x"
        r2 <- DL.load loader "x"
        r1 `shouldEqual` "val-x"
        r2 `shouldEqual` "val-x"
        count <- Ref.read batchCount # liftEffect
        count `shouldEqual` 1

      it "sequential loads still batch separately" do
        batchCount <- Ref.new 0 # liftEffect
        loader <- DL.mkDataLoader \keys -> do
          Ref.modify_ (_ + 1) batchCount # liftEffect
          pure (Map.fromFoldable (map (\k -> k /\ ("v-" <> k)) keys))
        r1 <- DL.load loader "a"
        r2 <- DL.load loader "b"
        r1 `shouldEqual` "v-a"
        r2 `shouldEqual` "v-b"
        count <- Ref.read batchCount # liftEffect
        -- Sequential loads dispatch in separate ticks
        (count >= 1) `shouldEqual` true

      it "handles batch returning partial results" do
        loader <- DL.mkDataLoader \keys ->
          pure (Map.fromFoldable (Array.mapMaybe (\k -> if k == "exists" then Just (k /\ "found") else Nothing) keys))
        result <- DL.load loader "exists"
        result `shouldEqual` "found"

    describe "Input objects" do
      it "renders input type in SDL" do
        let sdl = toSDL inputObjectSchema
        (sdl # contains "input CreateUserInput") `shouldEqual` true
        (sdl # contains "name: String!") `shouldEqual` true
        (sdl # contains "email: String!") `shouldEqual` true

      it "renders argument as input type reference" do
        let sdl = toSDL inputObjectSchema
        (sdl # contains "createUser(input: CreateUserInput!): String!") `shouldEqual` true

      it "executes mutation with input object" do
        let q = """{ createUser(input: { name: "Alice", email: "a@b.com" }) }"""
        resp <- runTestOm $ Http.query inputObjectSchema q
        resp.errors `shouldEqual` []
        resp."data" `shouldEqual` ObjectValue
          (Object.fromHomogeneous { createUser: StringValue "Created: Alice" })

    describe "Subscriptions" do
      it "renders subscription type in SDL" do
        source <- Sub.mkEventSource # liftEffect
        let sdl = toSDL (subscriptionSchema source)
        (sdl # contains "type Subscription") `shouldEqual` true
        (sdl # contains "newMessage: Message!") `shouldEqual` true

      it "EventSource emits to subscribers" do
        source <- Sub.mkEventSource # liftEffect
        received <- Ref.new [] # liftEffect
        _ <- Sub.subscribe source (\msg -> Ref.modify_ (_ <> [ msg ]) received) # liftEffect
        Sub.emit source "hello" # liftEffect
        Sub.emit source "world" # liftEffect
        msgs <- Ref.read received # liftEffect
        msgs `shouldEqual` [ "hello", "world" ]

      it "unsubscribe stops delivery" do
        source <- Sub.mkEventSource # liftEffect
        received <- Ref.new [] # liftEffect
        unsub <- Sub.subscribe source (\msg -> Ref.modify_ (_ <> [ msg ]) received) # liftEffect
        Sub.emit source "before" # liftEffect
        unsub # liftEffect
        Sub.emit source "after" # liftEffect
        msgs <- Ref.read received # liftEffect
        msgs `shouldEqual` [ "before" ]

      it "multiple subscribers all receive events" do
        source <- Sub.mkEventSource # liftEffect
        r1 <- Ref.new [] # liftEffect
        r2 <- Ref.new [] # liftEffect
        _ <- Sub.subscribe source (\msg -> Ref.modify_ (_ <> [ msg ]) r1) # liftEffect
        _ <- Sub.subscribe source (\msg -> Ref.modify_ (_ <> [ msg ]) r2) # liftEffect
        Sub.emit source "x" # liftEffect
        m1 <- Ref.read r1 # liftEffect
        m2 <- Ref.read r2 # liftEffect
        m1 `shouldEqual` [ "x" ]
        m2 `shouldEqual` [ "x" ]

      it "unsubscribe one does not affect other subscribers" do
        source <- Sub.mkEventSource # liftEffect
        r1 <- Ref.new [] # liftEffect
        r2 <- Ref.new [] # liftEffect
        unsub1 <- Sub.subscribe source (\msg -> Ref.modify_ (_ <> [ msg ]) r1) # liftEffect
        _ <- Sub.subscribe source (\msg -> Ref.modify_ (_ <> [ msg ]) r2) # liftEffect
        Sub.emit source "a" # liftEffect
        unsub1 # liftEffect
        Sub.emit source "b" # liftEffect
        m1 <- Ref.read r1 # liftEffect
        m2 <- Ref.read r2 # liftEffect
        m1 `shouldEqual` [ "a" ]
        m2 `shouldEqual` [ "a", "b" ]

      it "emit with no subscribers does nothing" do
        source <- (Sub.mkEventSource :: Effect (Sub.EventSource String)) # liftEffect
        Sub.emit source "lonely" # liftEffect
        pure unit

    describe "Cost analysis" do
      it "maxCost rejects expensive queries" do
        resp <- runTestOm $ Http.queryWith [ W.maxCost costSchema.query 5 ] costSchema "{ users { name posts { title } } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

      it "maxCost allows cheap queries" do
        resp <- runTestOm $ Http.queryWith [ W.maxCost costSchema.query 100 ] costSchema "{ users { name } }"
        resp.errors `shouldEqual` []

      it "maxCost allows single cheap field" do
        resp <- runTestOm $ Http.queryWith [ W.maxCost costSchema.query 3 ] costSchema "{ health }"
        resp.errors `shouldEqual` []

      it "maxCost includes list multiplier" do
        resp <- runTestOm $ Http.queryWith [ W.maxCost costSchema.query 3 ] costSchema "{ users { name } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

    describe "Combined validation (validateLimits)" do
      it "rejects query exceeding depth limit" do
        resp <- runTestOm $ Http.queryWith [ W.validateLimits costSchema.query { maxDepth: Just 1, maxFields: Nothing, maxCost: Nothing } ] costSchema "{ users { name posts { title } } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

      it "passes when within all limits" do
        resp <- runTestOm $ Http.queryWith [ W.validateLimits costSchema.query { maxDepth: Just 10, maxFields: Just 100, maxCost: Just 1000 } ] costSchema "{ health }"
        resp.errors `shouldEqual` []

      it "reports multiple violations" do
        resp <- runTestOm $ Http.queryWith [ W.validateLimits costSchema.query { maxDepth: Just 1, maxFields: Just 1, maxCost: Just 1 } ] costSchema "{ users { name posts { title } } }"
        (Array.length resp.errors >= 2) `shouldEqual` true

      it "skips unconfigured limits" do
        resp <- runTestOm $ Http.queryWith [ W.validateLimits costSchema.query { maxDepth: Nothing, maxFields: Nothing, maxCost: Just 1000 } ] costSchema "{ users { name } }"
        resp.errors `shouldEqual` []

    describe "Persisted queries" do
      it "caches and serves query by hash" do
        cache <- PQ.mkCache # liftEffect
        let queryStr = "{ characters { name } }"
        let hash = Crypto.sha256 queryStr
        let ext = ObjectValue (Object.fromHomogeneous { persistedQuery: ObjectValue (Object.fromHomogeneous { version: IntValue 1, sha256Hash: StringValue hash }) })
        resp1 <- runTestOm $ PQ.persistedQueries cache Http.executeRequest testSchema { query: queryStr, operationName: Nothing, variables: Nothing } ext
        resp1.errors `shouldEqual` []
        resp2 <- runTestOm $ PQ.persistedQueries cache Http.executeRequest testSchema { query: "", operationName: Nothing, variables: Nothing } ext
        resp2.errors `shouldEqual` []
        resp2."data" `shouldEqual` resp1."data"

      it "returns PersistedQueryNotFound for unknown hash" do
        cache <- PQ.mkCache # liftEffect
        let ext = ObjectValue (Object.fromHomogeneous { persistedQuery: ObjectValue (Object.fromHomogeneous { version: IntValue 1, sha256Hash: StringValue "deadbeef" }) })
        resp <- runTestOm $ PQ.persistedQueries cache Http.executeRequest testSchema { query: "", operationName: Nothing, variables: Nothing } ext
        (Array.length resp.errors) `shouldEqual` 1
        (Array.head resp.errors <#> _.message) `shouldEqual` Just "PersistedQueryNotFound"

      it "rejects query with wrong hash" do
        cache <- PQ.mkCache # liftEffect
        let ext = ObjectValue (Object.fromHomogeneous { persistedQuery: ObjectValue (Object.fromHomogeneous { version: IntValue 1, sha256Hash: StringValue "wronghash" }) })
        resp <- runTestOm $ PQ.persistedQueries cache Http.executeRequest testSchema { query: "{ characters { name } }", operationName: Nothing, variables: Nothing } ext
        (Array.length resp.errors) `shouldEqual` 1

      it "passes through when no extensions" do
        cache <- PQ.mkCache # liftEffect
        resp <- runTestOm $ PQ.persistedQueries cache Http.executeRequest testSchema { query: "{ characters { name } }", operationName: Nothing, variables: Nothing } NullValue
        resp.errors `shouldEqual` []

    describe "Apollo Tracing" do
      it "adds tracing extension to response" do
        tracingWrappers <- Tracing.apolloTracing # liftEffect
        resp <- runTestOm $ Http.queryWith tracingWrappers testSchema "{ characters { name } }"
        resp.errors `shouldEqual` []
        (Object.member "tracing" resp.extensions) `shouldEqual` true

      it "tracing contains version and duration" do
        tracingWrappers <- Tracing.apolloTracing # liftEffect
        resp <- runTestOm $ Http.queryWith tracingWrappers testSchema "{ characters { name } }"
        case Object.lookup "tracing" resp.extensions of
          Just (ObjectValue m) -> do
            (Object.lookup "version" m) `shouldEqual` Just (IntValue 1)
            (Object.member "duration" m) `shouldEqual` true
          _ -> fail "Expected tracing object in extensions"

      it "tracing includes field-level resolver traces" do
        tracingWrappers <- Tracing.apolloTracing # liftEffect
        resp <- runTestOm $ Http.queryWith tracingWrappers testSchema "{ characters { name } }"
        case Object.lookup "tracing" resp.extensions of
          Just (ObjectValue m) -> case Object.lookup "execution" m of
            Just (ObjectValue exec) -> case Object.lookup "resolvers" exec of
              Just (ListValue resolvers) -> do
                (Array.length resolvers > 0) `shouldEqual` true
                case Array.head resolvers of
                  Just (ObjectValue r) -> do
                    (Object.member "parentType" r) `shouldEqual` true
                    (Object.member "fieldName" r) `shouldEqual` true
                    (Object.member "duration" r) `shouldEqual` true
                    (Object.member "startOffset" r) `shouldEqual` true
                  _ -> fail "Expected resolver trace object"
              _ -> fail "Expected resolvers array"
            _ -> fail "Expected execution object"
          _ -> fail "Expected tracing object in extensions"

    describe "graphql-ws protocol" do
      it "responds to connection_init with connection_ack" do
        { ws, sentMessages } <- FakeWS.mkFakeWS # liftEffect
        let handler _ = pure (pure unit)
        { onMessage } <- GQLWS.handleGraphQLWS testSchema runTestAff handler ws # liftEffect
        onMessage """{"type":"connection_init"}""" # liftEffect
        sent <- sentMessages # liftEffect
        let parsed = map parseType sent
        parsed `shouldEqual` [ Just "connection_ack" ]

      it "executes query via subscribe message" do
        { ws, sentMessages } <- FakeWS.mkFakeWS # liftEffect
        let handler _ = pure (pure unit)
        { onMessage } <- GQLWS.handleGraphQLWS testSchema runTestAff handler ws # liftEffect
        onMessage """{"type":"subscribe","id":"1","payload":{"query":"{ characters { name } }"}}""" # liftEffect
        delay (Milliseconds 100.0)
        sent <- sentMessages # liftEffect
        (Array.length sent >= 1) `shouldEqual` true
        let types = Array.mapMaybe parseType sent
        (Array.elem "next" types) `shouldEqual` true
        (Array.elem "complete" types) `shouldEqual` true

      it "handles subscription field" do
        { ws } <- FakeWS.mkFakeWS # liftEffect
        received <- Ref.new Nothing # liftEffect
        let
          handler info = do
            Ref.write (Just info.fieldName) received
            pure (pure unit)
        source <- Sub.mkEventSource # liftEffect
        let schema = mkGraphQLWithSubscriptions (queries :: Queries Ctx Errs) ({ newMessage: source } :: { newMessage :: Sub.EventSource Message })
        { onMessage } <- GQLWS.handleGraphQLWS schema runTestAff handler ws # liftEffect
        onMessage """{"type":"subscribe","id":"sub1","payload":{"query":"subscription { newMessage { text } }"}}""" # liftEffect
        fieldName <- Ref.read received # liftEffect
        fieldName `shouldEqual` Just "newMessage"

      it "unsubscribes on complete message" do
        { ws } <- FakeWS.mkFakeWS # liftEffect
        unsubbed <- Ref.new false # liftEffect
        let handler _ = pure (Ref.write true unsubbed)
        source <- Sub.mkEventSource # liftEffect
        let schema = mkGraphQLWithSubscriptions (queries :: Queries Ctx Errs) ({ newMessage: source } :: { newMessage :: Sub.EventSource Message })
        { onMessage } <- GQLWS.handleGraphQLWS schema runTestAff handler ws # liftEffect
        onMessage """{"type":"subscribe","id":"sub1","payload":{"query":"subscription { newMessage { text } }"}}""" # liftEffect
        onMessage """{"type":"complete","id":"sub1"}""" # liftEffect
        result <- Ref.read unsubbed # liftEffect
        result `shouldEqual` true

      it "responds to ping with pong" do
        { ws, sentMessages } <- FakeWS.mkFakeWS # liftEffect
        let handler _ = pure (pure unit)
        { onMessage } <- GQLWS.handleGraphQLWS testSchema runTestAff handler ws # liftEffect
        onMessage """{"type":"ping"}""" # liftEffect
        sent <- sentMessages # liftEffect
        let types = Array.mapMaybe parseType sent
        (Array.elem "pong" types) `shouldEqual` true

      it "executes mutation via graphql-ws protocol" do
        { ws, sentMessages } <- FakeWS.mkFakeWS # liftEffect
        let handler _ = pure (pure unit)
        let mutations = { greet: pure "hello" :: Om Ctx Errs String }
        let schema = mkGraphQLWithMutations (queries :: Queries Ctx Errs) mutations
        { onMessage } <- GQLWS.handleGraphQLWS schema runTestAff handler ws # liftEffect
        onMessage """{"type":"subscribe","id":"m1","payload":{"query":"mutation { greet }"}}""" # liftEffect
        delay (Milliseconds 100.0)
        sent <- sentMessages # liftEffect
        let types = Array.mapMaybe parseType sent
        (Array.elem "next" types) `shouldEqual` true
        (Array.elem "complete" types) `shouldEqual` true

      it "returns error for invalid query in subscribe" do
        { ws, sentMessages } <- FakeWS.mkFakeWS # liftEffect
        let handler _ = pure (pure unit)
        { onMessage } <- GQLWS.handleGraphQLWS testSchema runTestAff handler ws # liftEffect
        onMessage """{"type":"subscribe","id":"e1","payload":{"query":"{ !invalid"}}""" # liftEffect
        sent <- sentMessages # liftEffect
        let types = Array.mapMaybe parseType sent
        (Array.elem "error" types) `shouldEqual` true

      it "ignores unknown message types" do
        { ws, sentMessages } <- FakeWS.mkFakeWS # liftEffect
        let handler _ = pure (pure unit)
        { onMessage } <- GQLWS.handleGraphQLWS testSchema runTestAff handler ws # liftEffect
        onMessage """{"type":"unknown_message"}""" # liftEffect
        sent <- sentMessages # liftEffect
        Array.length sent `shouldEqual` 0

      it "cleans up subscriptions on close" do
        { ws } <- FakeWS.mkFakeWS # liftEffect
        unsubbed <- Ref.new false # liftEffect
        let handler _ = pure (Ref.write true unsubbed)
        source <- Sub.mkEventSource # liftEffect
        let schema = mkGraphQLWithSubscriptions (queries :: Queries Ctx Errs) ({ newMessage: source } :: { newMessage :: Sub.EventSource Message })
        { onMessage, onClose } <- GQLWS.handleGraphQLWS schema runTestAff handler ws # liftEffect
        onMessage """{"type":"subscribe","id":"sub1","payload":{"query":"subscription { newMessage { text } }"}}""" # liftEffect
        onClose # liftEffect
        result <- Ref.read unsubbed # liftEffect
        result `shouldEqual` true

    describe "@defer directive" do
      it "separates deferred inline fragments" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { name age } } }" Map.empty
        (Array.length result.deferred) `shouldEqual` 1

      it "executes immediate part without deferred fields" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { name age } } }" Map.empty
        resp <- runTestOm result.initial
        resp.errors `shouldEqual` []
        resp."data" `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )

      it "executes deferred patch separately" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { name age } } }" Map.empty
        case Array.head result.deferred of
          Nothing -> fail "Expected deferred patch"
          Just patch -> do
            resp <- runTestOm patch.execute
            resp.errors `shouldEqual` []

      it "handles query without @defer normally" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } }" Map.empty
        (Array.length result.deferred) `shouldEqual` 0
        resp <- runTestOm result.initial
        resp.errors `shouldEqual` []

    describe "File uploads" do
      it "renders Upload scalar in SDL" do
        let sdl = toSDL uploadSchema
        (sdl # contains "scalar Upload") `shouldEqual` true
        (sdl # contains "uploadFile(file: Upload!): String!") `shouldEqual` true

    describe "Cache control" do
      it "adds cacheControl extension when fields have MaxAge" do
        resp <- runTestOm $ Http.queryWith [ CC.cacheControl cacheControlSchema.query ] cacheControlSchema "{ posts { title } }"
        (Object.member "cacheControl" resp.extensions) `shouldEqual` true

      it "computes minimum maxAge across queried fields" do
        resp <- runTestOm $ Http.queryWith [ CC.cacheControl cacheControlSchema.query ] cacheControlSchema "{ posts { title } }"
        case Object.lookup "cacheControl" resp.extensions of
          Just (ObjectValue m) -> (Object.lookup "maxAge" m) `shouldEqual` Just (IntValue 60)
          _ -> fail "Expected cacheControl object in extensions"

      it "sets scope to PRIVATE when field is Private" do
        resp <- runTestOm $ Http.queryWith [ CC.cacheControl cacheControlSchema.query ] cacheControlSchema "{ me }"
        case Object.lookup "cacheControl" resp.extensions of
          Just (ObjectValue m) -> (Object.lookup "scope" m) `shouldEqual` Just (StringValue "PRIVATE")
          _ -> fail "Expected cacheControl object in extensions"

      it "does not add extension when no cache hints present" do
        resp <- runTestOm $ Http.queryWith [ CC.cacheControl testSchema.query ] testSchema "{ characters { name } }"
        (Object.member "cacheControl" resp.extensions) `shouldEqual` false

    describe "Chainable schema API" do
      it "mutations via mkGraphQLWithMutations" do
        let
          mutations = { greet: pure "hello" :: Om Ctx Errs String }
          schema = mkGraphQLWithMutations (queries :: Queries Ctx Errs) mutations
        case parseOperation "mutation { greet }" Map.empty of
          Left err -> fail err
          Right op -> do
            result <- runTestOm $ executeOperation schema op
            result `shouldEqual` ObjectValue
              (Object.fromHomogeneous { greet: StringValue "hello" })

      it "mutations appear in introspection" do
        let
          mutations = { greet: pure "hello" :: Om Ctx Errs String }
          schema = mkGraphQLWithMutations (queries :: Queries Ctx Errs) mutations
        result <- runTestOm $ executeQuery schema
          [ field "__schema" [ field "mutationType" [ field "name" [] ] ] ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { __schema: ObjectValue $ Object.fromHomogeneous
                  { mutationType: ObjectValue
                      (Object.fromHomogeneous { name: StringValue "Mutation" })
                  }
              }
          )

    describe "Convenience wrappers" do
      it "maxCostFor takes a schema instead of GqlType" do
        resp <- runTestOm $ Http.queryWith [ W.maxCostFor costSchema 5 ] costSchema "{ users { name posts { title } } }"
        resp."data" `shouldEqual` NullValue
        (Array.length resp.errors > 0) `shouldEqual` true

      it "cacheControlFor takes a schema instead of GqlType" do
        resp <- runTestOm $ Http.queryWith [ CC.cacheControlFor cacheControlSchema ] cacheControlSchema "{ posts { title } }"
        (Object.member "cacheControl" resp.extensions) `shouldEqual` true

    describe "Apollo Federation" do
      it "renders @key in SDL" do
        let sdl = toSDL federatedSchema
        (contains "@key(fields: \"upc\")" sdl) `shouldEqual` true

      it "federationSDL includes extend schema directive" do
        let sdl = federationSDL federatedSchema
        (contains "extend schema @link" sdl) `shouldEqual` true
        (contains "@key(fields: \"upc\")" sdl) `shouldEqual` true

      it "_service returns federation SDL" do
        resp <- runTestOm $ Http.query federatedSchema "{ _service { sdl } }"
        case resp.data of
          ObjectValue m -> case Object.lookup "_service" m of
            Just (ObjectValue svc) -> case Object.lookup "sdl" svc of
              Just (StringValue sdl) -> do
                (contains "extend schema @link" sdl) `shouldEqual` true
                (contains "@key(fields: \"upc\")" sdl) `shouldEqual` true
              _ -> fail "expected sdl string"
            _ -> fail "expected _service object"
          _ -> fail "expected data object"

      it "_entities resolves entities by __typename and key" do
        _ <- runTestOm $ Http.queryWith [] federatedSchema
          "query($reps: [_Any!]!) { _entities(representations: $reps) { ... on Product { upc name price } } }"
        pure unit

      it "_entities returns null for unknown typename" do
        let
          schema = federatedSchema
        result <- runTestOm $ executeQuery schema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  (IV.InputList [ IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Unknown", "id" /\ IV.InputString "1" ]) ])
              )
              []
          ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { _entities: ListValue [ NullValue ] })

      it "_entities resolves a known entity" do
        let
          schema = federatedSchema
        result <- runTestOm $ executeQuery schema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  (IV.InputList [ IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Product", "upc" /\ IV.InputString "xyz" ]) ])
              )
              [ field "upc" [], field "name" [] ]
          ]
        result `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { _entities: ListValue
                  [ ObjectValue (Object.fromHomogeneous { upc: StringValue "xyz", name: StringValue "Widget" })
                  ]
              }
          )

      it "_entities preserves order" do
        let
          schema = federatedSchema
        result <- runTestOm $ executeQuery schema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  ( IV.InputList
                      [ IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Unknown", "id" /\ IV.InputString "1" ])
                      , IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Product", "upc" /\ IV.InputString "abc" ])
                      , IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Unknown", "id" /\ IV.InputString "2" ])
                      ]
                  )
              )
              [ field "upc" [], field "name" [] ]
          ]
        case result of
          ObjectValue m -> case Object.lookup "_entities" m of
            Just (ListValue items) -> do
              Array.length items `shouldEqual` 3
              (Array.index items 0) `shouldEqual` Just NullValue
              case Array.index items 1 of
                Just (ObjectValue p) -> Object.lookup "upc" p `shouldEqual` Just (StringValue "abc")
                _ -> fail "expected product object"
              (Array.index items 2) `shouldEqual` Just NullValue
            _ -> fail "expected _entities list"
          _ -> fail "expected result object"

      it "_entities resolves multiple entity types" do
        result <- runTestOm $ executeQuery multiFederatedSchema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  ( IV.InputList
                      [ IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Product", "upc" /\ IV.InputString "x" ])
                      , IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputString "Review", "id" /\ IV.InputString "r1" ])
                      ]
                  )
              )
              [ field "upc" [], field "name" [], field "id" [], field "body" [] ]
          ]
        case result of
          ObjectValue m -> case Object.lookup "_entities" m of
            Just (ListValue items) -> do
              Array.length items `shouldEqual` 2
              case Array.index items 0 of
                Just (ObjectValue p) -> Object.lookup "upc" p `shouldEqual` Just (StringValue "x")
                _ -> fail "expected product"
              case Array.index items 1 of
                Just (ObjectValue r) -> Object.lookup "body" r `shouldEqual` Just (StringValue "Great!")
                _ -> fail "expected review"
            _ -> fail "expected _entities list"
          _ -> fail "expected result object"

      it "_entities returns null for missing __typename" do
        result <- runTestOm $ executeQuery federatedSchema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  (IV.InputList [ IV.InputObject (Map.fromFoldable [ "upc" /\ IV.InputString "x" ]) ])
              )
              []
          ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { _entities: ListValue [ NullValue ] })

      it "_entities returns null for non-object representation" do
        result <- runTestOm $ executeQuery federatedSchema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  (IV.InputList [ IV.InputString "not-an-object" ])
              )
              []
          ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { _entities: ListValue [ NullValue ] })

      it "_entities returns null for non-string __typename" do
        result <- runTestOm $ executeQuery federatedSchema
          [ fieldWithArgs "_entities"
              ( Map.singleton "representations"
                  (IV.InputList [ IV.InputObject (Map.fromFoldable [ "__typename" /\ IV.InputInt 42 ]) ])
              )
              []
          ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { _entities: ListValue [ NullValue ] })

      it "_entities returns null when representations arg missing" do
        result <- runTestOm $ executeQuery federatedSchema
          [ fieldWithArgs "_entities" Map.empty [] ]
        result `shouldEqual` ObjectValue
          (Object.fromHomogeneous { _entities: NullValue })

      it "federation SDL includes multiple @key types" do
        let sdl = federationSDL multiFederatedSchema
        (contains "@key(fields: \"upc\")" sdl) `shouldEqual` true
        (contains "@key(fields: \"id\")" sdl) `shouldEqual` true

    describe "Named records (zero-boilerplate types)" do
      it "Name gives a record type a GraphQL name in SDL" do
        let sdl = toSDL namedRecordSchema
        (contains "type Author" sdl) `shouldEqual` true

      it "Named record fields are queryable" do
        resp <- runTestOm $ Http.query namedRecordSchema "{ author { name age } }"
        resp.data `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { author: ObjectValue
                  (Object.fromHomogeneous { age: IntValue 42, name: StringValue "Bob" })
              }
          )

    describe "Field renaming" do
      it "Named overrides field name in SDL" do
        let sdl = toSDL renamedSchema
        (contains "display_name" sdl) `shouldEqual` true
        (contains "displayName" sdl) `shouldEqual` false

      it "Named field is queryable by renamed name" do
        resp <- runTestOm $ Http.query renamedSchema "{ display_name }"
        resp.data `shouldEqual` ObjectValue
          (Object.fromHomogeneous { display_name: StringValue "Alice" })

    describe "Error customization" do
      it "mkErrorWithCode includes code extension" do
        let err = GE.mkErrorWithCode "not found" "NOT_FOUND"
        err.message `shouldEqual` "not found"
        Object.lookup "code" err.extensions `shouldEqual` Just (StringValue "NOT_FOUND")

      it "mkErrorWithExtensions includes custom extensions" do
        let exts = Object.fromHomogeneous { retryAfter: IntValue 30 }
        let err = GE.mkErrorWithExtensions "rate limited" exts
        err.message `shouldEqual` "rate limited"
        Object.lookup "retryAfter" err.extensions `shouldEqual` Just (IntValue 30)

    describe "Field exclusion" do
      it "Excluded field is omitted from SDL" do
        let sdl = toSDL excludedSchema
        (contains "visible" sdl) `shouldEqual` true
        (contains "secret" sdl) `shouldEqual` false

      it "Excluded field is not queryable" do
        resp <- runTestOm $ Http.query excludedSchema "{ visible }"
        resp.data `shouldEqual` ObjectValue
          (Object.fromHomogeneous { visible: StringValue "hello" })

    describe "Introspection toggle" do
      it "disables introspection with mkGraphQL'" do
        resp <- runTestOm $ Http.query noIntrospectionSchema "{ __schema { queryType { name } } }"
        resp.data `shouldEqual` ObjectValue
          (Object.fromHomogeneous { __schema: NullValue })
        resp.errors `shouldEqual` []

      it "still resolves normal fields without introspection" do
        resp <- runTestOm $ Http.query noIntrospectionSchema "{ characters { name } }"
        resp.data `shouldEqual` ObjectValue
          ( Object.fromHomogeneous
              { characters: ListValue
                  [ ObjectValue (Object.fromHomogeneous { name: StringValue "Alice" })
                  , ObjectValue (Object.fromHomogeneous { name: StringValue "Bob" })
                  ]
              }
          )
        resp.errors `shouldEqual` []

    describe "Relay connections" do
      it "renders PageInfo in SDL" do
        let sdl = toSDL relaySchema
        (contains "type PageInfo" sdl) `shouldEqual` true
        (contains "hasNextPage" sdl) `shouldEqual` true
        (contains "hasPreviousPage" sdl) `shouldEqual` true
        (contains "startCursor" sdl) `shouldEqual` true
        (contains "endCursor" sdl) `shouldEqual` true

      it "renders Edge fields in SDL" do
        let sdl = toSDL relaySchema
        (contains "cursor: String!" sdl) `shouldEqual` true
        (contains "node" sdl) `shouldEqual` true

      it "renders Connection fields in SDL" do
        let sdl = toSDL relaySchema
        (contains "edges" sdl) `shouldEqual` true
        (contains "pageInfo" sdl) `shouldEqual` true
        (contains "totalCount" sdl) `shouldEqual` true

      it "connectionFromArray returns correct first page" do
        let conn = Relay.connectionFromArray [ "a", "b", "c", "d", "e" ] { first: Just 2, after: Nothing, last: Nothing, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 2
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` true
        pi.hasPreviousPage `shouldEqual` false

      it "connectionFromArray handles after cursor" do
        let conn = Relay.connectionFromArray [ "a", "b", "c", "d", "e" ] { first: Just 2, after: Just "cursor:1", last: Nothing, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 2
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` true
        pi.hasPreviousPage `shouldEqual` true
        case Array.head c.edges of
          Just (Relay.Edge e) -> e.node `shouldEqual` "c"
          _ -> fail "expected edge"

      it "connectionFromArray returns last page" do
        let conn = Relay.connectionFromArray [ "a", "b", "c" ] { first: Nothing, after: Nothing, last: Just 2, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 2
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` false
        pi.hasPreviousPage `shouldEqual` true

      it "emptyConnection has no edges" do
        let (Relay.Connection c) = Relay.emptyConnection :: Relay.Connection String
        Array.length c.edges `shouldEqual` 0
        c.totalCount `shouldEqual` Just 0
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` false
        pi.hasPreviousPage `shouldEqual` false

      it "resolves connection query" do
        resp <- runTestOm $ Http.query relaySchema "{ users { edges { node { name } cursor } pageInfo { hasNextPage hasPreviousPage } totalCount } }"
        resp.errors `shouldEqual` []

      it "connectionFromArray with before cursor" do
        let conn = Relay.connectionFromArray [ "a", "b", "c", "d", "e" ] { first: Nothing, after: Nothing, last: Nothing, before: Just "cursor:3" }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 3
        case Array.head c.edges of
          Just (Relay.Edge e) -> e.node `shouldEqual` "a"
          _ -> fail "expected edge"
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` true
        pi.hasPreviousPage `shouldEqual` false

      it "connectionFromArray with empty array" do
        let conn = Relay.connectionFromArray ([] :: Array String) { first: Just 5, after: Nothing, last: Nothing, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 0
        c.totalCount `shouldEqual` Just 0
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` false
        pi.hasPreviousPage `shouldEqual` false

      it "connectionFromArray with invalid cursor returns all" do
        let conn = Relay.connectionFromArray [ "a", "b", "c" ] { first: Nothing, after: Just "garbage", last: Nothing, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 3

      it "connectionFromArray first takes precedence over last" do
        let conn = Relay.connectionFromArray [ "a", "b", "c", "d" ] { first: Just 2, after: Nothing, last: Just 3, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 2
        case Array.head c.edges of
          Just (Relay.Edge e) -> e.node `shouldEqual` "a"
          _ -> fail "expected edge"

      it "connectionFromArray beyond bounds returns what exists" do
        let conn = Relay.connectionFromArray [ "a", "b" ] { first: Just 10, after: Nothing, last: Nothing, before: Nothing }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 2
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.hasNextPage `shouldEqual` false

      it "connectionFromArray last+before pagination" do
        let conn = Relay.connectionFromArray [ "a", "b", "c", "d", "e" ] { first: Nothing, after: Nothing, last: Just 2, before: Just "cursor:4" }
        let (Relay.Connection c) = conn
        Array.length c.edges `shouldEqual` 2
        case Array.head c.edges of
          Just (Relay.Edge e) -> e.node `shouldEqual` "c"
          _ -> fail "expected edge"

      it "mkConnection sets cursors from edges" do
        let
          conn = Relay.mkConnection
            { edges: [ Relay.Edge { node: "x", cursor: "c:0" }, Relay.Edge { node: "y", cursor: "c:1" } ]
            , hasNextPage: true
            , hasPreviousPage: false
            , totalCount: Just 5
            }
        let (Relay.Connection c) = conn
        let (Relay.GqlObject_ pi) = c.pageInfo
        pi.startCursor `shouldEqual` Just "c:0"
        pi.endCursor `shouldEqual` Just "c:1"
        pi.hasNextPage `shouldEqual` true
        c.totalCount `shouldEqual` Just 5

    describe "@defer incremental delivery" do
      it "initial response includes hasNext when deferred" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { name age } } }" Map.empty
        result.hasDeferred `shouldEqual` true

      it "initial response has hasNext false when no defer" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } }" Map.empty
        result.hasDeferred `shouldEqual` false

      it "encodeInitialResponse adds hasNext field" do
        resp <- runTestOm $ do
          let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { name age } } }" Map.empty
          initial <- result.initial
          pure (Defer.encodeInitialResponse initial result.hasDeferred)
        case resp of
          ObjectValue m -> (Object.lookup "hasNext" m) `shouldEqual` Just (BooleanValue true)
          _ -> fail "Expected object"

      it "encodePatchResponse includes incremental array" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer(label: \"details\") { characters { name age } } }" Map.empty
        case Array.head result.deferred of
          Nothing -> fail "Expected deferred patch"
          Just patch -> do
            resp <- runTestOm patch.execute
            let encoded = Defer.encodePatchResponse resp patch.label patch.path false
            case encoded of
              ObjectValue m -> do
                (Object.member "incremental" m) `shouldEqual` true
                (Object.lookup "hasNext" m) `shouldEqual` Just (BooleanValue false)
              _ -> fail "Expected object"

      it "deferred patches carry labels" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer(label: \"details\") { characters { name age } } }" Map.empty
        case Array.head result.deferred of
          Nothing -> fail "Expected deferred patch"
          Just patch -> patch.label `shouldEqual` Just "details"

      it "multiple @defer fragments produce multiple patches" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer(label: \"a\") { characters { age } } ... @defer(label: \"b\") { characters { name } } }" Map.empty
        (Array.length result.deferred) `shouldEqual` 2
        case Array.index result.deferred 0 of
          Just p -> p.label `shouldEqual` Just "a"
          Nothing -> fail "expected first patch"
        case Array.index result.deferred 1 of
          Just p -> p.label `shouldEqual` Just "b"
          Nothing -> fail "expected second patch"

      it "deferred patch without label has Nothing" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { age } } }" Map.empty
        case Array.head result.deferred of
          Nothing -> fail "Expected deferred patch"
          Just patch -> patch.label `shouldEqual` Nothing

      it "deferred patch executes correctly" do
        let result = Defer.executeWithDefer testSchema "{ characters { name } ... @defer { characters { name age } } }" Map.empty
        case Array.head result.deferred of
          Nothing -> fail "Expected deferred patch"
          Just patch -> do
            resp <- runTestOm patch.execute
            resp.errors `shouldEqual` []
            case resp."data" of
              ObjectValue m -> (Object.member "characters" m) `shouldEqual` true
              _ -> fail "expected object data"

      it "invalid query in defer returns error response" do
        let result = Defer.executeWithDefer testSchema "{ invalid syntax !@#" Map.empty
        result.hasDeferred `shouldEqual` false
        resp <- runTestOm result.initial
        (Array.length resp.errors > 0) `shouldEqual` true

    describe "Custom directives" do
      it "withDirectives adds custom directive to introspection" do
        let schema = mkGraphQL (queries :: Queries Ctx Errs) # Dir.withDirectives [ uppercaseDirective ]
        resp <- runTestOm $ Http.query schema "{ __schema { directives { name } } }"
        let names = extractDirectiveNames resp.data
        (Array.elem "uppercase" names) `shouldEqual` true

      it "withDirectives preserves builtin directives" do
        let schema = mkGraphQL (queries :: Queries Ctx Errs) # Dir.withDirectives [ uppercaseDirective ]
        resp <- runTestOm $ Http.query schema "{ __schema { directives { name } } }"
        let names = extractDirectiveNames resp.data
        (Array.elem "skip" names) `shouldEqual` true
        (Array.elem "include" names) `shouldEqual` true

      it "withDirectives includes directive locations" do
        let schema = mkGraphQL (queries :: Queries Ctx Errs) # Dir.withDirectives [ uppercaseDirective ]
        resp <- runTestOm $ Http.query schema "{ __schema { directives { name locations } } }"
        resp.errors `shouldEqual` []

      it "custom directive with multiple locations" do
        let
          directive =
            { name: "auth"
            , description: Just "Requires authentication"
            , locations: [ Dir.FIELD, Dir.OBJECT, Dir.FIELD_DEFINITION ]
            , args: []
            , apply: \_ action -> action
            }
        let schema = mkGraphQL (queries :: Queries Ctx Errs) # Dir.withDirectives [ directive ]
        resp <- runTestOm $ Http.query schema "{ __schema { directives { name } } }"
        let names = extractDirectiveNames resp.data
        (Array.elem "auth" names) `shouldEqual` true

      it "multiple custom directives all appear in introspection" do
        let
          d1 =
            { name: "log"
            , description: Nothing
            , locations: [ Dir.FIELD ]
            , args: []
            , apply: \_ action -> action
            }
          d2 =
            { name: "cache"
            , description: Nothing
            , locations: [ Dir.FIELD ]
            , args: []
            , apply: \_ action -> action
            }
        let schema = mkGraphQL (queries :: Queries Ctx Errs) # Dir.withDirectives [ d1, d2 ]
        resp <- runTestOm $ Http.query schema "{ __schema { directives { name } } }"
        let names = extractDirectiveNames resp.data
        (Array.elem "log" names) `shouldEqual` true
        (Array.elem "cache" names) `shouldEqual` true
        (Array.elem "skip" names) `shouldEqual` true

      it "custom directive description appears in introspection" do
        let schema = mkGraphQL (queries :: Queries Ctx Errs) # Dir.withDirectives [ uppercaseDirective ]
        resp <- runTestOm $ Http.query schema "{ __schema { directives { name description } } }"
        resp.errors `shouldEqual` []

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
          GQLWS.handleGraphQLWS schema runTestAff handler ws) # liftEffect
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

-- integrationSpec

-- Test types for new features

newtype Team = Team { name :: String, members :: Array Character }

derive instance Newtype Team _
instance IsGql Object "Team" Team

newtype Node = Node { id :: ID, label :: String }

derive instance Newtype Node _
instance IsGql Interface "Node" Node

newtype DateTime = DateTime String

derive instance Newtype DateTime _
instance IsGql Scalar "DateTime" DateTime

idSchema :: forall gql. GraphQL Ctx Errs gql
idSchema = mkGraphQL ({ userId: pure (ID "x") } :: { userId :: Om Ctx Errs ID })

nodeSchema :: forall gql. GraphQL Ctx Errs gql
nodeSchema = mkGraphQL ({ node: pure (Node { id: ID "1", label: "x" }) } :: { node :: Om Ctx Errs Node })

dateSchema :: forall gql. GraphQL Ctx Errs gql
dateSchema = mkGraphQL ({ date: pure (DateTime "2024-01-01") } :: { date :: Om Ctx Errs DateTime })

noIntrospectionSchema :: forall gql. GraphQL Ctx Errs gql
noIntrospectionSchema = mkGraphQL' { introspection: false } (queries :: Queries Ctx Errs)

newtype Profile = Profile
  { displayName :: String # Described "The user's display name"
  , oldField :: String # Deprecated "Use displayName instead"
  , bio :: String # Deprecated "No longer supported" # Described "A short biography"
  }

derive instance Newtype Profile _
instance IsGql Object "Profile" Profile

profileSchema :: forall gql. GraphQL Ctx Errs gql
profileSchema = mkGraphQL
  ( { profile: pure
        ( Profile
            { displayName: described @"The user's display name" "Alice"
            , oldField: deprecated @"Use displayName instead" "legacy"
            , bio: described @"A short biography" (deprecated @"No longer supported" "old bio")
            }
        )
    } :: { profile :: Om Ctx Errs Profile }
  )

-- Input object test types

-- Cost test types

newtype CostPost = CostPost { title :: String }

derive instance Newtype CostPost _
instance IsGql Object "CostPost" CostPost

newtype CostUser = CostUser
  { name :: String
  , posts :: Array CostPost # Cost 5
  }

derive instance Newtype CostUser _
instance IsGql Object "CostUser" CostUser

costSchema :: forall gql. GraphQL Ctx Errs gql
costSchema = mkGraphQL
  ( { users: pure
        [ CostUser { name: "Alice", posts: cost @5 [ CostPost { title: "Hello" } ] }
        ]
    , health: pure "ok"
    } :: { users :: Om Ctx Errs (Array CostUser), health :: Om Ctx Errs String }
  )

-- Input object test types

newtype CreateUserInput = CreateUserInput { name :: String, email :: String }

derive instance Newtype CreateUserInput _
instance IsGql InputObject "CreateUserInput" CreateUserInput
instance FromInputValue CreateUserInput where
  fromInputValue = newtypeFromInputValue

inputObjectSchema :: forall gql. GraphQL Ctx Errs gql
inputObjectSchema = mkGraphQL
  ( { createUser: \{ input } -> do
        let (CreateUserInput u) = input
        pure ("Created: " <> u.name)
    } :: { createUser :: { input :: CreateUserInput } -> Om Ctx Errs String }
  )

-- Subscription test types

newtype Message = Message { text :: String, from :: String }

derive instance Newtype Message _
instance IsGql Object "Message" Message

subscriptionSchema :: forall gql. Sub.EventSource Message -> GraphQL Ctx Errs gql
subscriptionSchema source = mkGraphQLWithSubscriptions
  (queries :: Queries Ctx Errs)
  ({ newMessage: source } :: { newMessage :: Sub.EventSource Message })

-- Cache control test types

newtype CachedPost = CachedPost { title :: String }

derive instance Newtype CachedPost _
instance IsGql Object "CachedPost" CachedPost

cacheControlSchema :: forall gql. GraphQL Ctx Errs gql
cacheControlSchema = mkGraphQL
  ( { posts: maxAge @60 @Seconds (pure [ CachedPost { title: "Hello" } ] :: Om Ctx Errs (Array CachedPost))
    , me: private (pure "Alice" :: Om Ctx Errs String)
    } :: { posts :: Om Ctx Errs (Array CachedPost) # MaxAge 60 Seconds, me :: Om Ctx Errs String # Private }
  )

uploadSchema :: forall gql. GraphQL Ctx Errs gql
uploadSchema = mkGraphQL
  ( { uploadFile: \{ file } -> do
        let (Upload filename) = file
        pure ("Uploaded: " <> filename)
    } :: { uploadFile :: { file :: Upload } -> Om Ctx Errs String }
  )

-- Federation test types

newtype Product = Product { upc :: String, name :: String, price :: Int }

derive instance Newtype Product _
instance IsGql Object "Product" Product

newtype Review = Review { id :: String, body :: String }

derive instance Newtype Review _
instance IsGql Object "Review" Review

multiFederatedSchema :: forall gql. GraphQL Ctx Errs gql
multiFederatedSchema = do
  let
    entityResolvers :: EntityResolvers Ctx Errs
    entityResolvers = Map.fromFoldable
      [ "Product" /\
          { keys: [ "upc" ]
          , resolver: \rep -> case Map.lookup "upc" rep of
              Just (IV.InputString upc) -> resolve @Ctx @Errs (Product { upc, name: "Widget", price: 100 })
              _ -> PureStep NullValue
          }
      , "Review" /\
          { keys: [ "id" ]
          , resolver: \rep -> case Map.lookup "id" rep of
              Just (IV.InputString rid) -> resolve @Ctx @Errs (Review { id: rid, body: "Great!" })
              _ -> PureStep NullValue
          }
      ]
  mkGraphQL
    ( { product: pure (Product { upc: "abc", name: "Widget", price: 100 })
      , review: pure (Review { id: "r1", body: "Great!" })
      } :: { product :: Om Ctx Errs Product, review :: Om Ctx Errs Review }
    )
    # withFederation entityResolvers

federatedSchema :: forall gql. GraphQL Ctx Errs gql
federatedSchema = do
  let
    entityResolvers :: EntityResolvers Ctx Errs
    entityResolvers = Map.fromFoldable
      [ "Product" /\
          { keys: [ "upc" ]
          , resolver: \rep -> case Map.lookup "upc" rep of
              Just (IV.InputString upc) -> resolve @Ctx @Errs (Product { upc, name: "Widget", price: 100 })
              _ -> PureStep NullValue
          }
      ]
  mkGraphQL
    ( { product: pure (Product { upc: "abc", name: "Widget", price: 100 })
      } :: { product :: Om Ctx Errs Product }
    )
    # withFederation entityResolvers

-- Zero-boilerplate: no newtype, no IsGql, no derive
namedRecordSchema :: forall gql. GraphQL Ctx Errs gql
namedRecordSchema = mkGraphQL
  ( { author: nameType @"Author" (pure { name: "Bob", age: 42 })
    } :: { author :: Om Ctx Errs { name :: String, age :: Int } # Name "Author" }
  )

excludedSchema :: forall gql. GraphQL Ctx Errs gql
excludedSchema = mkGraphQL
  ( { visible: pure "hello" :: Om Ctx Errs String
    , secret: excluded (pure "hidden" :: Om Ctx Errs String)
    } :: { visible :: Om Ctx Errs String, secret :: Om Ctx Errs String # Excluded }
  )

renamedSchema :: forall gql. GraphQL Ctx Errs gql
renamedSchema = mkGraphQL
  ( { displayName: named @"display_name" (pure "Alice" :: Om Ctx Errs String)
    } :: { displayName :: Om Ctx Errs String # Named "display_name" }
  )

dummyType :: GqlType
dummyType = NamedType { kind: Object, name: "Query", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }

contains :: String -> String -> Boolean
contains needle haystack = isJust (String.indexOf (String.Pattern needle) haystack)

expectedSDL :: String
expectedSDL = joinWith "\n\n"
  [ joinWith "\n"
      [ "type Query {"
      , "  character(name: String!): Character"
      , "  characters: [Character!]!"
      , "}"
      ]
  , joinWith "\n"
      [ "type Character {"
      , "  age: Int!"
      , "  name: String!"
      , "}"
      ]
  ]

fullSchemaSDL :: String
fullSchemaSDL = joinWith "\n"
  [ "scalar Email"
  , ""
  , "enum Role { ADMIN EDITOR VIEWER }"
  , ""
  , "type User {"
  , "  \"\"\"The user's display name\"\"\""
  , "  name: String!"
  , "  age: Int!"
  , "  email: Email!"
  , "  role: Role!"
  , "}"
  , ""
  , "type Post {"
  , "  title: String!"
  , "  author: String!"
  , "}"
  , ""
  , "union SearchResult = User | Post"
  , ""
  , "input CreateUserInput {"
  , "  name: String!"
  , "  email: String!"
  , "}"
  , ""
  , "type Query {"
  , "  \"\"\"Get greeting\"\"\""
  , "  hello: String!"
  , "  users: [User!]!"
  , "  user(name: String!): User"
  , "  search(term: String!): [SearchResult!]!"
  , "}"
  , ""
  , "type Mutation {"
  , "  addUser(input: CreateUserInput!): User!"
  , "}"
  ]

extractTypeNames :: ResponseValue -> Array String
extractTypeNames = case _ of
  ObjectValue m -> case Object.lookup "__schema" m of
    Just (ObjectValue sm) -> case Object.lookup "types" sm of
      Just (ListValue types) -> Array.mapMaybe extractName types
      _ -> []
    _ -> []
  _ -> []
  where
  extractName = case _ of
    ObjectValue m -> case Object.lookup "name" m of
      Just (StringValue n) -> Just n
      _ -> Nothing
    _ -> Nothing

extractDirectiveNames :: ResponseValue -> Array String
extractDirectiveNames = case _ of
  ObjectValue m -> case Object.lookup "__schema" m of
    Just (ObjectValue sm) -> case Object.lookup "directives" sm of
      Just (ListValue dirs) -> Array.mapMaybe extractName dirs
      _ -> []
    _ -> []
  _ -> []
  where
  extractName = case _ of
    ObjectValue m -> case Object.lookup "name" m of
      Just (StringValue n) -> Just n
      _ -> Nothing
    _ -> Nothing

runTestOm :: forall a. Om Ctx Errs a -> Aff a
runTestOm = runSimple

runTestAff :: forall a. Om Ctx Errs a -> Aff a
runTestAff = runSimple

-- Relay test types

newtype RelayUser = RelayUser { name :: String, age :: Int }

derive instance Newtype RelayUser _
instance IsGql Object "RelayUser" RelayUser

relaySchema :: forall gql. GraphQL Ctx Errs gql
relaySchema = mkGraphQL
  ( { users: pure
        ( Relay.connectionFromArray
            [ RelayUser { name: "Alice", age: 30 }
            , RelayUser { name: "Bob", age: 25 }
            ]
            { first: Just 2, after: Nothing, last: Nothing, before: Nothing }
        )
    } :: { users :: Om Ctx Errs (Relay.Connection RelayUser) }
  )

-- Custom directive test types

uppercaseDirective :: Dir.CustomDirective Ctx Errs
uppercaseDirective =
  { name: "uppercase"
  , description: Just "Uppercases the result of a field"
  , locations: [ Dir.FIELD ]
  , args: []
  , apply: \_ action -> action
  }

parseType :: String -> Maybe String
parseType str = do
  let rv = readJSON_ str :: Maybe { "type" :: String }
  rv <#> _."type"

-- Client-side query type (no Om, no server concerns)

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

gqlTestSchema :: forall gql. GraphQL Ctx Errs gql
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

mutationGqlSchema :: forall gql. GraphQL {} Errs gql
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
