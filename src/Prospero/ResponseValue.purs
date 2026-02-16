module Prospero.ResponseValue where

import Prelude

import Control.Alt ((<|>))
import Control.Monad.Except (runExcept)
import Data.Either (hush)
import Data.Foldable (intercalate)
import Data.Maybe (Maybe(..), fromMaybe)
import Data.Traversable (traverse)
import Data.Tuple.Nested ((/\))
import Data.Nullable (toNullable)
import Foreign (Foreign, isArray, isNull, isUndefined, readArray, readBoolean, readInt, readNumber, readString, tagOf, unsafeToForeign)
import Foreign.Object (Object)
import Foreign.Object as Object
import Unsafe.Coerce (unsafeCoerce)
import Yoga.JSON (class ReadForeign, class WriteForeign, readImpl, writeImpl)

data ResponseValue
  = ObjectValue (Object ResponseValue)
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
      let fields = Object.toUnfoldable m :: Array _
      let showField (k /\ v) = k <> ": " <> show v
      "{" <> intercalate ", " (map showField fields) <> "}"
    ListValue vs -> "[" <> intercalate ", " (map show vs) <> "]"
    StringValue s -> show s
    IntValue i -> show i
    NumberValue n -> show n
    BooleanValue b -> show b
    EnumValue s -> s
    NullValue -> "null"

instance WriteForeign ResponseValue where
  writeImpl = case _ of
    StringValue s -> writeImpl s
    IntValue i -> writeImpl i
    NumberValue n -> writeImpl n
    BooleanValue b -> writeImpl b
    EnumValue s -> writeImpl s
    NullValue -> unsafeToForeign (toNullable Nothing :: _ Unit)
    ListValue arr -> writeImpl (map writeImpl arr)
    ObjectValue m -> writeImpl (map writeImpl m)

instance ReadForeign ResponseValue where
  readImpl f = read f
    where
    read v
      | isNull v || isUndefined v = pure NullValue
      | tagOf v == "Boolean" = BooleanValue <$> readBoolean v
      | tagOf v == "Number" = (IntValue <$> readInt v) <|> (NumberValue <$> readNumber v)
      | tagOf v == "String" = StringValue <$> readString v
      | isArray v = do
          arr <- readArray v
          ListValue <$> traverse readImpl arr
      | tagOf v == "Object" = do
          let obj = unsafeCoerce v :: Object Foreign
          vals <- traverse readImpl obj
          pure (ObjectValue vals)
      | otherwise = pure NullValue

responseValueToForeign :: ResponseValue -> Foreign
responseValueToForeign = writeImpl

foreignToResponseValue :: Foreign -> ResponseValue
foreignToResponseValue f = fromMaybe NullValue (hush (runExcept (readImpl f)))
