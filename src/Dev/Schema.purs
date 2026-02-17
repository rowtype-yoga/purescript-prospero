module Dev.Schema where

import Data.Maybe (Maybe)
import Data.Newtype (class Newtype)
import Prospero.Metadata (class IsGql, Object)

type Queries =
  { hello :: String
  , characters :: Array Character
  , character :: { name :: String } -> Maybe Character
  }

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }
