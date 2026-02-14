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
import Prospero.Execution (Selection(..), executeStep)
import Prospero.InputValue (InputValue(..))
import Prospero.Metadata (GqlName)
import Prospero.SDL (toSDL)
import Type.Function (type (#))
import Unsafe.Coerce (unsafeCoerce)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema, mkSchema, executeQuery)
import Prospero.Schema (resolve)
import Prospero.Step (Step)
import Test.Spec (describe, it)
import Test.Spec.Assertions (shouldEqual)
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
