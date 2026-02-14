module Prospero.RootResolver where

import Prelude

import Data.Maybe (Maybe(..))
import Prospero.Execution (Selection, executeStep)
import Prospero.Parser.AST (OperationType(..))
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Introspection (injectIntrospection)
import Prospero.Schema (class GqlSchema, toGqlType, resolve)
import Prospero.Step (Step)
import Prospero.Types (GqlType)
import Type.Proxy (Proxy(..))
import Yoga.Om (Om)

type Schema :: Type -> Row Type -> Type -> Type
type Schema ctx errs schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step ctx errs
  , mutationStep :: Maybe (Step ctx errs)
  , subscriptionStep :: Maybe (Step ctx errs)
  }

mkSchema
  :: forall ctx errs q qGql
   . GqlSchema ctx errs (Record q) qGql
  => Record q
  -> Schema ctx errs qGql
mkSchema queries = injectIntrospection
  { query: toGqlType @ctx @errs (Proxy :: _ (Record q))
  , mutation: Nothing
  , subscription: Nothing
  , queryStep: resolve @ctx @errs queries
  , mutationStep: Nothing
  , subscriptionStep: Nothing
  }

mkSchemaWithMutations
  :: forall ctx errs q m qGql mGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record m) mGql
  => Record q
  -> Record m
  -> Schema ctx errs qGql
mkSchemaWithMutations queries mutations = injectIntrospection
  { query: toGqlType @ctx @errs (Proxy :: _ (Record q))
  , mutation: Just (toGqlType @ctx @errs (Proxy :: _ (Record m)))
  , subscription: Nothing
  , queryStep: resolve @ctx @errs queries
  , mutationStep: Just (resolve @ctx @errs mutations)
  , subscriptionStep: Nothing
  }

executeQuery :: forall ctx errs schemaGql. Schema ctx errs schemaGql -> Array Selection -> Om ctx errs ResponseValue
executeQuery schema selections = executeStep selections schema.queryStep

type ParsedOperation =
  { operationType :: OperationType
  , selections :: Array Selection
  }

executeOperation :: forall ctx errs schemaGql. Schema ctx errs schemaGql -> ParsedOperation -> Om ctx errs ResponseValue
executeOperation schema op = case op.operationType of
  Query -> executeStep op.selections schema.queryStep
  Mutation -> case schema.mutationStep of
    Just step -> executeStep op.selections step
    Nothing -> pure NullValue
  Subscription -> case schema.subscriptionStep of
    Just step -> executeStep op.selections step
    Nothing -> pure NullValue
