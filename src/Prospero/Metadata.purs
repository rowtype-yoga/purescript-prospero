module Prospero.Metadata where

import Data.Maybe (Maybe(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)

data GqlDescription :: Symbol -> Type -> Type
data GqlDescription desc a

data GqlDeprecated :: Symbol -> Type -> Type
data GqlDeprecated reason a

data GqlName :: Symbol -> Type -> Type
data GqlName name a

class HasGqlDescription :: Type -> Constraint
class HasGqlDescription ty where
  gqlDescription :: Proxy ty -> Maybe String

instance IsSymbol desc => HasGqlDescription (GqlDescription desc a) where
  gqlDescription _ = Just (reflectSymbol (Proxy :: _ desc))
else instance IsSymbol desc => HasGqlDescription (Described desc a) where
  gqlDescription _ = Just (reflectSymbol (Proxy :: _ desc))
else instance HasGqlDescription (GqlDeprecated reason a) where
  gqlDescription _ = Nothing
else instance HasGqlDescription (Deprecated reason a) where
  gqlDescription _ = Nothing
else instance HasGqlDescription (GqlName name a) where
  gqlDescription _ = Nothing
else instance HasGqlDescription ty where
  gqlDescription _ = Nothing

class HasGqlDeprecated :: Type -> Constraint
class HasGqlDeprecated ty where
  gqlDeprecationReason :: Proxy ty -> Maybe String

instance IsSymbol reason => HasGqlDeprecated (GqlDeprecated reason a) where
  gqlDeprecationReason _ = Just (reflectSymbol (Proxy :: _ reason))
else instance IsSymbol reason => HasGqlDeprecated (Deprecated reason a) where
  gqlDeprecationReason _ = Just (reflectSymbol (Proxy :: _ reason))
else instance HasGqlDeprecated (GqlDescription desc a) where
  gqlDeprecationReason _ = Nothing
else instance HasGqlDeprecated (Described desc a) where
  gqlDeprecationReason _ = Nothing
else instance HasGqlDeprecated (GqlName name a) where
  gqlDeprecationReason _ = Nothing
else instance HasGqlDeprecated ty where
  gqlDeprecationReason _ = Nothing

class HasGqlName :: Type -> Constraint
class HasGqlName ty where
  gqlName :: Proxy ty -> Maybe String

instance IsSymbol name => HasGqlName (GqlName name a) where
  gqlName _ = Just (reflectSymbol (Proxy :: _ name))
else instance HasGqlName (GqlDescription desc a) where
  gqlName _ = Nothing
else instance HasGqlName (GqlDeprecated reason a) where
  gqlName _ = Nothing
else instance HasGqlName ty where
  gqlName _ = Nothing

data GqlEnum :: Symbol -> Type -> Type
data GqlEnum name a

data GqlUnion :: Symbol -> Type -> Type
data GqlUnion name a

data GqlInterface :: Symbol -> Type -> Type
data GqlInterface name a

data GqlInputObject :: Symbol -> Type -> Type
data GqlInputObject name a

data GqlCustomScalar :: Symbol -> Type -> Type
data GqlCustomScalar name a

class ExtractGqlType :: Type -> Type -> Constraint
class ExtractGqlType wrapped unwrapped | wrapped -> unwrapped

instance ExtractGqlType (GqlDescription desc a) a
else instance ExtractGqlType (GqlDeprecated reason a) a
else instance ExtractGqlType (GqlName name a) a
else instance ExtractGqlType (GqlEnum name a) a
else instance ExtractGqlType (GqlUnion name a) a
else instance ExtractGqlType (GqlInterface name a) a
else instance ExtractGqlType (GqlInputObject name a) a
else instance ExtractGqlType (GqlCustomScalar name a) a
else instance ExtractGqlType a a

-- Newtype-based marker typeclasses (preferred over phantom wrappers)

foreign import data GqlObjectKind :: Type
foreign import data GqlEnumKind :: Type
foreign import data GqlUnionKind :: Type
foreign import data GqlInterfaceKind :: Type
foreign import data GqlScalarKind :: Type

class IsGql :: Type -> Symbol -> Type -> Constraint
class IsGql kind name a | a -> kind name

-- Field-level metadata wrappers

data Described :: Symbol -> Type -> Type
data Described desc a

described :: forall @desc a. a -> Described desc a
described = unsafeCoerce

data Deprecated :: Symbol -> Type -> Type
data Deprecated reason a

deprecated :: forall @reason a. a -> Deprecated reason a
deprecated = unsafeCoerce
