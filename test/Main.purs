module Test.Main where

import Prelude

import Data.Map as Map
import Data.String.Common (joinWith)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Data.Either (Either(..))
import Prospero.Execution (Selection(..), executeStep)
import Prospero.InputValue (InputValue(..))
import Prospero.Parser (parseQuery)
import Prospero.Metadata (GqlName)
import Prospero.SDL (toSDL)
import Type.Function (type (#))
import Unsafe.Coerce (unsafeCoerce)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema, mkSchema, executeQuery)
import Prospero.Schema (resolve)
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

testResolve :: Character -> Step Ctx Errs
testResolve = resolve

main :: Effect Unit
main = launchAff_ $ runSpec [ consoleReporter ] do
  describe "Prospero" do
    describe "Schema resolution" do
      it "resolves scalar fields" do
        let step = testResolve alice
        result <- runTestOm $ executeStep [ Field "name" [], Field "age" [] ] step
        result `shouldEqual` ObjectValue
          ( Map.fromFoldable
              [ "age" /\ IntValue 30
              , "name" /\ StringValue "Alice"
              ]
          )

      it "resolves array fields" do
        result <- runTestOm $ executeQuery testSchema
          [ Field "characters" [ Field "name" [] ] ]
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
          [ FieldWithArgs "character" args [ Field "name" [], Field "age" [] ] ]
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
          [ FieldWithArgs "character" args [ Field "name" [] ] ]
        result `shouldEqual` ObjectValue
          (Map.fromFoldable [ "character" /\ NullValue ])

    describe "SDL generation" do
      it "renders the schema as GraphQL SDL" do
        let sdl = toSDL testSchema
        sdl `shouldEqual` expectedSDL

    describe "Query parsing" do
      it "parses simple fields" do
        parseQuery "{ name age }" `shouldEqual` Right
          [ Field "name" []
          , Field "age" []
          ]

      it "parses nested selections" do
        parseQuery "{ characters { name } }" `shouldEqual` Right
          [ Field "characters" [ Field "name" [] ]
          ]

      it "parses fields with arguments" do
        parseQuery """{ character(name: "Alice") { name age } }""" `shouldEqual` Right
          [ FieldWithArgs "character"
              (Map.fromFoldable [ "name" /\ InputString "Alice" ])
              [ Field "name" [], Field "age" [] ]
          ]

      it "parses named queries" do
        parseQuery "query GetCharacters { characters { name } }" `shouldEqual` Right
          [ Field "characters" [ Field "name" [] ]
          ]

      it "parses integer arguments" do
        parseQuery "{ user(age: 30) { name } }" `shouldEqual` Right
          [ FieldWithArgs "user"
              (Map.fromFoldable [ "age" /\ InputInt 30 ])
              [ Field "name" [] ]
          ]

      it "parses boolean arguments" do
        parseQuery "{ users(active: true) { name } }" `shouldEqual` Right
          [ FieldWithArgs "users"
              (Map.fromFoldable [ "active" /\ InputBoolean true ])
              [ Field "name" [] ]
          ]

      it "parses null arguments" do
        parseQuery "{ user(name: null) { age } }" `shouldEqual` Right
          [ FieldWithArgs "user"
              (Map.fromFoldable [ "name" /\ InputNull ])
              [ Field "age" [] ]
          ]

      it "parses mutation operations" do
        parseQuery "mutation CreateUser { createUser { name } }" `shouldEqual` Right
          [ Field "createUser" [ Field "name" [] ]
          ]

      it "parses subscription operations" do
        parseQuery "subscription OnMessage { newMessage { text } }" `shouldEqual` Right
          [ Field "newMessage" [ Field "text" [] ]
          ]

      it "parses variable definitions" do
        parseQuery """query GetChar($name: String!) { character(name: "x") { age } }""" `shouldEqual` Right
          [ FieldWithArgs "character"
              (Map.fromFoldable [ "name" /\ InputString "x" ])
              [ Field "age" [] ]
          ]

      it "parses directives on fields" do
        parseQuery "{ name @skip(if: true) age }" `shouldEqual` Right
          [ Field "name" []
          , Field "age" []
          ]

      it "parses block strings" do
        let q = "{ field(desc: \"\"\"hello world\"\"\") { name } }"
        parseQuery q `shouldEqual` Right
          [ FieldWithArgs "field"
              (Map.fromFoldable [ "desc" /\ InputString "hello world" ])
              [ Field "name" [] ]
          ]

      it "parses enum values" do
        parseQuery "{ hero(episode: EMPIRE) { name } }" `shouldEqual` Right
          [ FieldWithArgs "hero"
              (Map.fromFoldable [ "episode" /\ InputEnum "EMPIRE" ])
              [ Field "name" [] ]
          ]

      it "parses multiple arguments" do
        parseQuery """{ user(name: "Alice", age: 30) { name } }""" `shouldEqual` Right
          [ FieldWithArgs "user"
              (Map.fromFoldable [ "age" /\ InputInt 30, "name" /\ InputString "Alice" ])
              [ Field "name" [] ]
          ]

      it "parses comments" do
        parseQuery "{ # this is a comment\n  name\n  age\n}" `shouldEqual` Right
          [ Field "name" []
          , Field "age" []
          ]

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

runTestOm :: forall a. Om Ctx Errs a -> Aff a
runTestOm = runOm {} { exception: \err -> liftEffect (throwException err) }
