module Prospero.Schema
  ( class GqlSchema
  , toGqlType
  , resolve
  , class GqlSchemaFields
  , toGqlFields
  , resolveFields
  , class GqlSchemaArgs
  , toGqlInputValues
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Symbol (class IsSymbol, reflectSymbol)
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Prospero.InputValue (class FromInputValue, class FromInputRecord, fromInputRecord)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..), GqlField, GqlInputValue)
import Record (get) as Record
import Type.Proxy (Proxy(..))
import Yoga.Om (Om)

class GqlSchema :: Type -> Row Type -> Type -> Constraint
class GqlSchema ctx errs a where
  toGqlType :: Proxy a -> GqlType
  resolve :: a -> Step ctx errs

instance GqlSchema ctx errs String where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [] })
  resolve s = PureStep (StringValue s)

instance GqlSchema ctx errs Int where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Int", description: Nothing, fields: [] })
  resolve i = PureStep (IntValue i)

instance GqlSchema ctx errs Number where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Float", description: Nothing, fields: [] })
  resolve n = PureStep (NumberValue n)

instance GqlSchema ctx errs Boolean where
  toGqlType _ = NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [] })
  resolve b = PureStep (BooleanValue b)

instance GqlSchema ctx errs a => GqlSchema ctx errs (Maybe a) where
  toGqlType _ = case toGqlType @ctx @errs (Proxy :: _ a) of
    NonNullType t -> t
    t -> t
  resolve = case _ of
    Nothing -> PureStep NullValue
    Just a -> resolve a

instance GqlSchema ctx errs a => GqlSchema ctx errs (Array a) where
  toGqlType _ = NonNullType (ListType (toGqlType @ctx @errs (Proxy :: _ a)))
  resolve xs = ListStep (map (resolve @ctx @errs) xs)

instance GqlSchema ctx errs a => GqlSchema ctx errs (Om ctx errs a) where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve om = OmStep (map (resolve @ctx @errs) om)

instance
  ( RowToList args argsRL
  , FromInputRecord argsRL args
  , GqlSchemaArgs argsRL
  , GqlSchema ctx errs a
  ) =>
  GqlSchema ctx errs (Record args -> a) where
  toGqlType _ = toGqlType @ctx @errs (Proxy :: _ a)
  resolve f = FunctionStep \inputMap ->
    case fromInputRecord (Proxy :: _ argsRL) inputMap of
      Nothing -> PureStep NullValue
      Just args -> resolve @ctx @errs (f args)

instance
  ( RowToList r rl
  , GqlSchemaFields ctx errs rl r
  ) =>
  GqlSchema ctx errs (Record r) where
  toGqlType _ = NonNullType
    ( NamedType
        { kind: Object
        , name: "Object"
        , description: Nothing
        , fields: toGqlFields @ctx @errs @rl @r (Proxy :: _ rl)
        }
    )
  resolve rec = ObjectStep "Object" (resolveFields @ctx @errs @rl @r rec (Proxy :: _ rl))

class GqlSchemaFields :: Type -> Row Type -> RL.RowList Type -> Row Type -> Constraint
class GqlSchemaFields ctx errs rl r where
  toGqlFields :: Proxy rl -> Array GqlField
  resolveFields :: Record r -> Proxy rl -> Map.Map String (Step ctx errs)

instance GqlSchemaFields ctx errs RL.Nil r where
  toGqlFields _ = []
  resolveFields _ _ = Map.empty

instance
  ( IsSymbol name
  , GqlSchema ctx errs ty
  , GqlSchemaFields ctx errs tail r
  , Row.Cons name ty trash r
  ) =>
  GqlSchemaFields ctx errs (RL.Cons name ty tail) r where
  toGqlFields _ = do
    let fieldName = reflectSymbol (Proxy :: _ name)
    let
      field =
        { name: fieldName
        , description: Nothing
        , "type": toGqlType @ctx @errs (Proxy :: _ ty)
        , args: []
        , isDeprecated: false
        , deprecationReason: Nothing
        }
    Array.cons field (toGqlFields @ctx @errs @tail @r (Proxy :: _ tail))
  resolveFields rec _ = do
    let fieldName = reflectSymbol (Proxy :: _ name)
    let value = Record.get (Proxy :: _ name) rec
    let step = resolve @ctx @errs value
    Map.insert fieldName step (resolveFields @ctx @errs @tail @r rec (Proxy :: _ tail))

class GqlSchemaArgs :: RL.RowList Type -> Constraint
class GqlSchemaArgs rl where
  toGqlInputValues :: Proxy rl -> Array GqlInputValue

instance GqlSchemaArgs RL.Nil where
  toGqlInputValues _ = []

instance
  ( IsSymbol name
  , FromInputValue ty
  , GqlSchemaArgs tail
  ) =>
  GqlSchemaArgs (RL.Cons name ty tail) where
  toGqlInputValues _ = do
    let
      iv =
        { name: reflectSymbol (Proxy :: _ name)
        , description: Nothing
        , "type": NamedType { kind: Scalar, name: "String", description: Nothing, fields: [] }
        }
    Array.cons iv (toGqlInputValues (Proxy :: _ tail))
