module Dev.Client where

import Prelude

import Data.Array as Array
import Data.Maybe (fromMaybe)
import Dev.Schema (Queries)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Prospero.Client (query, runSelection)

main :: Effect Unit
main = launchAff_ do
  result <- runSelection "/graphql" (q @"hello characters { name age }")
  liftEffect do
    setResult (render (fromMaybe { hello: "", characters: [] } result."data"))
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

foreign import setResult :: String -> Effect Unit
