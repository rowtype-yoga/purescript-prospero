module Prospero.Scalars where

import Prelude

import Data.Either (Either(..))
import Prospero.InputValue (InputValue(..), class FromInputValue)
import Prospero.ResponseValue (ResponseValue(..))

-- | GraphQL ID scalar — accepts both String and Int inputs
newtype ID = ID String

derive instance Eq ID
derive instance Ord ID
derive newtype instance Show ID

instance FromInputValue ID where
  fromInputValue = case _ of
    InputString s -> Right (ID s)
    InputInt i -> Right (ID (show i))
    v -> Left ("Expected ID (String or Int), got " <> show v)

idToResponseValue :: ID -> ResponseValue
idToResponseValue (ID s) = StringValue s
