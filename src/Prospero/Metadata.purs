module Prospero.Metadata
  ( class HasGqlDescription
  , gqlDescription
  , class HasGqlDeprecated
  , gqlDeprecationReason
  , class HasGqlDefaultValue
  , gqlDefaultValue
  , class IsGql
  , Object
  , Enum
  , Union
  , Interface
  , Scalar
  , InputObject
  , Transparent
  , class HasGqlCost
  , gqlCost
  , Described
  , described
  , Deprecated
  , deprecated
  , Defaulted
  , defaulted
  , Cost
  , cost
  , MaxAge
  , maxAge
  , Private
  , private
  , Named
  , named
  , Name
  , nameType
  , Excluded
  , excluded
  , class HasGqlExcluded
  , gqlExcluded
  , class HasGqlName
  , gqlFieldName
  , CacheHint
  , class HasGqlCacheControl
  , gqlCacheControl
  ) where

import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.Reflectable (class Reflectable, reflectType)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Safe.Coerce (coerce)
import Type.Proxy (Proxy(..))

class HasGqlDescription :: Type -> Constraint
class HasGqlDescription ty where
  gqlDescription :: Proxy ty -> Maybe String

instance IsSymbol desc => HasGqlDescription (Described desc a) where
  gqlDescription _ = Just (reflectSymbol (Proxy :: _ desc))
else instance HasGqlDescription a => HasGqlDescription (Named gqlName a) where
  gqlDescription _ = gqlDescription (Proxy :: _ a)
else instance HasGqlDescription a => HasGqlDescription (Defaulted value a) where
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
else instance HasGqlDeprecated a => HasGqlDeprecated (Defaulted value a) where
  gqlDeprecationReason _ = gqlDeprecationReason (Proxy :: _ a)
else instance HasGqlDeprecated ty where
  gqlDeprecationReason _ = Nothing

class HasGqlDefaultValue :: Type -> Constraint
class HasGqlDefaultValue ty where
  gqlDefaultValue :: Proxy ty -> Maybe String

instance IsSymbol value => HasGqlDefaultValue (Defaulted value a) where
  gqlDefaultValue _ = Just (reflectSymbol (Proxy :: _ value))
else instance HasGqlDefaultValue a => HasGqlDefaultValue (Described desc a) where
  gqlDefaultValue _ = gqlDefaultValue (Proxy :: _ a)
else instance HasGqlDefaultValue a => HasGqlDefaultValue (Deprecated reason a) where
  gqlDefaultValue _ = gqlDefaultValue (Proxy :: _ a)
else instance HasGqlDefaultValue a => HasGqlDefaultValue (Named gqlName a) where
  gqlDefaultValue _ = gqlDefaultValue (Proxy :: _ a)
else instance HasGqlDefaultValue ty where
  gqlDefaultValue _ = Nothing

-- Kind tags for IsGql

foreign import data Object :: Type
foreign import data Enum :: Type
foreign import data Union :: Type
foreign import data Interface :: Type
foreign import data Scalar :: Type
foreign import data InputObject :: Type
-- | A newtype that GraphQL sees as the type it wraps: `instance IsGql Transparent "UserId" UserId`
-- | for `newtype UserId = UserId Int` makes a `UserId` field an `Int!` in the schema, and a
-- | `UserId` argument read from an `Int`.
foreign import data Transparent :: Type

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
else instance HasGqlCost a => HasGqlCost (Defaulted value a) where
  gqlCost _ = gqlCost (Proxy :: _ a)
else instance HasGqlCost ty where
  gqlCost _ = 1

-- Field-level metadata wrappers

newtype Described :: Symbol -> Type -> Type
newtype Described desc a = Described a

derive instance Newtype (Described desc a) _

described :: forall @desc a. a -> Described desc a
described = coerce

newtype Deprecated :: Symbol -> Type -> Type
newtype Deprecated reason a = Deprecated a

derive instance Newtype (Deprecated reason a) _

deprecated :: forall @reason a. a -> Deprecated reason a
deprecated = coerce

newtype Defaulted :: Symbol -> Type -> Type
newtype Defaulted value a = Defaulted a

derive instance Newtype (Defaulted value a) _

defaulted :: forall @value a. a -> Defaulted value a
defaulted = coerce

newtype Cost :: Int -> Type -> Type
newtype Cost cost a = Cost a

derive instance Newtype (Cost cost a) _

cost :: forall @cost a. a -> Cost cost a
cost = coerce

newtype MaxAge :: Int -> Type -> Type
newtype MaxAge seconds a = MaxAge a

derive instance Newtype (MaxAge seconds a) _

maxAge :: forall @seconds a. a -> MaxAge seconds a
maxAge = coerce

newtype Private :: Type -> Type
newtype Private a = Private a

derive instance Newtype (Private a) _

private :: forall a. a -> Private a
private = coerce

newtype Named :: Symbol -> Type -> Type
newtype Named gqlName a = Named a

derive instance Newtype (Named gqlName a) _

named :: forall @gqlName a. a -> Named gqlName a
named = coerce

newtype Name :: Symbol -> Type -> Type
newtype Name name a = Name a

derive instance Newtype (Name name a) _

nameType :: forall @name a. a -> Name name a
nameType = coerce

newtype Excluded :: Type -> Type
newtype Excluded a = Excluded a

derive instance Newtype (Excluded a) _

excluded :: forall a. a -> Excluded a
excluded = coerce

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
else instance HasGqlName a => HasGqlName (Defaulted value a) where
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
else instance HasGqlCacheControl a => HasGqlCacheControl (Defaulted value a) where
  gqlCacheControl _ = gqlCacheControl (Proxy :: _ a)
else instance HasGqlCacheControl ty where
  gqlCacheControl _ = { maxAge: Nothing, isPrivate: false }
