module Prospero.Scalars where

import Prelude

import Data.Maybe (Maybe(..))
import Prospero.InputValue (InputValue(..), class FromInputValue)
import Prospero.ResponseValue (ResponseValue(..))

-- | GraphQL ID scalar — accepts both String and Int inputs
newtype ID = ID String

derive instance Eq ID
derive instance Ord ID
derive newtype instance Show ID

instance FromInputValue ID where
  fromInputValue = case _ of
    InputString s -> Just (ID s)
    InputInt i -> Just (ID (show i))
    _ -> Nothing

idToResponseValue :: ID -> ResponseValue
idToResponseValue (ID s) = StringValue s
