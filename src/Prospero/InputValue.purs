module Prospero.InputValue where

import Prelude

import Data.Either (Either(..), note)
import Data.Bifunctor (lmap)
import Data.Map (Map)
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype, wrap)
import Prospero.Metadata (Defaulted)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Data.Traversable (traverse)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Record.Builder as Builder
import Type.Proxy (Proxy(..))

data InputValue
  = InputString String
  | InputInt Int
  | InputNumber Number
  | InputBoolean Boolean
  | InputEnum String
  | InputObject (Map String InputValue)
  | InputList (Array InputValue)
  | InputNull

derive instance Eq InputValue
derive instance Ord InputValue

instance Show InputValue where
  show = case _ of
    InputString s -> "InputString " <> show s
    InputInt i -> "InputInt " <> show i
    InputNumber n -> "InputNumber " <> show n
    InputBoolean b -> "InputBoolean " <> show b
    InputEnum s -> "InputEnum " <> show s
    InputObject m -> "InputObject " <> show m
    InputList vs -> "InputList " <> show vs
    InputNull -> "InputNull"

data InputError
  = MissingArgument String
  | TypeMismatch { expected :: String, got :: InputValue }
  | ArgumentError { argument :: String, error :: InputError }
  | UnknownEnumValue String

derive instance Eq InputError

instance Show InputError where
  show = case _ of
    MissingArgument name -> "Missing required argument '" <> name <> "'"
    TypeMismatch { expected, got } -> "Expected " <> expected <> ", got " <> show got
    ArgumentError { argument, error } -> "Argument '" <> argument <> "': " <> show error
    UnknownEnumValue value -> "Unknown enum value '" <> value <> "'"

class FromInputValue a where
  fromInputValue :: InputValue -> Either InputError a

instance FromInputValue String where
  fromInputValue (InputString s) = Right s
  fromInputValue v = Left (TypeMismatch { expected: "String", got: v })

instance FromInputValue Int where
  fromInputValue (InputInt i) = Right i
  fromInputValue v = Left (TypeMismatch { expected: "Int", got: v })

instance FromInputValue Number where
  fromInputValue (InputNumber n) = Right n
  fromInputValue v = Left (TypeMismatch { expected: "Number", got: v })

instance FromInputValue Boolean where
  fromInputValue (InputBoolean b) = Right b
  fromInputValue v = Left (TypeMismatch { expected: "Boolean", got: v })

instance FromInputValue a => FromInputValue (Maybe a) where
  fromInputValue InputNull = Right Nothing
  fromInputValue v = Just <$> fromInputValue v

instance FromInputValue a => FromInputValue (Array a) where
  fromInputValue (InputList vs) = traverse fromInputValue vs
  fromInputValue v = Left (TypeMismatch { expected: "List", got: v })

instance FromInputValue a => FromInputValue (Defaulted value a) where
  fromInputValue v = wrap <$> fromInputValue v

instance
  ( RowToList r rl
  , FromInputRecord rl r
  ) =>
  FromInputValue (Record r) where
  fromInputValue (InputObject m) = fromInputRecord (Proxy :: _ rl) m
  fromInputValue v = Left (TypeMismatch { expected: "Object", got: v })

newtypeFromInputValue :: forall a r rl. Newtype a (Record r) => RowToList r rl => FromInputRecord rl r => InputValue -> Either InputError a
newtypeFromInputValue v = wrap <$> fromInputValue v

class FromInputRecord :: RL.RowList Type -> Row Type -> Constraint
class FromInputRecord rl r | rl -> r where
  fromInputRecord :: Proxy rl -> Map String InputValue -> Either InputError (Record r)

instance FromInputRecord RL.Nil () where
  fromInputRecord _ _ = Right {}

instance
  ( IsSymbol name
  , FromInputValue ty
  , FromInputRecord tail tailRow
  , Row.Cons name ty tailRow r
  , Row.Lacks name tailRow
  ) =>
  FromInputRecord (RL.Cons name ty tail) r where
  fromInputRecord _ m = do
    let key = reflectSymbol (Proxy :: _ name)
    val <- note (MissingArgument key) (Map.lookup key m)
    parsed <- lmap (\err -> ArgumentError { argument: key, error: err }) (fromInputValue val)
    rest <- fromInputRecord (Proxy :: _ tail) m
    Right (Builder.build (Builder.insert (Proxy :: _ name) parsed) rest)
