module Prospero.RootResolver where

import Prelude

import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prim.Row as Row
import Prim.RowList as RL
import Prim.RowList (class RowToList)
import Prospero.Execution (Selection, FieldWrapperFn, executeStep)
import Prospero.Parser.AST (OperationType(..))
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Federation (EntityResolvers, injectFederation)
import Prospero.Introspection (injectIntrospection)
import Prospero.GqlQuery (GqlQuery)
import Prospero.Schema (class GqlSchema, toGqlType, resolve)
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..))

import Type.Proxy (Proxy(..))
import Yoga.Om (Om)

-- | Extracts the row from a Record type
class RecordRow (rec :: Type) (row :: Row Type) | rec -> row

instance RecordRow (Record row) row

-- | Derives the Om-wrapped implementation row from a pure schema row.
-- | Plain fields get wrapped in Om, function fields get their return type wrapped.
class ImplType (ctx :: Type) (errs :: Row Type) (schemaRL :: RL.RowList Type) (implRow :: Row Type) | ctx errs schemaRL -> implRow

instance ImplType ctx errs RL.Nil ()

else instance
  ( ImplType ctx errs tail tailImpl
  , Row.Cons name (Record args -> Om ctx errs result) tailImpl implRow
  , Row.Lacks name tailImpl
  ) =>
  ImplType ctx errs (RL.Cons name (GqlQuery (Record args) result) tail) implRow

else instance
  ( ImplType ctx errs tail tailImpl
  , Row.Cons name (Om ctx errs ty) tailImpl implRow
  , Row.Lacks name tailImpl
  ) =>
  ImplType ctx errs (RL.Cons name (GqlQuery Unit ty) tail) implRow

type GraphQL :: Type -> Row Type -> Type -> Type
type GraphQL ctx errs schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step ctx errs
  , mutationStep :: Maybe (Step ctx errs)
  , subscriptionStep :: Maybe (Step ctx errs)
  }

graphql
  :: forall @queries queriesRow queriesRL ctx errs implRow qGql
   . RecordRow queries queriesRow
  => RowToList queriesRow queriesRL
  => ImplType ctx errs queriesRL implRow
  => GqlSchema ctx errs (Record implRow) qGql
  => Record implRow
  -> GraphQL ctx errs qGql
graphql queries = mkGraphQLOpts { introspection: true } queries

graphqlWithMutations
  :: forall @queries @mutations qRow qRL mRow mRL ctx errs qImpl mImpl qGql mGql
   . RecordRow queries qRow
  => RowToList qRow qRL
  => ImplType ctx errs qRL qImpl
  => GqlSchema ctx errs (Record qImpl) qGql
  => RecordRow mutations mRow
  => RowToList mRow mRL
  => ImplType ctx errs mRL mImpl
  => GqlSchema ctx errs (Record mImpl) mGql
  => { queries :: Record qImpl, mutations :: Record mImpl }
  -> GraphQL ctx errs qGql
graphqlWithMutations { queries, mutations } = mkGraphQLWithMutations queries mutations

graphqlWithSubscriptions
  :: forall @queries qRow qRL ctx errs qImpl s qGql sGql
   . RecordRow queries qRow
  => RowToList qRow qRL
  => ImplType ctx errs qRL qImpl
  => GqlSchema ctx errs (Record qImpl) qGql
  => GqlSchema ctx errs (Record s) sGql
  => { queries :: Record qImpl, subscriptions :: Record s }
  -> GraphQL ctx errs qGql
graphqlWithSubscriptions { queries, subscriptions } = mkGraphQLWithSubscriptions queries subscriptions

graphqlFull
  :: forall @queries @mutations qRow qRL mRow mRL ctx errs qImpl mImpl s qGql mGql sGql
   . RecordRow queries qRow
  => RowToList qRow qRL
  => ImplType ctx errs qRL qImpl
  => GqlSchema ctx errs (Record qImpl) qGql
  => RecordRow mutations mRow
  => RowToList mRow mRL
  => ImplType ctx errs mRL mImpl
  => GqlSchema ctx errs (Record mImpl) mGql
  => GqlSchema ctx errs (Record s) sGql
  => { queries :: Record qImpl, mutations :: Record mImpl, subscriptions :: Record s }
  -> GraphQL ctx errs qGql
graphqlFull { queries, mutations, subscriptions } = mkGraphQLFull queries mutations subscriptions

mkGraphQL
  :: forall ctx errs q qGql
   . GqlSchema ctx errs (Record q) qGql
  => Record q
  -> GraphQL ctx errs qGql
mkGraphQL = mkGraphQLOpts { introspection: true }

mkGraphQL'
  :: forall ctx errs q qGql
   . GqlSchema ctx errs (Record q) qGql
  => { introspection :: Boolean }
  -> Record q
  -> GraphQL ctx errs qGql
mkGraphQL' = mkGraphQLOpts

mkGraphQLOpts
  :: forall ctx errs q qGql
   . GqlSchema ctx errs (Record q) qGql
  => { introspection :: Boolean }
  -> Record q
  -> GraphQL ctx errs qGql
mkGraphQLOpts opts queries = do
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

mkGraphQLWithMutations
  :: forall ctx errs q m qGql mGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record m) mGql
  => Record q
  -> Record m
  -> GraphQL ctx errs qGql
mkGraphQLWithMutations queries mutations = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
  , mutation: Just (renameGqlType "Mutation" (toGqlType @ctx @errs (Proxy :: _ (Record m))))
  , subscription: Nothing
  , queryStep: renameStep "Query" (resolve @ctx @errs queries)
  , mutationStep: Just (renameStep "Mutation" (resolve @ctx @errs mutations))
  , subscriptionStep: Nothing
  }

mkGraphQLWithSubscriptions
  :: forall ctx errs q s qGql sGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record s) sGql
  => Record q
  -> Record s
  -> GraphQL ctx errs qGql
mkGraphQLWithSubscriptions queries subscriptions = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
  , mutation: Nothing
  , subscription: Just (renameGqlType "Subscription" (toGqlType @ctx @errs (Proxy :: _ (Record s))))
  , queryStep: renameStep "Query" (resolve @ctx @errs queries)
  , mutationStep: Nothing
  , subscriptionStep: Just (renameStep "Subscription" (resolve @ctx @errs subscriptions))
  }

mkGraphQLFull
  :: forall ctx errs q m s qGql mGql sGql
   . GqlSchema ctx errs (Record q) qGql
  => GqlSchema ctx errs (Record m) mGql
  => GqlSchema ctx errs (Record s) sGql
  => Record q
  -> Record m
  -> Record s
  -> GraphQL ctx errs qGql
mkGraphQLFull queries mutations subscriptions = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @ctx @errs (Proxy :: _ (Record q)))
  , mutation: Just (renameGqlType "Mutation" (toGqlType @ctx @errs (Proxy :: _ (Record m))))
  , subscription: Just (renameGqlType "Subscription" (toGqlType @ctx @errs (Proxy :: _ (Record s))))
  , queryStep: renameStep "Query" (resolve @ctx @errs queries)
  , mutationStep: Just (renameStep "Mutation" (resolve @ctx @errs mutations))
  , subscriptionStep: Just (renameStep "Subscription" (resolve @ctx @errs subscriptions))
  }

withMutations
  :: forall @m ctx errs mGql gql
   . GqlSchema ctx errs (Record m) mGql
  => GraphQL ctx errs gql
  -> Record m
  -> GraphQL ctx errs gql
withMutations schema mutations = injectIntrospection (stripIntrospection schema)
  { mutation = Just (renameGqlType "Mutation" (toGqlType @ctx @errs (Proxy :: _ (Record m))))
  , mutationStep = Just (renameStep "Mutation" (resolve @ctx @errs mutations))
  }

withSubscriptions
  :: forall @s ctx errs sGql gql
   . GqlSchema ctx errs (Record s) sGql
  => GraphQL ctx errs gql
  -> Record s
  -> GraphQL ctx errs gql
withSubscriptions schema subscriptions = injectIntrospection (stripIntrospection schema)
  { subscription = Just (renameGqlType "Subscription" (toGqlType @ctx @errs (Proxy :: _ (Record s))))
  , subscriptionStep = Just (renameStep "Subscription" (resolve @ctx @errs subscriptions))
  }

stripIntrospection :: forall ctx errs gql. GraphQL ctx errs gql -> GraphQL ctx errs gql
stripIntrospection schema = schema { queryStep = stripped }
  where
  stripped = case schema.queryStep of
    ObjectStep name fields -> ObjectStep name (Map.delete "__schema" (Map.delete "__type" fields))
    other -> other

executeQuery :: forall ctx errs schemaGql. GraphQL ctx errs schemaGql -> Array Selection -> Om ctx errs ResponseValue
executeQuery schema selections = executeStep [] selections schema.queryStep

type ParsedOperation =
  { operationType :: OperationType
  , selections :: Array Selection
  }

executeOperation :: forall ctx errs schemaGql. GraphQL ctx errs schemaGql -> ParsedOperation -> Om ctx errs ResponseValue
executeOperation = executeOperationWith []

executeOperationWith :: forall ctx errs schemaGql. Array (FieldWrapperFn ctx errs) -> GraphQL ctx errs schemaGql -> ParsedOperation -> Om ctx errs ResponseValue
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

withFederation :: forall ctx errs gql. EntityResolvers ctx errs -> GraphQL ctx errs gql -> GraphQL ctx errs gql
withFederation resolvers schema = injectIntrospection (stripIntrospection (injectFederation resolvers schema))
