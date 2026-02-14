module Test.Main where

import Prelude

import Data.Generic.Rep (class Generic)
import Data.Array as Array
import Data.Map as Map
import Data.String.Common (joinWith)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Data.Either (Either(..))
import Prospero.Execution (Selection(..), executeStep, field, fieldWithArgs)
import Prospero.InputValue (class FromInputValue, fromInputValue, InputValue(..))
import Prospero.Parser (parseQuery, parseOperation)
import Prospero.Parser.AST (OperationType(..))
import Prospero.Metadata (GqlEnum, GqlName, GqlUnion)
import Prospero.SDL (toSDL)
import Prospero.Schema (resolve, genericFromInputValue)
import Type.Function (type (#))
import Unsafe.Coerce (unsafeCoerce)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema, mkSchema, mkSchemaWithMutations, executeQuery, executeOperation)
import Prospero.Step (Step)
import Test.Spec (describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)
import Yoga.Om (Om, runOm)

type Character = { name :: String, age :: Int } # GqlName "Character"

alice :: Character
alice = unsafeCoerce { name: "Alice", age: 30 }

bob :: Character
bob = unsafeCoerce { name: "Bob", age: 25 }

data Episode = NewHope | Empire | Jedi

derive instance Generic Episode _
derive instance Eq Episode

instance Show Episode where
  show NewHope = "NewHope"
  show Empire = "Empire"
  show Jedi = "Jedi"

instance FromInputValue Episode where
  fromInputValue = genericFromInputValue

type Episode' = Episode # GqlEnum "Episode"

data SearchResult = AsHuman Character | AsDroid Character

derive instance Generic SearchResult _

type SearchResult' = SearchResult # GqlUnion "SearchResult"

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
type Errs = ()

testSchema :: forall gql. Schema Ctx Errs gql
testSchema = mkSchema (queries :: Queries Ctx Errs)

enumSchema :: forall gql. Schema Ctx Errs gql
enumSchema = mkSchema { episode: pure (unsafeCoerce Empire :: Episode') :: Om Ctx Errs Episode' }

unionSchema :: forall gql. Schema Ctx Errs gql
unionSchema = mkSchema { search: pure (unsafeCoerce (AsDroid bob) :: SearchResult') :: Om Ctx Errs SearchResult' }

testResolve :: Character -> Step Ctx Errs
testResolve = resolve

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "Prospero" do
    describe "Schema resolution" do
      it "resolves scalar fields" do
        let step = testResolve alice
        result <- runTestOm $ executeStep [ field "name" [], field "age" [] ] step
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "age" /\ IntValue 30
              , "name" /\ StringValue "Alice"
              ]
          )

      it "resolves array fields" do
        result <- runTestOm $ executeQuery testSchema
          [ field "characters" [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "characters" /\ ListValue
                  [ ObjectValue (Map.fromFoldable [ "name" /\ StringValue "Alice" ])
                  , ObjectValue (Map.fromFoldable [ "name" /\ StringValue "Bob" ])
                  ]
              ]
          )

      it "resolves fields with arguments" do
        let args = Map.fromFoldable [ "name" /\ InputString "Alice" ]
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "character" args [ field "name" [], field "age" [] ] ]
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "character" /\ ObjectValue
                  ( Map.fromFoldable
                      [ "age" /\ IntValue 30
                      , "name" /\ StringValue "Alice"
                      ]
                  )
              ]
          )

      it "resolves missing field arguments to null" do
        let args = Map.fromFoldable [ "name" /\ InputString "Nobody" ]
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "character" args [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          (Map.fromFoldable [ "character" /\ NullValue ])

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
              ( Map.fromFoldable
                  [ "a" /\ ObjectValue
                      (Map.fromFoldable [ "name" /\ StringValue "Alice" ])
                  ]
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
              ( Map.fromFoldable
                  [ "character" /\ ObjectValue
                      (Map.fromFoldable [ "name" /\ StringValue "Alice" ])
                  ]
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
              ( Map.fromFoldable
                  [ "character" /\ ObjectValue
                      ( Map.fromFoldable
                          [ "age" /\ IntValue 30
                          , "name" /\ StringValue "Alice"
                          ]
                      )
                  ]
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
        let schema = mkSchemaWithMutations (queries :: Queries Ctx Errs) mutations
        case parseOperation "mutation { greet }" Map.empty of
          Left err -> fail err
          Right op -> do
            result <- runTestOm $ executeOperation schema op
            result `shouldEqual` ObjectValue
              (Map.fromFoldable [ "greet" /\ StringValue "hello" ])

    describe "Enums" do
      it "resolves enum value" do
        let step = resolve @Ctx @Errs (unsafeCoerce NewHope :: Episode')
        result <- runTestOm $ executeStep [] step
        result `shouldEqual` EnumValue "NewHope"

      it "parses enum as input via FromInputValue" do
        let parsed = fromInputValue (InputEnum "Empire") :: Maybe Episode
        parsed `shouldEqual` Just Empire

      it "rejects unknown enum value" do
        let parsed = fromInputValue (InputEnum "Unknown") :: Maybe Episode
        parsed `shouldEqual` Nothing

      it "resolves enum in schema field" do
        result <- runTestOm $ executeQuery enumSchema [ field "episode" [] ]
        result `shouldEqual` ObjectValue
          (Map.fromFoldable [ "episode" /\ EnumValue "Empire" ])

      it "renders enum SDL" do
        let sdl = toSDL enumSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Object {"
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
        let step = resolve @Ctx @Errs (unsafeCoerce (AsHuman alice) :: SearchResult')
        result <- runTestOm $ executeStep [ field "name" [] ] step
        result `shouldEqual` ObjectValue
          (Map.fromFoldable [ "name" /\ StringValue "Alice" ])

      it "resolves union in schema field" do
        result <- runTestOm $ executeQuery unionSchema [ field "search" [ field "name" [] ] ]
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "search" /\ ObjectValue
                  (Map.fromFoldable [ "name" /\ StringValue "Bob" ])
              ]
          )

      it "renders union SDL" do
        let sdl = toSDL unionSchema
        sdl `shouldEqual` joinWith "\n\n"
          [ joinWith "\n"
              [ "type Object {"
              , "  search: SearchResult!"
              , "}"
              ]
          , "union SearchResult = Character | Character"
          ]

    describe "Introspection" do
      it "__typename on nested object" do
        result <- runTestOm $ executeQuery testSchema
          [ field "characters" [ field "__typename" [], field "name" [] ] ]
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "characters" /\ ListValue
                  [ ObjectValue (Map.fromFoldable [ "__typename" /\ StringValue "Character", "name" /\ StringValue "Alice" ])
                  , ObjectValue (Map.fromFoldable [ "__typename" /\ StringValue "Character", "name" /\ StringValue "Bob" ])
                  ]
              ]
          )

      it "__typename on query root" do
        result <- runTestOm $ executeQuery testSchema [ field "__typename" [] ]
        result `shouldEqual` ObjectValue
          (Map.fromFoldable [ "__typename" /\ StringValue "Object" ])

      it "__schema queryType" do
        result <- runTestOm $ executeQuery testSchema
          [ field "__schema" [ field "queryType" [ field "name" [] ] ] ]
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "__schema" /\ ObjectValue
                  ( Map.fromFoldable
                      [ "queryType" /\ ObjectValue
                          (Map.fromFoldable [ "name" /\ StringValue "Object" ])
                      ]
                  )
              ]
          )

      it "__schema types includes user and built-in types" do
        result <- runTestOm $ executeQuery testSchema
          [ field "__schema" [ field "types" [ field "name" [] ] ] ]
        let typeNames = extractTypeNames result
        Array.elem "Object" typeNames `shouldEqual` true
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
          ( Map.fromFoldable
              [ "__type" /\ ObjectValue
                  ( Map.fromFoldable
                      [ "kind" /\ EnumValue "OBJECT"
                      , "name" /\ StringValue "Character"
                      , "fields" /\ ListValue
                          [ ObjectValue (Map.fromFoldable [ "name" /\ StringValue "age" ])
                          , ObjectValue (Map.fromFoldable [ "name" /\ StringValue "name" ])
                          ]
                      ]
                  )
              ]
          )

      it "__type unknown returns null" do
        result <- runTestOm $ executeQuery testSchema
          [ fieldWithArgs "__type" (Map.fromFoldable [ "name" /\ InputString "Unknown" ])
              [ field "name" [] ]
          ]
        result `shouldEqual` ObjectValue
          (Map.fromFoldable [ "__type" /\ NullValue ])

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
              ( Map.fromFoldable
                  [ "characters" /\ ListValue
                      [ ObjectValue (Map.fromFoldable [ "__typename" /\ StringValue "Character", "name" /\ StringValue "Alice" ])
                      , ObjectValue (Map.fromFoldable [ "__typename" /\ StringValue "Character", "name" /\ StringValue "Bob" ])
                      ]
                  ]
              )

    describe "End-to-end" do
      it "parses and executes a query" do
        case parseQuery """{ character(name: "Alice") { name age } }""" of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Map.fromFoldable
                  [ "character" /\ ObjectValue
                      ( Map.fromFoldable
                          [ "age" /\ IntValue 30
                          , "name" /\ StringValue "Alice"
                          ]
                      )
                  ]
              )

      it "parses and executes a list query" do
        case parseQuery "{ characters { name } }" of
          Left err -> fail err
          Right sels -> do
            result <- runTestOm $ executeQuery testSchema sels
            result `shouldEqual` ObjectValue
              ( Map.fromFoldable
                  [ "characters" /\ ListValue
                      [ ObjectValue (Map.fromFoldable [ "name" /\ StringValue "Alice" ])
                      , ObjectValue (Map.fromFoldable [ "name" /\ StringValue "Bob" ])
                      ]
                  ]
              )

expectedSDL :: String
expectedSDL = joinWith "\n\n"
  [ joinWith "\n"
      [ "type Object {"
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

extractTypeNames :: ResponseValue -> Array String
extractTypeNames = case _ of
  ObjectValue m -> case Map.lookup "__schema" m of
    Just (ObjectValue sm) -> case Map.lookup "types" sm of
      Just (ListValue types) -> Array.mapMaybe extractName types
      _ -> []
    _ -> []
  _ -> []
  where
  extractName = case _ of
    ObjectValue m -> case Map.lookup "name" m of
      Just (StringValue n) -> Just n
      _ -> Nothing
    _ -> Nothing

extractDirectiveNames :: ResponseValue -> Array String
extractDirectiveNames = case _ of
  ObjectValue m -> case Map.lookup "__schema" m of
    Just (ObjectValue sm) -> case Map.lookup "directives" sm of
      Just (ListValue dirs) -> Array.mapMaybe extractName dirs
      _ -> []
    _ -> []
  _ -> []
  where
  extractName = case _ of
    ObjectValue m -> case Map.lookup "name" m of
      Just (StringValue n) -> Just n
      _ -> Nothing
    _ -> Nothing

runTestOm :: forall a. Om Ctx Errs a -> Aff a
runTestOm = runOm {} { exception: \err -> liftEffect (throwException err) }
