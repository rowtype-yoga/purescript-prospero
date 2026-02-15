module Prospero.InputValue where

import Prelude

import Data.Map (Map)
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype, wrap)
import Data.Traversable (traverse)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Record.Builder (Builder)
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

class FromInputValue a where
  fromInputValue :: InputValue -> Maybe a

instance FromInputValue String where
  fromInputValue (InputString s) = Just s
  fromInputValue _ = Nothing

instance FromInputValue Int where
  fromInputValue (InputInt i) = Just i
  fromInputValue _ = Nothing

instance FromInputValue Number where
  fromInputValue (InputNumber n) = Just n
  fromInputValue _ = Nothing

instance FromInputValue Boolean where
  fromInputValue (InputBoolean b) = Just b
  fromInputValue _ = Nothing

instance FromInputValue a => FromInputValue (Maybe a) where
  fromInputValue InputNull = Just Nothing
  fromInputValue v = Just <$> fromInputValue v

instance FromInputValue a => FromInputValue (Array a) where
  fromInputValue (InputList vs) = traverse fromInputValue vs
  fromInputValue _ = Nothing

instance
  ( RowToList r rl
  , FromInputRecord rl r
  ) =>
  FromInputValue (Record r) where
  fromInputValue (InputObject m) = fromInputRecord (Proxy :: _ rl) m
  fromInputValue _ = Nothing

newtypeFromInputValue :: forall a r rl. Newtype a (Record r) => RowToList r rl => FromInputRecord rl r => InputValue -> Maybe a
newtypeFromInputValue v = wrap <$> fromInputValue v

class FromInputRecord :: RL.RowList Type -> Row Type -> Constraint
class FromInputRecord rl r | rl -> r where
  fromInputRecord :: Proxy rl -> Map String InputValue -> Maybe (Record r)

instance FromInputRecord RL.Nil () where
  fromInputRecord _ _ = Just {}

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
    val <- Map.lookup key m
    parsed <- fromInputValue val
    rest <- fromInputRecord (Proxy :: _ tail) m
    Just (Builder.build (Builder.insert (Proxy :: _ name) parsed) rest)
