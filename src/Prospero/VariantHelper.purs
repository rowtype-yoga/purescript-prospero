module Prospero.VariantHelper
  ( match
  , on
  , case_
  , tag
  ) where

import Prelude
import Data.Newtype (class Newtype, unwrap, wrap)
import Data.Symbol (class IsSymbol)
import Data.Variant (Variant)
import Data.Variant (case_, match, on, inj) as Variant
import Data.Variant.Internal (class VariantMatchCases)
import Prim.Row as Row
import Prim.RowList as RL
import Type.Proxy (Proxy(..))

match
  :: forall f rl r r1 r2 b
   . Newtype f (Variant r2)
  => RL.RowToList r rl
  => VariantMatchCases rl r1 b
  => Row.Union r1 () r2
  => Record r
  -> f
  -> b
match handlers v = Variant.match handlers (unwrap v)

on
  :: forall @sym f1 f2 a b r1 r2
   . Newtype f2 (Variant r2)
  => Newtype f1 (Variant r1)
  => Row.Cons sym a r1 r2
  => IsSymbol sym
  => (a -> b)
  -> (f1 -> b)
  -> f2
  -> b
on f g v = Variant.on (Proxy :: _ sym) f (g <<< wrap) (unwrap v)

case_ :: forall f a. Newtype f (Variant ()) => f -> a
case_ v = Variant.case_ (unwrap v)

tag
  :: forall @sym f a r1 r2
   . Newtype f (Variant r2)
  => Row.Cons sym a r1 r2
  => IsSymbol sym
  => a
  -> f
tag a = wrap (Variant.inj (Proxy :: _ sym) a)
