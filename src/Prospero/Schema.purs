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
  , class GqlVariantMembers
  , variantMemberTypes
  , resolveVariant
  , class GqlSchemaByKind
  , toGqlTypeByKind
  , resolveByKind
  , class GqlArgTypesByKind
  , class ScalarToResponseValue
  , scalarToResponseValue
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Tuple.Nested ((/\))
import Data.Either (Either(..), note)
import Data.Maybe (Maybe(..), isJust)
import Prospero.InputValue (InputError(..))
import Control.Monad.Error.Class (throwError)
import Data.Variant (Variant)
import Data.Variant as V
import Effect.Exception (Error)
import Yoga.Om (Om)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Data.Generic.Rep (class Generic, Constructor(..), NoArguments(..), Sum(..), from, to)
import Data.Newtype (class Newtype, unwrap)
import Prospero.GqlTypes (class StripNonNull, GqlBoolean, GqlFloat, GqlInt, GqlList, GqlNonNull, GqlNullable, GqlObject, GqlString)
import Prospero.GqlTypes as G
import Prospero.InputValue (class FromInputValue, InputValue(..), class FromInputRecord, fromInputRecord)
import Prospero.Metadata (class IsGql, Described, Deprecated, Defaulted, Cost, MaxAge, Private, Named, Name, Excluded, GqlObject_(..), GqlEnum_(..), GqlUnion_(..), GqlInputObject_(..), class HasGqlDescription, gqlDescription, class HasGqlDeprecated, gqlDeprecationReason, class HasGqlDefaultValue, gqlDefaultValue, class HasGqlCost, gqlCost, class HasGqlCacheControl, gqlCacheControl, class HasGqlName, gqlFieldName, class HasGqlExcluded, gqlExcluded)
import Prospero.Metadata as Gql
import Prospero.Scalars (ID(..))

import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Relay (Connection(..), Edge(..), PageInfo)
import Prospero.Subscription (EventSource)
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T
import Data.Newtype (unwrap)
import Record (get) as Record
import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)

-- | Maps a PureScript type to its GraphQL type-level representation and runtime behavior.
-- | The fundep `a -> gql` means the GraphQL schema shape is fully determined by the PureScript type.
class GqlSchema :: Type -> Row Type -> Type -> Type -> Constraint
class GqlSchema ctx errs a gql | a -> gql where
  toGqlType :: Proxy a -> GqlType
  resolve :: a -> Step ctx errs

-- Concrete scalar instances
instance GqlSchema ctx errs String (GqlNonNull GqlString) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve s = PureStep (StringValue s)

else instance GqlSchema ctx errs Int (GqlNonNull GqlInt) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Int", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve i = PureStep (IntValue i)

else instance GqlSchema ctx errs Number (GqlNonNull GqlFloat) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Float", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve n = PureStep (NumberValue n)

else instance GqlSchema ctx errs Boolean (GqlNonNull GqlBoolean) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve b = PureStep (BooleanValue b)

else instance GqlSchema ctx errs ID (GqlNonNull G.GqlID) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "ID", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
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

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (EventSource a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve _ = PureStep NullValue

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Edge a) (GqlNonNull (GqlObject "Edge" ())) where
  toGqlType _ = do
    let innerType = toGqlType @ctx @errs (Proxy :: _ a)
    let innerName = extractTypeName innerType
    NonNullType
      ( NamedType
          { kind: Object
          , name: innerName <> "Edge"
          , description: Nothing
          , fields:
              [ { name: "node", description: Nothing, "type": innerType, args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              , { name: "cursor", description: Nothing, "type": NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }), args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              ]
          , enumValues: []
          , possibleTypes: []
          , keys: []
          }
      )
  resolve (Edge e) = ObjectStep (extractTypeName (toGqlType @ctx @errs (Proxy :: _ a)) <> "Edge")
    ( Map.fromFoldable
        [ "node" /\ resolve @ctx @errs e.node
        , "cursor" /\ PureStep (StringValue e.cursor)
        ]
    )

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Connection a) (GqlNonNull (GqlObject "Connection" ())) where
  toGqlType _ = do
    let innerType = toGqlType @ctx @errs (Proxy :: _ a)
    let innerName = extractTypeName innerType
    let edgeType = toGqlType @ctx @errs (Proxy :: _ (Edge a))
    let pageInfoType = toGqlType @ctx @errs (Proxy :: _ PageInfo)
    NonNullType
      ( NamedType
          { kind: Object
          , name: innerName <> "Connection"
          , description: Nothing
          , fields:
              [ { name: "edges", description: Nothing, "type": NonNullType (ListType edgeType), args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              , { name: "pageInfo", description: Nothing, "type": pageInfoType, args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              , { name: "totalCount", description: Nothing, "type": NamedType { kind: Scalar, name: "Int", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }, args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              ]
          , enumValues: []
          , possibleTypes: []
          , keys: []
          }
      )
  resolve (Connection c) = do
    let innerName = extractTypeName (toGqlType @ctx @errs (Proxy :: _ a))
    ObjectStep (innerName <> "Connection")
      ( Map.fromFoldable
          [ "edges" /\ ListStep (map (resolve @ctx @errs) c.edges)
          , "pageInfo" /\ resolve @ctx @errs c.pageInfo
          , "totalCount" /\ resolve @ctx @errs c.totalCount
          ]
      )

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Described desc a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Deprecated reason a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Defaulted value a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Cost cost a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (MaxAge n unit a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Named gqlName a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance (IsSymbol name, GqlSchema ctx errs a gql) => GqlSchema ctx errs (Name name a) gql where
  toGqlType _ = renameType (reflectSymbol (Proxy :: _ name)) (toGqlType @ctx @errs (Proxy :: _ a))
  resolve n = renameObjectStep (reflectSymbol (Proxy :: _ name)) (resolve @ctx @errs (unwrap n))

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Excluded a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Private a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve = resolve @ctx @errs <<< unwrap

else instance
  ( RowToList args argsRL
  , FromInputRecord argsRL args
  , GqlSchemaArgs ctx errs argsRL
  , GqlSchema ctx errs a gql
  , ToGqlArgs argsRL argsGql
  , Row.Cons "wrongArgumentType" String errs_ errs
  ) =>
  GqlSchema ctx errs (Record args -> a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve f = FunctionStep \inputMap ->
    case fromInputRecord (Proxy :: _ argsRL) inputMap of
      Left err -> OmStep (throwError (throwVariant (show err)))
      Right args -> resolve @ctx @errs (f args)
    where
    throwVariant :: String -> Variant (exception :: Error | errs)
    throwVariant = unsafeCoerce <<< V.inj (Proxy :: _ "wrongArgumentType")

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
        , keys: []
        }
    )
  resolve rec = ObjectStep "Object" (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

-- Structural wrapper instances: GQL kind is encoded in the wrapper type.

-- GqlObject_ wrapping a bare Record
else instance
  ( IsSymbol name
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchema ctx errs (GqlObject_ name (Record r)) (GqlNonNull (GqlObject name fieldsGql)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Object
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolve (GqlObject_ rec) = do
    let n = reflectSymbol (Proxy :: _ name)
    ObjectStep n (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

-- GqlObject_ wrapping a Newtype over Record
else instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchema ctx errs (GqlObject_ name a) (GqlNonNull (GqlObject name fieldsGql)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Object
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolve (GqlObject_ a) = do
    let n = reflectSymbol (Proxy :: _ name)
    ObjectStep n (resolveFields @ctx @errs @rl @r (unwrap a) (Proxy :: _ rl))

-- GqlEnum_
else instance
  ( IsSymbol name
  , Generic a rep
  , GqlEnumValues rep
  , GqlEnumResolve rep
  ) =>
  GqlSchema ctx errs (GqlEnum_ name a) (GqlNonNull (G.GqlEnum name)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Enum
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: gqlEnumValues @rep
        , possibleTypes: []
        , keys: []
        }
    )
  resolve (GqlEnum_ a) = PureStep (EnumValue (enumToString (from a)))

-- GqlUnion_ wrapping a bare Variant
else instance
  ( IsSymbol name
  , RowToList row rl
  , GqlVariantMembers ctx errs rl row
  ) =>
  GqlSchema ctx errs (GqlUnion_ name (Variant row)) (GqlNonNull (G.GqlUnion name ())) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Union
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: memberTypeNames
        , keys: []
        }
    )
    where
    memberTypeNames = Array.mapMaybe extractMemberName (variantMemberTypes @ctx @errs @rl @row)
    extractMemberName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolve (GqlUnion_ v) = resolveVariant @ctx @errs @rl v

-- GqlUnion_ wrapping a Newtype over Variant
else instance
  ( IsSymbol name
  , Newtype a (Variant row)
  , RowToList row rl
  , GqlVariantMembers ctx errs rl row
  ) =>
  GqlSchema ctx errs (GqlUnion_ name a) (GqlNonNull (G.GqlUnion name ())) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Union
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: memberTypeNames
        , keys: []
        }
    )
    where
    memberTypeNames = Array.mapMaybe extractMemberName (variantMemberTypes @ctx @errs @rl @row)
    extractMemberName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolve (GqlUnion_ a) = resolveVariant @ctx @errs @rl (unwrap a)

-- GqlInputObject_ wrapping a bare Record
else instance
  ( IsSymbol name
  , RowToList r rl
  , GqlSchemaArgs ctx errs rl
  ) =>
  GqlSchema ctx errs (GqlInputObject_ name (Record r)) (GqlNonNull (G.GqlInputObject name ())) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: T.InputObject
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: map inputValueToField (toGqlInputValues @ctx @errs (Proxy :: _ rl))
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolve _ = PureStep NullValue

-- GqlInputObject_ wrapping a Newtype over Record
else instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaArgs ctx errs rl
  ) =>
  GqlSchema ctx errs (GqlInputObject_ name a) (GqlNonNull (G.GqlInputObject name ())) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: T.InputObject
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: map inputValueToField (toGqlInputValues @ctx @errs (Proxy :: _ rl))
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolve _ = PureStep NullValue

-- IsGql catch-all: for scalars, enums, interfaces, and backwards compat.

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
  GqlSchemaByKind ctx errs Gql.Object name a (GqlNonNull (GqlObject "Object" fieldsGql)) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Object
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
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
  GqlSchemaByKind ctx errs Gql.Enum name a (GqlNonNull (G.GqlEnum "Enum")) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Enum
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: gqlEnumValues @rep
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind a = PureStep (EnumValue (enumToString (from a)))

instance
  ( IsSymbol name
  , Newtype a (Variant row)
  , RowToList row rl
  , GqlVariantMembers ctx errs rl row
  ) =>
  GqlSchemaByKind ctx errs Gql.Union name a (GqlNonNull (G.GqlUnion "Union" ())) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Union
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: memberTypeNames
        , keys: []
        }
    )
    where
    memberTypeNames = Array.mapMaybe extractTypeName (variantMemberTypes @ctx @errs @rl @row)
    extractTypeName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolveByKind a = resolveVariant @ctx @errs @rl (unwrap a)

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields ctx errs rl r fieldsGql
  ) =>
  GqlSchemaByKind ctx errs Gql.Interface name a (GqlNonNull (G.GqlInterface "Interface" fieldsGql)) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Interface
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind a = do
    let name = reflectSymbol (Proxy :: _ name)
    ObjectStep name (resolveFields @ctx @errs @rl @r (unwrap a) (Proxy :: _ rl))

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaArgs ctx errs rl
  ) =>
  GqlSchemaByKind ctx errs Gql.InputObject name a (GqlNonNull (G.GqlInputObject name ())) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: T.InputObject
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: map inputValueToField (toGqlInputValues @ctx @errs (Proxy :: _ rl))
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind _ = PureStep NullValue

class ScalarToResponseValue a where
  scalarToResponseValue :: a -> ResponseValue

instance ScalarToResponseValue String where
  scalarToResponseValue = StringValue

instance ScalarToResponseValue Int where
  scalarToResponseValue = IntValue

instance ScalarToResponseValue Number where
  scalarToResponseValue = NumberValue

instance ScalarToResponseValue Boolean where
  scalarToResponseValue = BooleanValue

instance
  ( IsSymbol name
  , Newtype a inner
  , ScalarToResponseValue inner
  ) =>
  GqlSchemaByKind ctx errs Gql.Scalar name a (GqlNonNull (G.GqlCustomScalar "Scalar")) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Scalar
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: []
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind a = PureStep (scalarToResponseValue (unwrap a))

inputValueToField :: T.GqlInputValue -> T.GqlField
inputValueToField iv =
  { name: iv.name
  , description: iv.description
  , "type": iv."type"
  , args: []
  , isDeprecated: false
  , deprecationReason: Nothing
  , cost: 0
  , maxAge: Nothing
  , isPrivate: false
  }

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
  , HasGqlCost ty
  , HasGqlCacheControl ty
  , HasGqlName ty
  , HasGqlExcluded ty
  , GqlSchemaFields ctx errs tail r tailFieldsGql
  , Row.Cons name fieldGql tailFieldsGql fieldsGql
  , Row.Lacks name tailFieldsGql
  , Row.Cons name ty trash r
  ) =>
  GqlSchemaFields ctx errs (RL.Cons name ty tail) r fieldsGql where
  toGqlFields _ =
    if gqlExcluded (Proxy :: _ ty) then toGqlFields @ctx @errs @tail @r (Proxy :: _ tail)
    else do
      let recordLabel = reflectSymbol (Proxy :: _ name)
      let
        fieldName = case gqlFieldName (Proxy :: _ ty) of
          Just override -> override
          Nothing -> recordLabel
      let deprecation = gqlDeprecationReason (Proxy :: _ ty)
      let
        field =
          { name: fieldName
          , description: gqlDescription (Proxy :: _ ty)
          , "type": toGqlType @ctx @errs (Proxy :: _ ty)
          , args: toFieldArgs @ctx @errs (Proxy :: _ ty)
          , isDeprecated: isJust deprecation
          , deprecationReason: deprecation
          , cost: gqlCost (Proxy :: _ ty)
          , maxAge: (gqlCacheControl (Proxy :: _ ty)).maxAge
          , isPrivate: (gqlCacheControl (Proxy :: _ ty)).isPrivate
          }
      Array.cons field (toGqlFields @ctx @errs @tail @r (Proxy :: _ tail))
  resolveFields rec _ = do
    let rest = resolveFields @ctx @errs @tail @r rec (Proxy :: _ tail)
    if gqlExcluded (Proxy :: _ ty) then rest
    else do
      let recordLabel = reflectSymbol (Proxy :: _ name)
      let
        fieldName = case gqlFieldName (Proxy :: _ ty) of
          Just override -> override
          Nothing -> recordLabel
      let value = Record.get (Proxy :: _ name) rec
      let step = resolve @ctx @errs value
      Map.insert fieldName step rest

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
else instance GqlArgTypes Int (GqlNonNull GqlInt)
else instance GqlArgTypes Number (GqlNonNull GqlFloat)
else instance GqlArgTypes Boolean (GqlNonNull GqlBoolean)
else instance GqlArgTypes a gql => GqlArgTypes (Defaulted value a) gql
else instance GqlArgTypes a gql => GqlArgTypes (Maybe a) (GqlNullable gql)
else instance GqlArgTypes ID (GqlNonNull G.GqlID)
else instance GqlArgTypes a gql => GqlArgTypes (Array a) (GqlNonNull (GqlList gql))
-- Structural wrapper instances for arg types
else instance IsSymbol name => GqlArgTypes (GqlInputObject_ name a) (GqlNonNull (G.GqlInputObject name ()))
else instance IsSymbol name => GqlArgTypes (GqlEnum_ name a) (GqlNonNull (G.GqlEnum name))
-- IsGql catch-all for backwards compatibility
else instance (IsGql kind name a, IsSymbol name, GqlArgTypesByKind kind name a gql) => GqlArgTypes a gql

class GqlArgTypesByKind :: Type -> Symbol -> Type -> Type -> Constraint
class GqlArgTypesByKind kind name a gql | kind a -> gql

instance IsSymbol name => GqlArgTypesByKind Gql.InputObject name a (GqlNonNull (G.GqlInputObject name ()))
instance IsSymbol name => GqlArgTypesByKind Gql.Enum name a (GqlNonNull (G.GqlEnum name))
instance IsSymbol name => GqlArgTypesByKind Gql.Scalar name a (GqlNonNull (G.GqlCustomScalar name))

class GqlSchemaArgs :: Type -> Row Type -> RL.RowList Type -> Constraint
class GqlSchemaArgs ctx errs rl where
  toGqlInputValues :: Proxy rl -> Array T.GqlInputValue

instance GqlSchemaArgs ctx errs RL.Nil where
  toGqlInputValues _ = []

instance
  ( IsSymbol name
  , FromInputValue ty
  , GqlSchema ctx errs ty gql
  , HasGqlDefaultValue ty
  , GqlSchemaArgs ctx errs tail
  ) =>
  GqlSchemaArgs ctx errs (RL.Cons name ty tail) where
  toGqlInputValues _ = do
    let
      iv =
        { name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , "type": toGqlType @ctx @errs (Proxy :: _ ty)
        , defaultValue: gqlDefaultValue (Proxy :: _ ty)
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

genericFromInputValue :: forall a rep. Generic a rep => GqlEnumResolve rep => InputValue -> Either InputError a
genericFromInputValue = case _ of
  InputEnum s -> note (UnknownEnumValue s) (to <$> enumFromString @rep s)
  InputString s -> note (UnknownEnumValue s) (to <$> enumFromString @rep s)
  v -> Left (TypeMismatch { expected: "Enum", got: v })

-- Union support via Variant

class GqlVariantMembers :: Type -> Row Type -> RL.RowList Type -> Row Type -> Constraint
class GqlVariantMembers ctx errs rl row | rl -> row where
  variantMemberTypes :: Array GqlType
  resolveVariant :: Variant row -> Step ctx errs

instance GqlVariantMembers ctx errs RL.Nil () where
  variantMemberTypes = []
  resolveVariant = V.case_

instance
  ( IsSymbol label
  , GqlSchema ctx errs ty gql
  , Row.Cons label ty r1 row
  , GqlVariantMembers ctx errs tail r1
  ) =>
  GqlVariantMembers ctx errs (RL.Cons label ty tail) row where
  variantMemberTypes = Array.cons (toGqlType @ctx @errs (Proxy :: _ ty)) (variantMemberTypes @ctx @errs @tail @r1)
  resolveVariant = V.on (Proxy :: _ label) (resolve @ctx @errs) (resolveVariant @ctx @errs @tail)

-- Helpers for Name type renaming

renameType :: String -> GqlType -> GqlType
renameType n = case _ of
  NonNullType (NamedType r) -> NonNullType (NamedType (r { name = n }))
  NamedType r -> NamedType (r { name = n })
  t -> t

renameObjectStep :: forall ctx errs. String -> Step ctx errs -> Step ctx errs
renameObjectStep n = case _ of
  ObjectStep _ fields -> ObjectStep n fields
  s -> s

extractTypeName :: GqlType -> String
extractTypeName = case _ of
  NonNullType (NamedType { name }) -> name
  NamedType { name } -> name
  NonNullType (ListType inner) -> extractTypeName inner
  ListType inner -> extractTypeName inner
  _ -> "Unknown"
