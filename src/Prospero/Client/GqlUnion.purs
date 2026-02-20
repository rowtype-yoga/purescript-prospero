module Prospero.Client.GqlUnion
  ( GqlUnion(..)
  , class ReadGqlUnion, readGqlUnionImpl
  , match
  , on
  , case_
  ) where

import Prelude

import Control.Alt ((<|>))
import Data.Newtype (class Newtype)
import Data.Maybe (Maybe(..))
import Data.String.CodeUnits as SCU
import Data.String.Common (toLower) as String
import Data.Symbol (class IsSymbol, reflectSymbol)
import Data.Variant (Variant, inj)
import Data.Variant (case_, match, on) as Variant
import Data.Variant.Internal (class VariantMatchCases)
import Foreign (F, ForeignError(..), fail) as F
import Foreign (Foreign)
import Foreign.Index (readProp) as F
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Type.Proxy (Proxy(..))
import Yoga.JSON (class ReadForeign, readImpl)

lowercaseFirst :: String -> String
lowercaseFirst s = case SCU.uncons s of
  Nothing -> s
  Just { head: c, tail } -> String.toLower (SCU.singleton c) <> tail

newtype GqlUnion (row :: Row Type) = GqlUnion (Variant row)

instance Newtype (GqlUnion row) (Variant row)

match
  :: forall rl r r1 r2 b
   . RL.RowToList r rl
  => VariantMatchCases rl r1 b
  => Row.Union r1 () r2
  => Record r
  -> GqlUnion r2
  -> b
match handlers (GqlUnion v) = Variant.match handlers v

on
  :: forall @sym a b r1 r2
   . Row.Cons sym a r1 r2
  => IsSymbol sym
  => (a -> b)
  -> (GqlUnion r1 -> b)
  -> GqlUnion r2
  -> b
on f g (GqlUnion v) = Variant.on (Proxy :: _ sym) f (g <<< GqlUnion) v

case_ :: forall a. GqlUnion () -> a
case_ (GqlUnion v) = Variant.case_ v

instance
  ( RowToList row rl
  , ReadGqlUnion rl row
  ) =>
  ReadForeign (GqlUnion row) where
  readImpl o = readGqlUnionImpl (Proxy :: _ rl) o

class ReadGqlUnion (rl :: RL.RowList Type) (row :: Row Type) where
  readGqlUnionImpl :: Proxy rl -> Foreign -> F.F (GqlUnion row)

instance ReadGqlUnion RL.Nil row where
  readGqlUnionImpl _ _ = F.fail (F.ForeignError "No matching __typename for union")

instance
  ( IsSymbol name
  , ReadForeign ty
  , Row.Cons name ty trash row
  , ReadGqlUnion tail row
  ) =>
  ReadGqlUnion (RL.Cons name ty tail) row where
  readGqlUnionImpl _ o =
    readGqlUnionImpl (Proxy :: _ tail) o <|> do
      typeName <- F.readProp "__typename" o >>= readImpl
      if lowercaseFirst typeName == reflectSymbol (Proxy :: _ name) then do
        value :: ty <- readImpl o
        pure (GqlUnion (inj (Proxy :: _ name) value))
      else
        F.fail (F.ForeignError ("__typename did not match " <> reflectSymbol (Proxy :: _ name)))
