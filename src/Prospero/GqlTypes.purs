module Prospero.GqlTypes where

-- Type-level GraphQL scalars
data GqlString
data GqlInt
data GqlFloat
data GqlBoolean
data GqlID

-- Nullability
data GqlNonNull :: Type -> Type
data GqlNonNull a

data GqlNullable :: Type -> Type
data GqlNullable a

-- List
data GqlList :: Type -> Type
data GqlList a

-- Object with named fields
data GqlObject :: Symbol -> Row Type -> Type
data GqlObject name fields

-- A plain field (no arguments)
data GqlField :: Type -> Type
data GqlField gqlType

-- A field with arguments
data GqlFieldWithArgs :: Row Type -> Type -> Type
data GqlFieldWithArgs args gqlType

-- Enum
data GqlEnum :: Symbol -> Type
data GqlEnum name

-- Union
data GqlUnion :: Symbol -> Row Type -> Type
data GqlUnion name members

-- Interface
data GqlInterface :: Symbol -> Row Type -> Type
data GqlInterface name fields

-- Input Object
data GqlInputObject :: Symbol -> Row Type -> Type
data GqlInputObject name fields

-- Custom Scalar
data GqlCustomScalar :: Symbol -> Type
data GqlCustomScalar name

-- Strips NonNull from a type-level GQL type (used by Maybe instance)
class StripNonNull :: Type -> Type -> Constraint
class StripNonNull gql inner | gql -> inner

instance StripNonNull (GqlNonNull a) a
else instance StripNonNull a a
