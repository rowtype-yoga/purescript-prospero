module Dev.Client where

import Prelude

import Data.Array as Array
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Array.NonEmpty as NEA
import Dev.Schema (Queries)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Prospero.Client (QueryResult(..), selection, runSelection)

main :: Effect Unit
main = launchAff_ do
  result <- runSelection "/graphql" {} (q @"hello characters { name age }")
  liftEffect $ setResult case result of
    Success d -> render d
    PartialSuccess d errs -> render d <> "\n\nerrors:\n" <> renderErrors errs
    Failure errs -> "errors:\n" <> renderErrors errs
  where
  q = selection @Queries

render :: { hello :: String, characters :: Array { name :: String, age :: Int } } -> String
render r = Array.intercalate "\n"
  [ "hello: " <> r.hello
  , ""
  , "characters:"
  , Array.intercalate "\n" (map renderChar r.characters)
  ]
  where
  renderChar c = "  - " <> c.name <> " (age " <> show c.age <> ")"

renderErrors :: NonEmptyArray { message :: String } -> String
renderErrors errs = Array.intercalate "\n" (map (\e -> "  - " <> e.message) (NEA.toArray errs))

foreign import setResult :: String -> Effect Unit
