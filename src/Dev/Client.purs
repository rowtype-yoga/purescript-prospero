module Dev.Client where

import Prelude

import Data.Array as Array
import Data.Array.NonEmpty as NEA
import Data.Maybe (Maybe(..))
import Dev.Schema (Queries)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Prospero.Client (query, runSelection)

main :: Effect Unit
main = launchAff_ do
  result <- runSelection "/graphql" (q @"hello characters { name age }")
  liftEffect $ setResult case result."data", result.errors of
    Just d, Nothing -> render d
    Just d, Just errs -> render d <> "\n\nerrors:\n" <> renderErrors errs
    Nothing, Just errs -> "errors:\n" <> renderErrors errs
    Nothing, Nothing -> "no data"
  where
  q = query @Queries

render :: { hello :: String, characters :: Array { name :: String, age :: Int } } -> String
render r = Array.intercalate "\n"
  [ "hello: " <> r.hello
  , ""
  , "characters:"
  , Array.intercalate "\n" (map renderChar r.characters)
  ]
  where
  renderChar c = "  - " <> c.name <> " (age " <> show c.age <> ")"

renderErrors errs = Array.intercalate "\n" (map (\e -> "  - " <> e.message) (NEA.toArray errs))

foreign import setResult :: String -> Effect Unit
