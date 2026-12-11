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
import Control.Monad.Error.Class (class MonadThrow, throwError)
import Data.Variant (Variant)
import Data.Variant as V
import Effect.Exception (Error)
import Prospero.Failure (class ArgumentFailure, argumentFailure)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Data.Generic.Rep (class Generic, Constructor(..), NoArguments(..), Sum(..), from, to)
import Data.Newtype (class Newtype, unwrap)
import Prospero.GqlTypes (class StripNonNull, GqlBoolean, GqlFloat, GqlInt, GqlList, GqlNonNull, GqlNullable, GqlObject, GqlString)
import Prospero.GqlTypes as G
import Prospero.InputValue (class FromInputValue, InputValue(..), class FromInputRecord, fromInputRecord)
import Prospero.Metadata (class IsGql, Described, Deprecated, Defaulted, Cost, MaxAge, Private, Named, Name, Excluded, class HasGqlDescription, gqlDescription, class HasGqlDeprecated, gqlDeprecationReason, class HasGqlDefaultValue, gqlDefaultValue, class HasGqlCost, gqlCost, class HasGqlCacheControl, gqlCacheControl, class HasGqlName, gqlFieldName, class HasGqlExcluded, gqlExcluded)
import Prospero.Metadata as Gql
import Prospero.Scalars (ID(..))

import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Relay (Connection(..), Edge(..), PageInfo(..))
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
class GqlSchema :: (Type -> Type) -> Type -> Type -> Constraint
class GqlSchema m a gql | a -> gql where
  toGqlType :: Proxy a -> GqlType
  resolve :: a -> Step m

-- Concrete scalar instances
instance GqlSchema m String (GqlNonNull GqlString) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve s = PureStep (StringValue s)

else instance GqlSchema m Int (GqlNonNull GqlInt) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Int", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve i = PureStep (IntValue i)

else instance GqlSchema m Number (GqlNonNull GqlFloat) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Float", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve n = PureStep (NumberValue n)

else instance GqlSchema m Boolean (GqlNonNull GqlBoolean) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve b = PureStep (BooleanValue b)

else instance GqlSchema m ID (GqlNonNull G.GqlID) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "ID", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
  resolve (ID s) = PureStep (StringValue s)

-- Structural type instances
else instance
  ( GqlSchema m a gql
  , StripNonNull gql inner
  ) =>
  GqlSchema m (Maybe a) (GqlNullable inner) where
  toGqlType _ = case toGqlType @m (Proxy :: _ a) of
    NonNullType t -> t
    t -> t
  resolve = case _ of
    Nothing -> PureStep NullValue
    Just a -> resolve a

else instance GqlSchema m a gql => GqlSchema m (Array a) (GqlNonNull (GqlList gql)) where
  toGqlType _ = NonNullType (ListType (toGqlType @m (Proxy :: _ a)))
  resolve xs = ListStep (map (resolve @m) xs)

else instance GqlSchema m a gql => GqlSchema m (EventSource a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve _ = PureStep NullValue

else instance GqlSchema m a gql => GqlSchema m (Edge a) (GqlNonNull (GqlObject "Edge" ())) where
  toGqlType _ = do
    let innerType = toGqlType @m (Proxy :: _ a)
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
  resolve (Edge e) = ObjectStep (extractTypeName (toGqlType @m (Proxy :: _ a)) <> "Edge")
    ( Map.fromFoldable
        [ "node" /\ resolve @m e.node
        , "cursor" /\ PureStep (StringValue e.cursor)
        ]
    )

else instance GqlSchema m a gql => GqlSchema m (Connection a) (GqlNonNull (GqlObject "Connection" ())) where
  toGqlType _ = do
    let innerType = toGqlType @m (Proxy :: _ a)
    let innerName = extractTypeName innerType
    let edgeType = toGqlType @m (Proxy :: _ (Edge a))
    let pageInfoType = toGqlType @m (Proxy :: _ PageInfo)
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
    let innerName = extractTypeName (toGqlType @m (Proxy :: _ a))
    ObjectStep (innerName <> "Connection")
      ( Map.fromFoldable
          [ "edges" /\ ListStep (map (resolve @m) c.edges)
          , "pageInfo" /\ resolve @m c.pageInfo
          , "totalCount" /\ resolve @m c.totalCount
          ]
      )

else instance GqlSchema m a gql => GqlSchema m (Described desc a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance GqlSchema m a gql => GqlSchema m (Deprecated reason a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance GqlSchema m a gql => GqlSchema m (Defaulted value a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance GqlSchema m a gql => GqlSchema m (Cost cost a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance GqlSchema m a gql => GqlSchema m (MaxAge seconds a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance GqlSchema m a gql => GqlSchema m (Named gqlName a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance (IsSymbol name, GqlSchema m a gql) => GqlSchema m (Name name a) gql where
  toGqlType _ = renameType (reflectSymbol (Proxy :: _ name)) (toGqlType @m (Proxy :: _ a))
  resolve n = renameObjectStep (reflectSymbol (Proxy :: _ name)) (resolve @m (unwrap n))

else instance GqlSchema m a gql => GqlSchema m (Excluded a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance GqlSchema m a gql => GqlSchema m (Private a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve = resolve @m <<< unwrap

else instance
  ( RowToList args argsRL
  , FromInputRecord argsRL args
  , GqlSchemaArgs m argsRL
  , GqlSchema m a gql
  , ToGqlArgs argsRL argsGql
  , MonadThrow failure m
  , ArgumentFailure failure
  ) =>
  GqlSchema m (Record args -> a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve f = FunctionStep \inputMap ->
    case fromInputRecord (Proxy :: _ argsRL) inputMap of
      Left err -> EffectStep (throwError (argumentFailure (show err)))
      Right args -> resolve @m (f args)

-- Record instance (anonymous objects)
else instance
  ( RowToList r rl
  , GqlSchemaFields m rl r fieldsGql
  ) =>
  GqlSchema m (Record r) (GqlNonNull (GqlObject "Object" fieldsGql)) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Object
        , name: "Object"
        , description: Nothing
        , fields: toGqlFields @m @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolve rec = ObjectStep "Object" (resolveFields @m @rl @r rec (Proxy :: _ rl))

-- A resolver in the resolver monad itself, `m a`: after every instance whose head is an
-- application of a type constructor of its own, so that with `m` not yet known none of them
-- partially overlaps it.
else instance (Functor m, GqlSchema m a gql) => GqlSchema m (m a) gql where
  toGqlType _ = toGqlType @m (Proxy :: _ a)
  resolve effect = EffectStep (map (resolve @m) effect)

-- Newtype-based instance: single catch-all that dispatches via IsGql fundep

else instance
  ( IsGql kind name a
  , IsSymbol name
  , GqlSchemaByKind m kind name a gql
  ) =>
  GqlSchema m a gql where
  toGqlType _ = toGqlTypeByKind @m @kind @name (Proxy :: _ a)
  resolve = resolveByKind @m @kind @name

-- | Dispatch GqlSchema behavior based on the GqlKind tag
class GqlSchemaByKind :: (Type -> Type) -> Type -> Symbol -> Type -> Type -> Constraint
class GqlSchemaByKind m kind name a gql | kind a -> gql where
  toGqlTypeByKind :: Proxy a -> GqlType
  resolveByKind :: a -> Step m

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields m rl r fieldsGql
  ) =>
  GqlSchemaByKind m Gql.Object name a (GqlNonNull (GqlObject "Object" fieldsGql)) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Object
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @m @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind a = do
    let name = reflectSymbol (Proxy :: _ name)
    ObjectStep name (resolveFields @m @rl @r (unwrap a) (Proxy :: _ rl))

instance
  ( IsSymbol name
  , Generic a rep
  , GqlEnumValues rep
  , GqlEnumResolve rep
  ) =>
  GqlSchemaByKind m Gql.Enum name a (GqlNonNull (G.GqlEnum "Enum")) where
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
  , GqlVariantMembers m rl row
  ) =>
  GqlSchemaByKind m Gql.Union name a (GqlNonNull (G.GqlUnion "Union" ())) where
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
    memberTypeNames = Array.mapMaybe extractTypeName (variantMemberTypes @m @rl @row)
    extractTypeName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolveByKind a = resolveVariant @m @rl (unwrap a)

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields m rl r fieldsGql
  ) =>
  GqlSchemaByKind m Gql.Interface name a (GqlNonNull (G.GqlInterface "Interface" fieldsGql)) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: Interface
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @m @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind a = do
    let name = reflectSymbol (Proxy :: _ name)
    ObjectStep name (resolveFields @m @rl @r (unwrap a) (Proxy :: _ rl))

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaArgs m rl
  ) =>
  GqlSchemaByKind m Gql.InputObject name a (GqlNonNull (G.GqlInputObject name ())) where
  toGqlTypeByKind _ = NonNullType
    ( NamedType
        { kind: T.InputObject
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: map inputValueToField (toGqlInputValues @m (Proxy :: _ rl))
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveByKind _ = PureStep NullValue

-- A transparent newtype is its wrapped type to GraphQL: same schema type, resolved unwrapped.
instance
  ( Newtype a inner
  , GqlSchema m inner gql
  ) =>
  GqlSchemaByKind m Gql.Transparent name a gql where
  toGqlTypeByKind _ = toGqlType @m (Proxy :: _ inner)
  resolveByKind a = resolve @m (unwrap a)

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
  GqlSchemaByKind m Gql.Scalar name a (GqlNonNull (G.GqlCustomScalar "Scalar")) where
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
class GqlSchemaFields :: (Type -> Type) -> RL.RowList Type -> Row Type -> Row Type -> Constraint
class GqlSchemaFields m rl r fieldsGql | rl -> fieldsGql where
  toGqlFields :: Proxy rl -> Array T.GqlField
  resolveFields :: Record r -> Proxy rl -> Map.Map String (Step m)

instance GqlSchemaFields m RL.Nil r () where
  toGqlFields _ = []
  resolveFields _ _ = Map.empty

instance
  ( IsSymbol name
  , GqlSchema m ty gql
  , GqlFieldType ty gql fieldGql
  , GqlFieldArgs m ty
  , HasGqlDescription ty
  , HasGqlDeprecated ty
  , HasGqlCost ty
  , HasGqlCacheControl ty
  , HasGqlName ty
  , HasGqlExcluded ty
  , GqlSchemaFields m tail r tailFieldsGql
  , Row.Cons name fieldGql tailFieldsGql fieldsGql
  , Row.Lacks name tailFieldsGql
  , Row.Cons name ty trash r
  ) =>
  GqlSchemaFields m (RL.Cons name ty tail) r fieldsGql where
  toGqlFields _ =
    if gqlExcluded (Proxy :: _ ty) then toGqlFields @m @tail @r (Proxy :: _ tail)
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
          , "type": toGqlType @m (Proxy :: _ ty)
          , args: toFieldArgs @m (Proxy :: _ ty)
          , isDeprecated: isJust deprecation
          , deprecationReason: deprecation
          , cost: gqlCost (Proxy :: _ ty)
          , maxAge: (gqlCacheControl (Proxy :: _ ty)).maxAge
          , isPrivate: (gqlCacheControl (Proxy :: _ ty)).isPrivate
          }
      Array.cons field (toGqlFields @m @tail @r (Proxy :: _ tail))
  resolveFields rec _ = do
    let rest = resolveFields @m @tail @r rec (Proxy :: _ tail)
    if gqlExcluded (Proxy :: _ ty) then rest
    else do
      let recordLabel = reflectSymbol (Proxy :: _ name)
      let
        fieldName = case gqlFieldName (Proxy :: _ ty) of
          Just override -> override
          Nothing -> recordLabel
      let value = Record.get (Proxy :: _ name) rec
      let step = resolve @m value
      Map.insert fieldName step rest

-- | Determines whether a field is plain or has arguments, producing the appropriate GqlField/GqlFieldWithArgs.
class GqlFieldType :: Type -> Type -> Type -> Constraint
class GqlFieldType a gql fieldGql | a -> fieldGql

instance
  ( RowToList args argsRL
  , ToGqlArgs argsRL argsGql
  ) =>
  GqlFieldType (Record args -> result) gql (G.GqlFieldWithArgs argsGql gql)
else instance GqlFieldType a gql (G.GqlField gql)

-- | Produces the runtime argument list for a field type.
class GqlFieldArgs :: (Type -> Type) -> Type -> Constraint
class GqlFieldArgs m a where
  toFieldArgs :: Proxy a -> Array T.GqlInputValue

instance
  ( RowToList args argsRL
  , GqlSchemaArgs m argsRL
  ) =>
  GqlFieldArgs m (Record args -> result)
  where
  toFieldArgs _ = toGqlInputValues @m (Proxy :: _ argsRL)
else instance GqlFieldArgs m a where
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
else instance (IsGql kind name a, IsSymbol name, GqlArgTypesByKind kind name a gql) => GqlArgTypes a gql

class GqlArgTypesByKind :: Type -> Symbol -> Type -> Type -> Constraint
class GqlArgTypesByKind kind name a gql | kind a -> gql

instance IsSymbol name => GqlArgTypesByKind Gql.InputObject name a (GqlNonNull (G.GqlInputObject name ()))
instance IsSymbol name => GqlArgTypesByKind Gql.Enum name a (GqlNonNull (G.GqlEnum name))
instance IsSymbol name => GqlArgTypesByKind Gql.Scalar name a (GqlNonNull (G.GqlCustomScalar name))
instance (Newtype a inner, GqlArgTypes inner gql) => GqlArgTypesByKind Gql.Transparent name a gql

class GqlSchemaArgs :: (Type -> Type) -> RL.RowList Type -> Constraint
class GqlSchemaArgs m rl where
  toGqlInputValues :: Proxy rl -> Array T.GqlInputValue

instance GqlSchemaArgs m RL.Nil where
  toGqlInputValues _ = []

instance
  ( IsSymbol name
  , FromInputValue ty
  , GqlSchema m ty gql
  , HasGqlDefaultValue ty
  , GqlSchemaArgs m tail
  ) =>
  GqlSchemaArgs m (RL.Cons name ty tail) where
  toGqlInputValues _ = do
    let
      iv =
        { name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , "type": toGqlType @m (Proxy :: _ ty)
        , defaultValue: gqlDefaultValue (Proxy :: _ ty)
        }
    Array.cons iv (toGqlInputValues @m (Proxy :: _ tail))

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

class GqlVariantMembers :: (Type -> Type) -> RL.RowList Type -> Row Type -> Constraint
class GqlVariantMembers m rl row | rl -> row where
  variantMemberTypes :: Array GqlType
  resolveVariant :: Variant row -> Step m

instance GqlVariantMembers m RL.Nil () where
  variantMemberTypes = []
  resolveVariant = V.case_

instance
  ( IsSymbol label
  , GqlSchema m ty gql
  , Row.Cons label ty r1 row
  , GqlVariantMembers m tail r1
  ) =>
  GqlVariantMembers m (RL.Cons label ty tail) row where
  variantMemberTypes = Array.cons (toGqlType @m (Proxy :: _ ty)) (variantMemberTypes @m @tail @r1)
  resolveVariant = V.on (Proxy :: _ label) (resolve @m) (resolveVariant @m @tail)

-- Helpers for Name type renaming

renameType :: String -> GqlType -> GqlType
renameType n = case _ of
  NonNullType (NamedType r) -> NonNullType (NamedType (r { name = n }))
  NamedType r -> NamedType (r { name = n })
  t -> t

renameObjectStep :: forall m. String -> Step m -> Step m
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
