module Prospero.Schema
  ( class GqlSchema
  , toGqlType
  , resolve
  , class GqlSchemaIn
  , toGqlTypeIn
  , resolveIn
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
  , ResolversInProgress
  , noResolversYet
  , class GqlObjectOnce
  , toGqlObjectOnce
  , resolveObjectOnce
  , class Expanding
  , class ObjectLike
  , objectLikeKind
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
import Prospero.Failure (class ArgumentFailure, argumentFailure)
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Boolean (False, True)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Data.Generic.Rep (class Generic, Constructor(..), NoArguments(..), Sum(..), from, to)
import Data.Newtype (class Newtype, unwrap)
import Prospero.GqlTypes (GqlBoolean, GqlFloat, GqlInt, GqlList, GqlNonNull, GqlNullable, GqlString)
import Prospero.GqlTypes as G
import Prospero.InputValue (class FromInputValue, InputValue(..), class FromInputRecord, fromInputRecord)
import Prospero.Metadata (class IsGql, Described, Deprecated, Defaulted, Cost, MaxAge, Private, Named, Name, Excluded, class HasGqlDescription, gqlDescription, class HasGqlDeprecated, gqlDeprecationReason, class HasGqlDefaultValue, gqlDefaultValue, class HasGqlCost, gqlCost, class HasGqlCacheControl, gqlCacheControl, class HasGqlName, gqlFieldName, class HasGqlExcluded, gqlExcluded)
import Prospero.Metadata as Gql
import Prospero.Scalars (ID(..))

import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Relay (Connection(..), Edge(..), PageInfo)
import Prospero.Subscription (EventSource)
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T
import Foreign (Foreign, unsafeFromForeign, unsafeToForeign)
import Foreign.Object as Object
import Partial.Unsafe (unsafeCrashWith)
import Record (get) as Record
import Type.Proxy (Proxy(..))

-- | Maps a PureScript type to its GraphQL type and the way its values resolve. `gql` is the type
-- | itself behind a `Proxy`: nothing reads a type-level shape of the schema, and an object type
-- | whose fields refer back to it would make such a shape infinite.
class GqlSchema :: (Type -> Type) -> Type -> Type -> Constraint
class GqlSchema m a gql | a -> gql where
  toGqlType :: Proxy a -> GqlType
  resolve :: a -> Step m

instance GqlSchemaIn m NoNamesYet a => GqlSchema m a (Proxy a) where
  toGqlType _ = toGqlTypeIn @m @NoNamesYet (Proxy :: _ a)
  resolve = resolveIn @m @NoNamesYet noResolversYet

-- | Nothing is being expanded at the root of a schema or inside the arguments of a field.
type NoNamesYet :: RL.RowList Type
type NoNamesYet = RL.Nil

-- | `GqlSchema` while the object types in `names` are being written out, each with the type of its
-- | values. An object type met again inside its own fields is a reference to it by name, resolved by
-- | the function that resolves it further out, so types may refer to each other.
class GqlSchemaIn :: (Type -> Type) -> RL.RowList Type -> Type -> Constraint
class GqlSchemaIn m names a where
  toGqlTypeIn :: Proxy a -> GqlType
  resolveIn :: ResolversInProgress m -> a -> Step m

-- Concrete scalar instances
instance GqlSchemaIn m names String where
  toGqlTypeIn _ = builtinScalar "String"
  resolveIn _ s = PureStep (StringValue s)

else instance GqlSchemaIn m names Int where
  toGqlTypeIn _ = builtinScalar "Int"
  resolveIn _ i = PureStep (IntValue i)

else instance GqlSchemaIn m names Number where
  toGqlTypeIn _ = builtinScalar "Float"
  resolveIn _ n = PureStep (NumberValue n)

else instance GqlSchemaIn m names Boolean where
  toGqlTypeIn _ = builtinScalar "Boolean"
  resolveIn _ b = PureStep (BooleanValue b)

else instance GqlSchemaIn m names ID where
  toGqlTypeIn _ = builtinScalar "ID"
  resolveIn _ (ID s) = PureStep (StringValue s)

-- Structural type instances
else instance GqlSchemaIn m names a => GqlSchemaIn m names (Maybe a) where
  toGqlTypeIn _ = case toGqlTypeIn @m @names (Proxy :: _ a) of
    NonNullType t -> t
    t -> t
  resolveIn objects = case _ of
    Nothing -> PureStep NullValue
    Just a -> resolveIn @m @names objects a

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Array a) where
  toGqlTypeIn _ = NonNullType (ListType (toGqlTypeIn @m @names (Proxy :: _ a)))
  resolveIn objects xs = ListStep (map (resolveIn @m @names objects) xs)

else instance GqlSchemaIn m names a => GqlSchemaIn m names (EventSource a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn _ _ = PureStep NullValue

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Edge a) where
  toGqlTypeIn _ = do
    let innerType = toGqlTypeIn @m @names (Proxy :: _ a)
    let innerName = extractTypeName innerType
    NonNullType
      ( NamedType
          { kind: Object
          , name: innerName <> "Edge"
          , description: Nothing
          , fields:
              [ { name: "node", description: Nothing, "type": innerType, args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              , { name: "cursor", description: Nothing, "type": builtinScalar "String", args: [], isDeprecated: false, deprecationReason: Nothing, cost: 1, maxAge: Nothing, isPrivate: false }
              ]
          , enumValues: []
          , possibleTypes: []
          , keys: []
          }
      )
  resolveIn objects (Edge e) = ObjectStep (extractTypeName (toGqlTypeIn @m @names (Proxy :: _ a)) <> "Edge")
    ( Map.fromFoldable
        [ "node" /\ resolveIn @m @names objects e.node
        , "cursor" /\ PureStep (StringValue e.cursor)
        ]
    )

else instance
  ( GqlSchemaIn m names a
  , GqlSchemaIn m names (Edge a)
  , GqlSchemaIn m names PageInfo
  ) =>
  GqlSchemaIn m names (Connection a) where
  toGqlTypeIn _ = do
    let innerType = toGqlTypeIn @m @names (Proxy :: _ a)
    let innerName = extractTypeName innerType
    let edgeType = toGqlTypeIn @m @names (Proxy :: _ (Edge a))
    let pageInfoType = toGqlTypeIn @m @names (Proxy :: _ PageInfo)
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
  resolveIn objects (Connection c) = do
    let innerName = extractTypeName (toGqlTypeIn @m @names (Proxy :: _ a))
    ObjectStep (innerName <> "Connection")
      ( Map.fromFoldable
          [ "edges" /\ ListStep (map (resolveIn @m @names objects) c.edges)
          , "pageInfo" /\ resolveIn @m @names objects c.pageInfo
          , "totalCount" /\ resolveIn @m @names objects c.totalCount
          ]
      )

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Described desc a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Deprecated reason a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Defaulted value a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Cost cost a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance GqlSchemaIn m names a => GqlSchemaIn m names (MaxAge seconds a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Named gqlName a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance (IsSymbol name, GqlSchemaIn m names a) => GqlSchemaIn m names (Name name a) where
  toGqlTypeIn _ = renameType (reflectSymbol (Proxy :: _ name)) (toGqlTypeIn @m @names (Proxy :: _ a))
  resolveIn objects n = renameObjectStep (reflectSymbol (Proxy :: _ name)) (resolveIn @m @names objects (unwrap n))

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Excluded a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance GqlSchemaIn m names a => GqlSchemaIn m names (Private a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects = resolveIn @m @names objects <<< unwrap

else instance
  ( RowToList args argsRL
  , FromInputRecord argsRL args
  , GqlSchemaArgs m argsRL
  , GqlSchemaIn m names a
  , MonadThrow failure m
  , ArgumentFailure failure
  ) =>
  GqlSchemaIn m names (Record args -> a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects f = FunctionStep \inputMap ->
    case fromInputRecord (Proxy :: _ argsRL) inputMap of
      Left err -> EffectStep (throwError (argumentFailure (show err)))
      Right args -> resolveIn @m @names objects (f args)

-- Record instance (anonymous objects)
else instance
  ( RowToList r rl
  , GqlSchemaFields m names rl r
  ) =>
  GqlSchemaIn m names (Record r) where
  toGqlTypeIn _ = NonNullType
    ( NamedType
        { kind: Object
        , name: "Object"
        , description: Nothing
        , fields: toGqlFields @m @names @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveIn objects rec = ObjectStep "Object" (resolveFields @m @names @rl @r objects rec (Proxy :: _ rl))

-- A resolver in the resolver monad itself, `m a`: after every instance whose head is an
-- application of a type constructor of its own, so that with `m` not yet known none of them
-- partially overlaps it.
else instance (Functor m, GqlSchemaIn m names a) => GqlSchemaIn m names (m a) where
  toGqlTypeIn _ = toGqlTypeIn @m @names (Proxy :: _ a)
  resolveIn objects effect = EffectStep (map (resolveIn @m @names objects) effect)

-- Newtype-based instance: single catch-all that dispatches via IsGql fundep

else instance
  ( IsGql kind name a
  , IsSymbol name
  , GqlSchemaByKind m names kind name a
  ) =>
  GqlSchemaIn m names a where
  toGqlTypeIn _ = toGqlTypeByKind @m @names @kind @name (Proxy :: _ a)
  resolveIn = resolveByKind @m @names @kind @name

-- | Dispatch GqlSchema behavior based on the GqlKind tag
class GqlSchemaByKind :: (Type -> Type) -> RL.RowList Type -> Type -> Symbol -> Type -> Constraint
class GqlSchemaByKind m names kind name a where
  toGqlTypeByKind :: Proxy a -> GqlType
  resolveByKind :: ResolversInProgress m -> a -> Step m

-- Objects and interfaces are written out once along any path through the schema; inside their own
-- fields they are references by name.
instance
  ( Expanding name names already
  , GqlObjectOnce already m names Gql.Object name a
  ) =>
  GqlSchemaByKind m names Gql.Object name a where
  toGqlTypeByKind _ = toGqlObjectOnce @already @m @names @Gql.Object @name (Proxy :: _ a)
  resolveByKind = resolveObjectOnce @already @m @names @Gql.Object @name

instance
  ( Expanding name names already
  , GqlObjectOnce already m names Gql.Interface name a
  ) =>
  GqlSchemaByKind m names Gql.Interface name a where
  toGqlTypeByKind _ = toGqlObjectOnce @already @m @names @Gql.Interface @name (Proxy :: _ a)
  resolveByKind = resolveObjectOnce @already @m @names @Gql.Interface @name

instance
  ( IsSymbol name
  , Generic a rep
  , GqlEnumValues rep
  , GqlEnumResolve rep
  ) =>
  GqlSchemaByKind m names Gql.Enum name a where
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
  resolveByKind _ a = PureStep (EnumValue (enumToString (from a)))

instance
  ( IsSymbol name
  , Newtype a (Variant row)
  , RowToList row rl
  , GqlVariantMembers m names rl row
  ) =>
  GqlSchemaByKind m names Gql.Union name a where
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
    memberTypeNames = Array.mapMaybe extractMemberName (variantMemberTypes @m @names @rl @row)
    extractMemberName = case _ of
      NonNullType (NamedType { name: n }) -> Just n
      NamedType { name: n } -> Just n
      _ -> Nothing
  resolveByKind objects a = resolveVariant @m @names @rl objects (unwrap a)

instance
  ( IsSymbol name
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaArgs m rl
  ) =>
  GqlSchemaByKind m names Gql.InputObject name a where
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
  resolveByKind _ _ = PureStep NullValue

-- A transparent newtype is its wrapped type to GraphQL: same schema type, resolved unwrapped.
instance
  ( Newtype a inner
  , GqlSchemaIn m names inner
  ) =>
  GqlSchemaByKind m names Gql.Transparent name a where
  toGqlTypeByKind _ = toGqlTypeIn @m @names (Proxy :: _ inner)
  resolveByKind objects a = resolveIn @m @names objects (unwrap a)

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
  GqlSchemaByKind m names Gql.Scalar name a where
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
  resolveByKind _ a = PureStep (scalarToResponseValue (unwrap a))

-- | Whether an object type of a name is already being written out further up: `True` when one of
-- | the labels of `names` is `name`.
class Expanding :: Symbol -> RL.RowList Type -> Boolean -> Constraint
class Expanding name names already | name names -> already

instance Expanding name RL.Nil False
else instance Expanding name (RL.Cons name value rest) True
else instance Expanding name rest already => Expanding name (RL.Cons other value rest) already

-- | The GraphQL kind an object-like type is written out as.
class ObjectLike :: Type -> Constraint
class ObjectLike kind where
  objectLikeKind :: GqlTypeKind

instance ObjectLike Gql.Object where
  objectLikeKind = Object

instance ObjectLike Gql.Interface where
  objectLikeKind = Interface

-- | An object or interface type, written out with its fields the first time it is met along a path
-- | (`already` is `False`), and a reference by name inside its own fields (`True`), resolved by the
-- | function that resolves its values out there.
class GqlObjectOnce :: Boolean -> (Type -> Type) -> RL.RowList Type -> Type -> Symbol -> Type -> Constraint
class GqlObjectOnce already m names kind name a where
  toGqlObjectOnce :: Proxy a -> GqlType
  resolveObjectOnce :: ResolversInProgress m -> a -> Step m

instance
  ( IsSymbol name
  , ObjectLike kind
  , Newtype a (Record r)
  , RowToList r rl
  , GqlSchemaFields m (RL.Cons name a names) rl r
  ) =>
  GqlObjectOnce False m names kind name a where
  toGqlObjectOnce _ = NonNullType
    ( NamedType
        { kind: objectLikeKind @kind
        , name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , fields: toGqlFields @m @(RL.Cons name a names) @rl @r (Proxy :: _ rl)
        , enumValues: []
        , possibleTypes: []
        , keys: []
        }
    )
  resolveObjectOnce objects = resolveObject
    where
    resolveObject :: a -> Step m
    resolveObject a = ObjectStep (reflectSymbol (Proxy :: _ name))
      ( resolveFields @m @(RL.Cons name a names) @rl @r
          (rememberResolver (reflectSymbol (Proxy :: _ name)) resolveObject objects)
          (unwrap a)
          (Proxy :: _ rl)
      )

instance
  ( IsSymbol name
  , ObjectLike kind
  ) =>
  GqlObjectOnce True m names kind name a where
  toGqlObjectOnce _ = NonNullType (referenceTo (objectLikeKind @kind) (reflectSymbol (Proxy :: _ name)))
  resolveObjectOnce = recallResolver (reflectSymbol (Proxy :: _ name))

-- | The functions resolving the object types being written out, by name. `names` knows the type of
-- | each one, so a name recalled where `Expanding` found it gives back a function of that type.
newtype ResolversInProgress :: (Type -> Type) -> Type
newtype ResolversInProgress m = ResolversInProgress (Object.Object Foreign)

noResolversYet :: forall m. ResolversInProgress m
noResolversYet = ResolversInProgress Object.empty

rememberResolver :: forall m a. String -> (a -> Step m) -> ResolversInProgress m -> ResolversInProgress m
rememberResolver name resolver (ResolversInProgress resolvers) = ResolversInProgress (Object.insert name (unsafeToForeign resolver) resolvers)

recallResolver :: forall m a. String -> ResolversInProgress m -> a -> Step m
recallResolver name (ResolversInProgress resolvers) = case Object.lookup name resolvers of
  Just resolver -> unsafeFromForeign resolver
  Nothing -> unsafeCrashWith ("prospero: no resolver for " <> name <> " while resolving its own fields")

-- | A type that is defined elsewhere in the schema, by name: the same kind and name, no fields.
referenceTo :: GqlTypeKind -> String -> GqlType
referenceTo kind name = NamedType { kind, name, description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }

builtinScalar :: String -> GqlType
builtinScalar name = NonNullType (NamedType { kind: Scalar, name, description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })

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

-- | Walks a record's RowList for its runtime GqlFields and the resolution of its values.
class GqlSchemaFields :: (Type -> Type) -> RL.RowList Type -> RL.RowList Type -> Row Type -> Constraint
class GqlSchemaFields m names rl r where
  toGqlFields :: Proxy rl -> Array T.GqlField
  resolveFields :: ResolversInProgress m -> Record r -> Proxy rl -> Map.Map String (Step m)

instance GqlSchemaFields m names RL.Nil r where
  toGqlFields _ = []
  resolveFields _ _ _ = Map.empty

instance
  ( IsSymbol name
  , GqlSchemaIn m names ty
  , GqlFieldArgs m ty
  , HasGqlDescription ty
  , HasGqlDeprecated ty
  , HasGqlCost ty
  , HasGqlCacheControl ty
  , HasGqlName ty
  , HasGqlExcluded ty
  , GqlSchemaFields m names tail r
  , Row.Cons name ty trash r
  ) =>
  GqlSchemaFields m names (RL.Cons name ty tail) r where
  toGqlFields _ =
    if gqlExcluded (Proxy :: _ ty) then toGqlFields @m @names @tail @r (Proxy :: _ tail)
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
          , "type": toGqlTypeIn @m @names (Proxy :: _ ty)
          , args: toFieldArgs @m (Proxy :: _ ty)
          , isDeprecated: isJust deprecation
          , deprecationReason: deprecation
          , cost: gqlCost (Proxy :: _ ty)
          , maxAge: (gqlCacheControl (Proxy :: _ ty)).maxAge
          , isPrivate: (gqlCacheControl (Proxy :: _ ty)).isPrivate
          }
      Array.cons field (toGqlFields @m @names @tail @r (Proxy :: _ tail))
  resolveFields objects rec _ = do
    let rest = resolveFields @m @names @tail @r objects rec (Proxy :: _ tail)
    if gqlExcluded (Proxy :: _ ty) then rest
    else do
      let recordLabel = reflectSymbol (Proxy :: _ name)
      let
        fieldName = case gqlFieldName (Proxy :: _ ty) of
          Just override -> override
          Nothing -> recordLabel
      let value = Record.get (Proxy :: _ name) rec
      let step = resolveIn @m @names objects value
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
  , GqlSchemaIn m NoNamesYet ty
  , HasGqlDefaultValue ty
  , GqlSchemaArgs m tail
  ) =>
  GqlSchemaArgs m (RL.Cons name ty tail) where
  toGqlInputValues _ = do
    let
      iv =
        { name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , "type": toGqlTypeIn @m @NoNamesYet (Proxy :: _ ty)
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

class GqlVariantMembers :: (Type -> Type) -> RL.RowList Type -> RL.RowList Type -> Row Type -> Constraint
class GqlVariantMembers m names rl row | rl -> row where
  variantMemberTypes :: Array GqlType
  resolveVariant :: ResolversInProgress m -> Variant row -> Step m

instance GqlVariantMembers m names RL.Nil () where
  variantMemberTypes = []
  resolveVariant _ = V.case_

instance
  ( IsSymbol label
  , GqlSchemaIn m names ty
  , Row.Cons label ty r1 row
  , GqlVariantMembers m names tail r1
  ) =>
  GqlVariantMembers m names (RL.Cons label ty tail) row where
  variantMemberTypes = Array.cons (toGqlTypeIn @m @names (Proxy :: _ ty)) (variantMemberTypes @m @names @tail @r1)
  resolveVariant objects = V.on (Proxy :: _ label) (resolveIn @m @names objects) (resolveVariant @m @names @tail objects)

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
