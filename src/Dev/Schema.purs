module Dev.Schema where

import Prelude

import Data.Maybe (Maybe)
import Data.Newtype (class Newtype)
import Prospero.GqlQuery (Query)
import Prospero.Metadata (class IsGql, Object)

type Queries =
  { hello :: Query Unit String
  , characters :: Query Unit (Array Character)
  , character :: Query { name :: String } (Maybe Character)
  }

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character
