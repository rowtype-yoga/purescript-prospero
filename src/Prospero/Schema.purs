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
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Prospero.GqlTypes (class StripNonNull, GqlBoolean, GqlFloat, GqlInt, GqlList, GqlNonNull, GqlNullable, GqlObject, GqlString)
import Prospero.GqlTypes as G
import Prospero.InputValue (class FromInputValue, class FromInputRecord, fromInputRecord)
import Prospero.Metadata (GqlName)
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

instance GqlSchema ctx errs String (GqlNonNull GqlString) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [] })
  resolve s = PureStep (StringValue s)

instance GqlSchema ctx errs Int (GqlNonNull GqlInt) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Int", description: Nothing, fields: [] })
  resolve i = PureStep (IntValue i)

instance GqlSchema ctx errs Number (GqlNonNull GqlFloat) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Float", description: Nothing, fields: [] })
  resolve n = PureStep (NumberValue n)

instance GqlSchema ctx errs Boolean (GqlNonNull GqlBoolean) where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [] })
  resolve b = PureStep (BooleanValue b)

instance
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

instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Array a) (GqlNonNull (GqlList gql)) where
  toGqlType _ = NonNullType (ListType (toGqlType @ctx @errs (Proxy :: _ a)))
  resolve xs = ListStep (map (resolve @ctx @errs) xs)

instance GqlSchema ctx errs a gql => GqlSchema ctx errs (Om ctx errs a) gql where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve om = OmStep (map (resolve @ctx @errs) om)

instance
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

instance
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
        }
    )
  resolve rec = ObjectStep "Object" (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

instance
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
        }
    )
  resolve named = do
    let rec = unsafeCoerce named :: Record r
    ObjectStep (reflectSymbol (Proxy :: _ name)) (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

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
  , GqlSchemaFields ctx errs tail r tailFieldsGql
  , Row.Cons name fieldGql tailFieldsGql fieldsGql
  , Row.Lacks name tailFieldsGql
  , Row.Cons name ty trash r
  ) =>
  GqlSchemaFields ctx errs (RL.Cons name ty tail) r fieldsGql where
  toGqlFields _ = do
    let fieldName = reflectSymbol (Proxy :: _ name)
    let
      field =
        { name: fieldName
        , description: Nothing
        , "type": toGqlType @ctx @errs (Proxy :: _ ty)
        , args: toFieldArgs @ctx @errs (Proxy :: _ ty)
        , isDeprecated: false
        , deprecationReason: Nothing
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
        }
    Array.cons iv (toGqlInputValues @ctx @errs (Proxy :: _ tail))
