module Prospero.Metadata where

import Data.Maybe (Maybe(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Type.Proxy (Proxy(..))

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
else instance HasGqlDescription (GqlDeprecated reason a) where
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
else instance HasGqlDeprecated (GqlDescription desc a) where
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

class IsGqlObject :: Type -> Constraint
class IsGqlObject a where
  gqlObjectName :: Proxy a -> String

class IsGqlEnum :: Type -> Constraint
class IsGqlEnum a where
  gqlEnumName :: Proxy a -> String

class IsGqlUnion :: Type -> Constraint
class IsGqlUnion a where
  gqlUnionName :: Proxy a -> String

class IsGqlInterface :: Type -> Constraint
class IsGqlInterface a where
  gqlInterfaceName :: Proxy a -> String

class IsGqlScalar :: Type -> Constraint
class IsGqlScalar a where
  gqlScalarName :: Proxy a -> String
