module Prospero.ResponseValue where

import Prelude

import Data.Map (Map)
import Data.Map as Map
import Data.Tuple.Nested ((/\))
import Data.Foldable (intercalate)

data ResponseValue
  = ObjectValue (Map String ResponseValue)
  | ListValue (Array ResponseValue)
  | StringValue String
  | IntValue Int
  | NumberValue Number
  | BooleanValue Boolean
  | EnumValue String
  | NullValue

derive instance Eq ResponseValue
derive instance Ord ResponseValue

instance Show ResponseValue where
  show = case _ of
    ObjectValue m -> do
      let fields = Map.toUnfoldable m :: Array _
      let showField (k /\ v) = k <> ": " <> show v
      "{" <> intercalate ", " (map showField fields) <> "}"
    ListValue vs -> "[" <> intercalate ", " (map show vs) <> "]"
    StringValue s -> show s
    IntValue i -> show i
    NumberValue n -> show n
    BooleanValue b -> show b
    EnumValue s -> s
    NullValue -> "null"
