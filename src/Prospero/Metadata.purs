module Prospero.Metadata where

import Data.Maybe (Maybe(..))
import Data.Reflectable (class Reflectable, reflectType)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)

class HasGqlDescription :: Type -> Constraint
class HasGqlDescription ty where
  gqlDescription :: Proxy ty -> Maybe String

instance IsSymbol desc => HasGqlDescription (Described desc a) where
  gqlDescription _ = Just (reflectSymbol (Proxy :: _ desc))
else instance HasGqlDescription a => HasGqlDescription (Named gqlName a) where
  gqlDescription _ = gqlDescription (Proxy :: _ a)
else instance HasGqlDescription ty where
  gqlDescription _ = Nothing

class HasGqlDeprecated :: Type -> Constraint
class HasGqlDeprecated ty where
  gqlDeprecationReason :: Proxy ty -> Maybe String

instance IsSymbol reason => HasGqlDeprecated (Deprecated reason a) where
  gqlDeprecationReason _ = Just (reflectSymbol (Proxy :: _ reason))
else instance HasGqlDeprecated a => HasGqlDeprecated (Named gqlName a) where
  gqlDeprecationReason _ = gqlDeprecationReason (Proxy :: _ a)
else instance HasGqlDeprecated ty where
  gqlDeprecationReason _ = Nothing

-- Kind tags for IsGql

foreign import data Object :: Type
foreign import data Enum :: Type
foreign import data Union :: Type
foreign import data Interface :: Type
foreign import data Scalar :: Type
foreign import data InputObject :: Type

class IsGql :: Type -> Symbol -> Type -> Constraint
class IsGql kind name a | a -> kind name

class HasGqlCost :: Type -> Constraint
class HasGqlCost ty where
  gqlCost :: Proxy ty -> Int

instance Reflectable cost Int => HasGqlCost (Cost cost a) where
  gqlCost _ = reflectType (Proxy :: _ cost)
else instance HasGqlCost a => HasGqlCost (Described desc a) where
  gqlCost _ = gqlCost (Proxy :: _ a)
else instance HasGqlCost a => HasGqlCost (Deprecated reason a) where
  gqlCost _ = gqlCost (Proxy :: _ a)
else instance HasGqlCost a => HasGqlCost (Named gqlName a) where
  gqlCost _ = gqlCost (Proxy :: _ a)
else instance HasGqlCost ty where
  gqlCost _ = 1

-- Field-level metadata wrappers

data Described :: Symbol -> Type -> Type
data Described desc a

described :: forall @desc a. a -> Described desc a
described = unsafeCoerce

data Deprecated :: Symbol -> Type -> Type
data Deprecated reason a

deprecated :: forall @reason a. a -> Deprecated reason a
deprecated = unsafeCoerce

data Cost :: Int -> Type -> Type
data Cost cost a

cost :: forall @cost a. a -> Cost cost a
cost = unsafeCoerce

data MaxAge :: Int -> Type -> Type
data MaxAge seconds a

maxAge :: forall @seconds a. a -> MaxAge seconds a
maxAge = unsafeCoerce

data Private :: Type -> Type
data Private a

private :: forall a. a -> Private a
private = unsafeCoerce

data Named :: Symbol -> Type -> Type
data Named gqlName a

named :: forall @gqlName a. a -> Named gqlName a
named = unsafeCoerce

data Name :: Symbol -> Type -> Type
data Name name a

nameType :: forall @name a. a -> Name name a
nameType = unsafeCoerce

data Excluded :: Type -> Type
data Excluded a

excluded :: forall a. a -> Excluded a
excluded = unsafeCoerce

-- Field exclusion check

class HasGqlExcluded :: Type -> Constraint
class HasGqlExcluded ty where
  gqlExcluded :: Proxy ty -> Boolean

instance HasGqlExcluded (Excluded a) where
  gqlExcluded _ = true
else instance HasGqlExcluded ty where
  gqlExcluded _ = false

-- Field name override

class HasGqlName :: Type -> Constraint
class HasGqlName ty where
  gqlFieldName :: Proxy ty -> Maybe String

instance IsSymbol gqlName => HasGqlName (Named gqlName a) where
  gqlFieldName _ = Just (reflectSymbol (Proxy :: _ gqlName))
else instance HasGqlName a => HasGqlName (Described desc a) where
  gqlFieldName _ = gqlFieldName (Proxy :: _ a)
else instance HasGqlName a => HasGqlName (Deprecated reason a) where
  gqlFieldName _ = gqlFieldName (Proxy :: _ a)
else instance HasGqlName a => HasGqlName (Cost cost a) where
  gqlFieldName _ = gqlFieldName (Proxy :: _ a)
else instance HasGqlName a => HasGqlName (MaxAge seconds a) where
  gqlFieldName _ = gqlFieldName (Proxy :: _ a)
else instance HasGqlName a => HasGqlName (Private a) where
  gqlFieldName _ = gqlFieldName (Proxy :: _ a)
else instance HasGqlName ty where
  gqlFieldName _ = Nothing

-- Cache control extraction

type CacheHint = { maxAge :: Maybe Int, isPrivate :: Boolean }

class HasGqlCacheControl :: Type -> Constraint
class HasGqlCacheControl ty where
  gqlCacheControl :: Proxy ty -> CacheHint

instance Reflectable seconds Int => HasGqlCacheControl (MaxAge seconds a) where
  gqlCacheControl _ = { maxAge: Just (reflectType (Proxy :: _ seconds)), isPrivate: false }
else instance HasGqlCacheControl a => HasGqlCacheControl (Private a) where
  gqlCacheControl _ = (gqlCacheControl (Proxy :: _ a)) { isPrivate = true }
else instance HasGqlCacheControl a => HasGqlCacheControl (Described desc a) where
  gqlCacheControl _ = gqlCacheControl (Proxy :: _ a)
else instance HasGqlCacheControl a => HasGqlCacheControl (Deprecated reason a) where
  gqlCacheControl _ = gqlCacheControl (Proxy :: _ a)
else instance HasGqlCacheControl a => HasGqlCacheControl (Cost cost a) where
  gqlCacheControl _ = gqlCacheControl (Proxy :: _ a)
else instance HasGqlCacheControl a => HasGqlCacheControl (Named gqlName a) where
  gqlCacheControl _ = gqlCacheControl (Proxy :: _ a)
else instance HasGqlCacheControl ty where
  gqlCacheControl _ = { maxAge: Nothing, isPrivate: false }
