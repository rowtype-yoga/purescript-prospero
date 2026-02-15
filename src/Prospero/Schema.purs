module Prospero.Schema
  ( class GqlSchema
  , toGqlType
  , resolve
  , class GqlSchemaFields
  , toGqlFields
  , resolveFields
  , class GqlSchemaArgs
  , toGqlInputValues
  , class GqlFieldArgs
  , toFieldArgs
  , class GqlArgTypes
  , class ToGqlArgs
  , class GqlFieldType
  , class GqlEnumValues
  , gqlEnumValues
  , class GqlEnumResolve
  , enumToString
  , enumFromString
  , genericFromInputValue
  , class GqlUnionMembers
  , unionMemberTypes
  , resolveUnion
  , class GqlSchemaByKind
  , toGqlTypeByKind
  , resolveByKind
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..), isJust)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Data.Generic.Rep (class Generic, Constructor(..), NoArguments(..), Sum(..), Argument(..), from, to)
import Data.Newtype (class Newtype, unwrap)
import Prospero.GqlTypes (class StripNonNull, GqlBoolean, GqlFloat, GqlInt, GqlList, GqlNonNull, GqlNullable, GqlObject, GqlString)
import Prospero.GqlTypes as G
import Prospero.InputValue (class FromInputValue, InputValue(..), class FromInputRecord, fromInputRecord)
import Prospero.Metadata (GqlEnum, GqlName, GqlUnion, GqlInterface, GqlCustomScalar, class IsGql, GqlObjectKind, GqlEnumKind, GqlUnionKind, GqlInterfaceKind, GqlScalarKind, Described, Deprecated, class HasGqlDescription, gqlDescription, class HasGqlDeprecated, gqlDeprecationReason)
import Prospero.Scalars (ID(..))

import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T
import Record (get) as Record
import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)

import Yoga.Om (Om)

-- | Maps a PureScript type to its GraphQL type-level representation and runtime behavior.
-- | The fundep `a -> gql` means the GraphQL schema shape is fully determined by the PureScript type.
class GqlSchema :: Type -> Row Type -> Type -> Type -> Constraint
class GqlSchema ctx errs a gql | a -> gql where
  toGqlType :: Proxy a -> GqlType
  resolve :: a -> Step ctx errs

-- Concrete scalar instances
instance GqlSchema ctx errs String (GqlNonNull GqlString) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [], enumValues: [], possibleTypes: [] })
  resolve s = PureStep (StringValue s)

else instance GqlSchema ctx errs Int (GqlNonNull GqlInt) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Int", description: Nothing, fields: [], enumValues: [], possibleTypes: [] })
  resolve i = PureStep (IntValue i)

else instance GqlSchema ctx errs Number (GqlNonNull GqlFloat) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Float", description: Nothing, fields: [], enumValues: [], possibleTypes: [] })
  resolve n = PureStep (NumberValue n)

else instance GqlSchema ctx errs Boolean (GqlNonNull GqlBoolean) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [], enumValues: [], possibleTypes: [] })
  resolve b = PureStep (BooleanValue b)

else instance GqlSchema ctx errs ID (GqlNonNull G.GqlID) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "ID", description: Nothing, fields: [], enumValues: [], possibleTypes: [] })
  resolve (ID s) = PureStep (StringValue s)

-- Structural type instances
else instance
  ( GqlSchema ctx errs a gql
  , StripNonNull gql inner
  ) =>
  GqlSchema ctx errs (Maybe a) (GqlNullable inner) where
  toGqlType _ = case toGqlType @ctx @errs (Proxy :: _ a) of
    NonNullType t -> t
    t -> t
  resolve = case _ of
    Nothing -> PureStep NullValue
    Just a -> resolve a

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Array a) (GqlNonNull (GqlList gql)) where
  toGqlType _ = NonNullType (ListType (toGqlType @ctx @errs (Proxy :: _ a)))
  resolve xs = ListStep (map (resolve @ctx @errs) xs)

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Om ctx errs a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve om = OmStep (map (resolve @ctx @errs) om)

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Described desc a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve described = resolve @ctx @errs (unsafeCoerce described :: a)

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Deprecated reason a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve deprecated = resolve @ctx @errs (unsafeCoerce deprecated :: a)

else instance
  ( RowToList args argsRL
  , FromInputRecord argsRL args
  , GqlSchemaArgs ctx errs argsRL
  , GqlSchema ctx errs a gql
  , ToGqlArgs argsRL argsGql
  ) =>
  GqlSchema ctx errs (Record args -> a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve f = FunctionStep \inputMap ->
    case fromInputRecord (Proxy :: _ argsRL) inputMap of
      Nothing -> PureStep NullValue
      Just args -> resolve @ctx @errs (f args)

-- Record instance (anonymous objects)
else instance
  ( RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchema ctx errs (Record r) (GqlNonNull (GqlObject "Object" fieldsGql)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Object
        , name: "Object"
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolve rec = ObjectStep "Object" (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

-- Phantom wrapper instances (legacy)
else instance
  ( IsSymbol name
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchema ctx errs (GqlName name (Record r)) (GqlNonNull (GqlObject name fieldsGql)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Object
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolve named = do
    let rec = unsafeCoerce named :: Record r
    ObjectStep (reflectSymbol (Proxy :: _ name)) (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

else instance
  ( IsSymbol name
  , Generic a rep
  , GqlEnumValues rep
  , GqlEnumResolve rep
  ) =>
  GqlSchema ctx errs (GqlEnum name a) (GqlNonNull (G.GqlEnum name)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Enum
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: gqlEnumValues @rep
        , possibleTypes: []
        }
    )
  resolve named = do
    let a = unsafeCoerce named :: a
    PureStep (EnumValue (enumToString (from a)))

else instance
  ( IsSymbol name
  , Generic a rep
  , GqlUnionMembers ctx errs rep
  ) =>
  GqlSchema ctx errs (GqlUnion name a) (GqlNonNull (G.GqlUnion name ())) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Union
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: memberTypeNames
        }
    )
    where
    memberTypeNames = Array.mapMaybe extractTypeName (unionMemberTypes @ctx @errs @rep)
    extractTypeName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolve named = do
    let a = unsafeCoerce named :: a
    resolveUnion @ctx @errs (from a)

else instance
  ( IsSymbol name
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchema ctx errs (GqlInterface name (Record r)) (GqlNonNull (G.GqlInterface name fieldsGql)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Interface
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolve named = do
    let rec = unsafeCoerce named :: Record r
    ObjectStep (reflectSymbol (Proxy :: _ name)) (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

else instance
  ( IsSymbol name
  ) =>
  GqlSchema ctx errs (GqlCustomScalar name String) (GqlNonNull (G.GqlCustomScalar name)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Scalar
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolve named = do
    let s = unsafeCoerce named :: String
    PureStep (StringValue s)

-- Newtype-based instance: single catch-all that dispatches via IsGql fundep

else instance
  ( IsGql kind name a
  , IsSymbol name
  , GqlSchemaByKind ctx errs kind name a gql
  ) =>
  GqlSchema ctx errs a gql where
  toGqlType _ = toGqlTypeByKind @ctx @errs @kind @name (Proxy :: _ a)
  resolve = resolveByKind @ctx @errs @kind @name

-- | Dispatch GqlSchema behavior based on the GqlKind tag
class GqlSchemaByKind :: Type -> Row Type -> Type -> Symbol -> Type -> Type -> Constraint
class GqlSchemaByKind ctx errs kind name a gql | kind a -> gql where
  toGqlTypeByKind :: Proxy a -> GqlType
  resolveByKind :: a -> Step ctx errs

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchemaByKind ctx errs GqlObjectKind name a (GqlNonNull (GqlObject "Object" fieldsGql)) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Object
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolveByKind a = do
    let name = reflectSymbol (Proxy :: _ name)
    ObjectStep name (resolveFields @ctx @errs @rl @r (unwrap a) (Proxy :: _ rl))

instance
  ( IsSymbol name
  , Generic a rep
  , GqlEnumValues rep
  , GqlEnumResolve rep
  ) =>
  GqlSchemaByKind ctx errs GqlEnumKind name a (GqlNonNull (G.GqlEnum "Enum")) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Enum
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: gqlEnumValues @rep
        , possibleTypes: []
        }
    )
  resolveByKind a = PureStep (EnumValue (enumToString (from a)))

instance
  ( IsSymbol name
  , Generic a rep
  , GqlUnionMembers ctx errs rep
  ) =>
  GqlSchemaByKind ctx errs GqlUnionKind name a (GqlNonNull (G.GqlUnion "Union" ())) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Union
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: memberTypeNames
        }
    )
    where
    memberTypeNames = Array.mapMaybe extractTypeName (unionMemberTypes @ctx @errs @rep)
    extractTypeName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolveByKind a = resolveUnion @ctx @errs (from a)

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchemaByKind ctx errs GqlInterfaceKind name a (GqlNonNull (G.GqlInterface "Interface" fieldsGql)) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Interface
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolveByKind a = do
    let name = reflectSymbol (Proxy :: _ name)
    ObjectStep name (resolveFields @ctx @errs @rl @r (unwrap a) (Proxy :: _ rl))

instance
  ( IsSymbol name
  , Newtype a String
  ) =>
  GqlSchemaByKind ctx errs GqlScalarKind name a (GqlNonNull (G.GqlCustomScalar "Scalar")) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Scalar
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: []
        }
    )
  resolveByKind a = PureStep (StringValue (unwrap a))

-- | Walks a record's RowList and produces both runtime GqlFields and a type-level row of field types.
class GqlSchemaFields :: Type -> Row Type -> RL.RowList Type -> Row Type -> Row Type -> Constraint
class GqlSchemaFields ctx errs rl r fieldsGql | rl -> fieldsGql where
  toGqlFields :: Proxy rl -> Array T.GqlField
  resolveFields :: Record r -> Proxy rl -> Map.Map String (Step ctx errs)

instance GqlSchemaFields ctx errs RL.Nil r () where
  toGqlFields _ = []
  resolveFields _ _ = Map.empty

instance
  ( IsSymbol name
  , GqlSchema ctx errs ty gql
  , GqlFieldType ty gql fieldGql
  , GqlFieldArgs ctx errs ty
  , HasGqlDescription ty
  , HasGqlDeprecated ty
  , GqlSchemaFields ctx errs tail r tailFieldsGql
  , Row.Cons name fieldGql tailFieldsGql fieldsGql
  , Row.Lacks name tailFieldsGql
  , Row.Cons name ty trash r
  ) =>
  GqlSchemaFields ctx errs (RL.Cons name ty tail) r fieldsGql where
  toGqlFields _ = do
    let fieldName = reflectSymbol (Proxy :: _ name)
    let deprecation = gqlDeprecationReason (Proxy :: _ ty)
    let
      field =
        { name: fieldName
        , description: gqlDescription (Proxy :: _ ty)
        , "type": toGqlType @ctx @errs (Proxy :: _ ty)
        , args: toFieldArgs @ctx @errs (Proxy :: _ ty)
        , isDeprecated: isJust deprecation
        , deprecationReason: deprecation
        }
    Array.cons field (toGqlFields @ctx @errs @tail @r (Proxy :: _ tail))
  resolveFields rec _ = do
    let fieldName = reflectSymbol (Proxy :: _ name)
    let value = Record.get (Proxy :: _ name) rec
    let step = resolve @ctx @errs value
    Map.insert fieldName step (resolveFields @ctx @errs @tail @r rec (Proxy :: _ tail))

-- | Determines whether a field is plain or has arguments, producing the appropriate GqlField/GqlFieldWithArgs.
class GqlFieldType :: Type -> Type -> Type -> Constraint
class GqlFieldType a gql fieldGql | a -> fieldGql

instance
  ( RowToList args argsRL
  , ToGqlArgs argsRL argsGql
  ) =>
  GqlFieldType (Record args -> Om ctx errs result) gql (G.GqlFieldWithArgs argsGql gql)
else instance
  ( RowToList args argsRL
  , ToGqlArgs argsRL argsGql
  ) =>
  GqlFieldType (Record args -> result) gql (G.GqlFieldWithArgs argsGql gql)
else instance GqlFieldType (Om ctx errs a) gql (G.GqlField gql)
else instance GqlFieldType a gql (G.GqlField gql)

-- | Produces the runtime argument list for a field type.
class GqlFieldArgs :: Type -> Row Type -> Type -> Constraint
class GqlFieldArgs ctx errs a where
  toFieldArgs :: Proxy a -> Array T.GqlInputValue

instance
  ( RowToList args argsRL
  , GqlSchemaArgs ctx errs argsRL
  ) =>
  GqlFieldArgs ctx errs (Record args -> Om ctx errs result)
  where
  toFieldArgs _ = toGqlInputValues @ctx @errs (Proxy :: _ argsRL)
else instance
  ( RowToList args argsRL
  , GqlSchemaArgs ctx errs argsRL
  ) =>
  GqlFieldArgs ctx errs (Record args -> result)
  where
  toFieldArgs _ = toGqlInputValues @ctx @errs (Proxy :: _ argsRL)
else instance GqlFieldArgs ctx errs (Om ctx errs a) where
  toFieldArgs _ = []
else instance GqlFieldArgs ctx errs a where
  toFieldArgs _ = []

-- | Maps argument record RowList to type-level argument row.
class ToGqlArgs :: RL.RowList Type -> Row Type -> Constraint
class ToGqlArgs rl argsGql | rl -> argsGql

instance ToGqlArgs RL.Nil ()

instance
  ( GqlArgTypes ty gqlTy
  , ToGqlArgs tail tailGql
  , Row.Cons name gqlTy tailGql argsGql
  , Row.Lacks name tailGql
  ) =>
  ToGqlArgs (RL.Cons name ty tail) argsGql

-- | Maps a PureScript argument type to its GraphQL input type.
class GqlArgTypes :: Type -> Type -> Constraint
class GqlArgTypes a gql | a -> gql

instance GqlArgTypes String (GqlNonNull GqlString)
instance GqlArgTypes Int (GqlNonNull GqlInt)
instance GqlArgTypes Number (GqlNonNull GqlFloat)
instance GqlArgTypes Boolean (GqlNonNull GqlBoolean)
instance GqlArgTypes a gql => GqlArgTypes (Maybe a) (GqlNullable gql)
instance GqlArgTypes ID (GqlNonNull G.GqlID)
instance GqlArgTypes a gql => GqlArgTypes (Array a) (GqlNonNull (GqlList gql))

class GqlSchemaArgs :: Type -> Row Type -> RL.RowList Type -> Constraint
class GqlSchemaArgs ctx errs rl where
  toGqlInputValues :: Proxy rl -> Array T.GqlInputValue

instance GqlSchemaArgs ctx errs RL.Nil where
  toGqlInputValues _ = []

instance
  ( IsSymbol name
  , FromInputValue ty
  , GqlSchema ctx errs ty gql
  , GqlSchemaArgs ctx errs tail
  ) =>
  GqlSchemaArgs ctx errs (RL.Cons name ty tail) where
  toGqlInputValues _ = do
    let
      iv =
        { name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , "type": toGqlType @ctx @errs (Proxy :: _ ty)
        , defaultValue: Nothing
        }
    Array.cons iv (toGqlInputValues @ctx @errs (Proxy :: _ tail))

-- Enum support via Generic

class GqlEnumValues :: Type -> Constraint
class GqlEnumValues rep where
  gqlEnumValues :: Array String

instance IsSymbol name => GqlEnumValues (Constructor name NoArguments) where
  gqlEnumValues = [ reflectSymbol (Proxy :: _ name) ]

instance (GqlEnumValues a, GqlEnumValues b) => GqlEnumValues (Sum a b) where
  gqlEnumValues = gqlEnumValues @a <> gqlEnumValues @b

class GqlEnumResolve :: Type -> Constraint
class GqlEnumResolve rep where
  enumToString :: rep -> String
  enumFromString :: String -> Maybe rep

instance IsSymbol name => GqlEnumResolve (Constructor name NoArguments) where
  enumToString _ = reflectSymbol (Proxy :: _ name)
  enumFromString s
    | s == reflectSymbol (Proxy :: _ name) = Just (Constructor NoArguments)
    | otherwise = Nothing

instance (GqlEnumResolve a, GqlEnumResolve b) => GqlEnumResolve (Sum a b) where
  enumToString = case _ of
    Inl a -> enumToString a
    Inr b -> enumToString b
  enumFromString s = case enumFromString @a s of
    Just a -> Just (Inl a)
    Nothing -> Inr <$> enumFromString @b s

genericFromInputValue :: forall a rep. Generic a rep => GqlEnumResolve rep => InputValue -> Maybe a
genericFromInputValue = case _ of
  InputEnum s -> to <$> enumFromString @rep s
  InputString s -> to <$> enumFromString @rep s
  _ -> Nothing

-- Union support via Generic

class GqlUnionMembers :: Type -> Row Type -> Type -> Constraint
class GqlUnionMembers ctx errs rep where
  unionMemberTypes :: Array GqlType
  resolveUnion :: rep -> Step ctx errs

instance
  ( IsSymbol name
  , GqlSchema ctx errs a gql
  ) =>
  GqlUnionMembers ctx errs (Constructor name (Argument a)) where
  unionMemberTypes = [ toGqlType @ctx @errs (Proxy :: _ a) ]
  resolveUnion (Constructor (Argument a)) = resolve @ctx @errs a

instance
  ( GqlUnionMembers ctx errs a
  , GqlUnionMembers ctx errs b
  ) =>
  GqlUnionMembers ctx errs (Sum a b) where
  unionMemberTypes = unionMemberTypes @ctx @errs @a <> unionMemberTypes @ctx @errs @b
  resolveUnion = case _ of
    Inl a -> resolveUnion @ctx @errs a
    Inr b -> resolveUnion @ctx @errs b
