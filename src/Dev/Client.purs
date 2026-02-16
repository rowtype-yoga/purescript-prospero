module Dev.Client where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Prospero.Client (query, runSelection)

main :: Effect Unit
main = launchAff_ do
  result <- runSelection "/graphql" (query @API @"hello characters { name age }")
  liftEffect do
    setResult (render result)

-- Client-side query type (no Om, no server deps)

type API =
  { hello :: String
  , characters :: Array { name :: String, age :: Int }
  }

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
