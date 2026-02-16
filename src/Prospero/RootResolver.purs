module Prospero.RootResolver
  ( Schema
  , mkSchema
  , mkSchema'
  , mkSchemaWithMutations
  , mkSchemaWithSubscriptions
  , mkSchemaFull
  , withMutations
  , withSubscriptions
  , withFederation
  , executeQuery
  , executeOperation
  , executeOperationWith
  ) where

import Prelude

import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prospero.Execution (Selection, FieldWrapperFn, executeStep)
import Prospero.Parser.AST (OperationType(..))
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Federation (EntityResolvers, injectFederation)
import Prospero.Introspection (injectIntrospection)
import Prospero.Schema (class GqlSchema, toGqlType, resolve)
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..))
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
mkSchema = mkSchema' { introspection: true }

mkSchema'
  :: forall ctx errs q qGql
   . GqlSchema ctx errs (Record q) qGql
  => { introspection :: Boolean }
  -> Record q
  -> Schema ctx errs qGql
mkSchema' opts queries = do
  let
    base =
      { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
      , mutation: Nothing
      , subscription: Nothing
      , queryStep: renameStep "Query" (resolve @ctx @errs queries)
      , mutationStep: Nothing
      , subscriptionStep: Nothing
      }
  if opts.introspection then injectIntrospection base else base

mkSchemaWithMutations
  :: forall ctx errs q m qGql mGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record m) mGql
  => Record q
  -> Record m
  -> Schema ctx errs qGql
mkSchemaWithMutations queries mutations = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
  , mutation: Just (renameGqlType "Mutation" (toGqlType @ctx @errs (Proxy :: _ (Record m))))
  , subscription: Nothing
  , queryStep: renameStep "Query" (resolve @ctx @errs queries)
  , mutationStep: Just (renameStep "Mutation" (resolve @ctx @errs mutations))
  , subscriptionStep: Nothing
  }

mkSchemaWithSubscriptions
  :: forall ctx errs q s qGql sGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record s) sGql
  => Record q
  -> Record s
  -> Schema ctx errs qGql
mkSchemaWithSubscriptions queries subscriptions = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
  , mutation: Nothing
  , subscription: Just (renameGqlType "Subscription" (toGqlType @ctx @errs (Proxy :: _ (Record s))))
  , queryStep: renameStep "Query" (resolve @ctx @errs queries)
  , mutationStep: Nothing
  , subscriptionStep: Just (renameStep "Subscription" (resolve @ctx @errs subscriptions))
  }

mkSchemaFull
  :: forall ctx errs q m s qGql mGql sGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record m) mGql
  => GqlSchema ctx errs (Record s) sGql
  => Record q
  -> Record m
  -> Record s
  -> Schema ctx errs qGql
mkSchemaFull queries mutations subscriptions = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
  , mutation: Just (renameGqlType "Mutation" (toGqlType @ctx @errs (Proxy :: _ (Record m))))
  , subscription: Just (renameGqlType "Subscription" (toGqlType @ctx @errs (Proxy :: _ (Record s))))
  , queryStep: renameStep "Query" (resolve @ctx @errs queries)
  , mutationStep: Just (renameStep "Mutation" (resolve @ctx @errs mutations))
  , subscriptionStep: Just (renameStep "Subscription" (resolve @ctx @errs subscriptions))
  }

withMutations
  :: forall ctx errs m mGql gql
   . GqlSchema ctx errs (Record m) mGql
  => Record m
  -> Schema ctx errs gql
  -> Schema ctx errs gql
withMutations mutations schema = injectIntrospection (stripIntrospection schema)
  { mutation = Just (renameGqlType "Mutation" (toGqlType @ctx @errs (Proxy :: _ (Record m))))
  , mutationStep = Just (renameStep "Mutation" (resolve @ctx @errs mutations))
  }

withSubscriptions
  :: forall ctx errs s sGql gql
   . GqlSchema ctx errs (Record s) sGql
  => Record s
  -> Schema ctx errs gql
  -> Schema ctx errs gql
withSubscriptions subscriptions schema = injectIntrospection (stripIntrospection schema)
  { subscription = Just (renameGqlType "Subscription" (toGqlType @ctx @errs (Proxy :: _ (Record s))))
  , subscriptionStep = Just (renameStep "Subscription" (resolve @ctx @errs subscriptions))
  }

stripIntrospection :: forall ctx errs gql. Schema ctx errs gql -> Schema ctx errs gql
stripIntrospection schema = schema { queryStep = stripped }
  where
  stripped = case schema.queryStep of
    ObjectStep name fields -> ObjectStep name (Map.delete "__schema" (Map.delete "__type" fields))
    other -> other

executeQuery :: forall ctx errs schemaGql. Schema ctx errs schemaGql -> Array Selection -> Om ctx errs ResponseValue
executeQuery schema selections = executeStep [] selections schema.queryStep

type ParsedOperation =
  { operationType :: OperationType
  , selections :: Array Selection
  }

executeOperation :: forall ctx errs schemaGql. Schema ctx errs schemaGql -> ParsedOperation -> Om ctx errs ResponseValue
executeOperation = executeOperationWith []

executeOperationWith :: forall ctx errs schemaGql. Array (FieldWrapperFn ctx errs) -> Schema ctx errs schemaGql -> ParsedOperation -> Om ctx errs ResponseValue
executeOperationWith fieldWrappers schema op = case op.operationType of
  Query -> executeStep fieldWrappers op.selections schema.queryStep
  Mutation -> case schema.mutationStep of
    Just step -> executeStep fieldWrappers op.selections step
    Nothing -> pure NullValue
  Subscription -> case schema.subscriptionStep of
    Just step -> executeStep fieldWrappers op.selections step
    Nothing -> pure NullValue

renameGqlType :: String -> GqlType -> GqlType
renameGqlType name = case _ of
  NonNullType (NamedType r) -> NonNullType (NamedType (r { name = name }))
  NamedType r -> NamedType (r { name = name })
  t -> t

renameStep :: forall ctx errs. String -> Step ctx errs -> Step ctx errs
renameStep name = case _ of
  ObjectStep _ fields -> ObjectStep name fields
  s -> s

withFederation :: forall ctx errs gql. EntityResolvers ctx errs -> Schema ctx errs gql -> Schema ctx errs gql
withFederation resolvers schema = injectIntrospection (stripIntrospection (injectFederation resolvers schema))
