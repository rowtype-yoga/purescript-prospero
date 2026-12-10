module Prospero.RootResolver where

import Prelude

import Prospero.Resolver (class Resolver)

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
import Prospero.GqlQuery (Query, Mutation, Subscription)
import Prospero.Schema (class GqlSchema, toGqlType, resolve)
import Prospero.Step (Step(..))
import Prospero.Subscription (EventSource)
import Prospero.Types (GqlType(..))

import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)

-- | Extracts the row from a Record type
class RecordRow (rec :: Type) (row :: Row Type) | rec -> row

instance RecordRow (Record row) row

-- | Derives the implementation row from a pure schema row in the resolver monad `m`.
-- | Plain fields get wrapped in `m`, function fields get their return type wrapped.
class ImplType (m :: Type -> Type) (schemaRL :: RL.RowList Type) (implRow :: Row Type) | m schemaRL -> implRow

instance ImplType m RL.Nil ()

else instance
  ( ImplType m tail tailImpl
  , Row.Cons name (Record args -> m result) tailImpl implRow
  , Row.Lacks name tailImpl
  ) =>
  ImplType m (RL.Cons name (Query (Record args) result) tail) implRow

else instance
  ( ImplType m tail tailImpl
  , Row.Cons name (m ty) tailImpl implRow
  , Row.Lacks name tailImpl
  ) =>
  ImplType m (RL.Cons name (Query Unit ty) tail) implRow

-- | Walks a schema RowList and partitions fields into query/mutation/subscription
-- | rows based on the Query/Mutation/Subscription wrapper, plus a
-- | combined implementation row.
class
  SplitSchema
    (m :: Type -> Type)
    (schemaRL :: RL.RowList Type)
    (implRow :: Row Type)
    (qRow :: Row Type)
    (mRow :: Row Type)
    (sRow :: Row Type)
  | m schemaRL -> implRow qRow mRow sRow

instance SplitSchema m RL.Nil () () () ()

-- Query with Record args
else instance
  ( SplitSchema m tail tailImpl tailQ tailM tailS
  , Row.Cons name (Record args -> m result) tailImpl implRow
  , Row.Cons name (Record args -> m result) tailQ qRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailQ
  ) =>
  SplitSchema m (RL.Cons name (Query (Record args) result) tail) implRow qRow tailM tailS

-- Query Unit
else instance
  ( SplitSchema m tail tailImpl tailQ tailM tailS
  , Row.Cons name (m ty) tailImpl implRow
  , Row.Cons name (m ty) tailQ qRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailQ
  ) =>
  SplitSchema m (RL.Cons name (Query Unit ty) tail) implRow qRow tailM tailS

-- Mutation with Record args
else instance
  ( SplitSchema m tail tailImpl tailQ tailM tailS
  , Row.Cons name (Record args -> m result) tailImpl implRow
  , Row.Cons name (Record args -> m result) tailM mRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailM
  ) =>
  SplitSchema m (RL.Cons name (Mutation (Record args) result) tail) implRow tailQ mRow tailS

-- Mutation Unit
else instance
  ( SplitSchema m tail tailImpl tailQ tailM tailS
  , Row.Cons name (m ty) tailImpl implRow
  , Row.Cons name (m ty) tailM mRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailM
  ) =>
  SplitSchema m (RL.Cons name (Mutation Unit ty) tail) implRow tailQ mRow tailS

-- Subscription
else instance
  ( SplitSchema m tail tailImpl tailQ tailM tailS
  , Row.Cons name (EventSource ty) tailImpl implRow
  , Row.Cons name (EventSource ty) tailS sRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailS
  ) =>
  SplitSchema m (RL.Cons name (Subscription ty) tail) implRow tailQ tailM sRow

type GraphQL :: (Type -> Type) -> Type -> Type
type GraphQL m schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step m
  , mutationStep :: Maybe (Step m)
  , subscriptionStep :: Maybe (Step m)
  }

graphql
  :: forall @schema schemaRow schemaRL m implRow qRow mRow sRow qGql mGql sGql
   . RecordRow schema schemaRow
  => RowToList schemaRow schemaRL
  => SplitSchema m schemaRL implRow qRow mRow sRow
  => GqlSchema m (Record qRow) qGql
  => GqlSchema m (Record mRow) mGql
  => GqlSchema m (Record sRow) sGql
  => Record implRow
  -> GraphQL m qGql
graphql impl = injectIntrospection
  { query: renameGqlType "Query" qType
  , mutation: nonEmptyType "Mutation" mStep mType
  , subscription: nonEmptyType "Subscription" sStep sType
  , queryStep: renameStep "Query" qStep
  , mutationStep: nonEmptyStep "Mutation" mStep
  , subscriptionStep: nonEmptyStep "Subscription" sStep
  }
  where
  qType = toGqlType @m (Proxy :: _ (Record qRow))
  qStep = resolve @m (unsafeCoerce impl :: Record qRow)
  mType = toGqlType @m (Proxy :: _ (Record mRow))
  mStep = resolve @m (unsafeCoerce impl :: Record mRow)
  sType = toGqlType @m (Proxy :: _ (Record sRow))
  sStep = resolve @m (unsafeCoerce impl :: Record sRow)
  nonEmptyType name step ty = case step of
    ObjectStep _ fields | Map.isEmpty fields -> Nothing
    _ -> Just (renameGqlType name ty)
  nonEmptyStep name step = case step of
    ObjectStep _ fields | Map.isEmpty fields -> Nothing
    _ -> Just (renameStep name step)

mkGraphQL
  :: forall m q qGql
   . GqlSchema m (Record q) qGql
  => Record q
  -> GraphQL m qGql
mkGraphQL = mkGraphQLOpts { introspection: true }

mkGraphQL'
  :: forall m q qGql
   . GqlSchema m (Record q) qGql
  => { introspection :: Boolean }
  -> Record q
  -> GraphQL m qGql
mkGraphQL' = mkGraphQLOpts

mkGraphQLOpts
  :: forall m q qGql
   . GqlSchema m (Record q) qGql
  => { introspection :: Boolean }
  -> Record q
  -> GraphQL m qGql
mkGraphQLOpts opts queries = do
  let
    base =
      { query: renameGqlType "Query" (toGqlType @m (Proxy :: _ (Record q)))
      , mutation: Nothing
      , subscription: Nothing
      , queryStep: renameStep "Query" (resolve @m queries)
      , mutationStep: Nothing
      , subscriptionStep: Nothing
      }
  if opts.introspection then injectIntrospection base else base

mkGraphQLWithMutations
  :: forall m q mutationRow qGql mGql
   . GqlSchema m (Record q) qGql
  => GqlSchema m (Record mutationRow) mGql
  => Record q
  -> Record mutationRow
  -> GraphQL m qGql
mkGraphQLWithMutations queries mutations = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @m (Proxy :: _ (Record q)))
  , mutation: Just (renameGqlType "Mutation" (toGqlType @m (Proxy :: _ (Record mutationRow))))
  , subscription: Nothing
  , queryStep: renameStep "Query" (resolve @m queries)
  , mutationStep: Just (renameStep "Mutation" (resolve @m mutations))
  , subscriptionStep: Nothing
  }

mkGraphQLWithSubscriptions
  :: forall m q s qGql sGql
   . GqlSchema m (Record q) qGql
  => GqlSchema m (Record s) sGql
  => Record q
  -> Record s
  -> GraphQL m qGql
mkGraphQLWithSubscriptions queries subscriptions = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @m (Proxy :: _ (Record q)))
  , mutation: Nothing
  , subscription: Just (renameGqlType "Subscription" (toGqlType @m (Proxy :: _ (Record s))))
  , queryStep: renameStep "Query" (resolve @m queries)
  , mutationStep: Nothing
  , subscriptionStep: Just (renameStep "Subscription" (resolve @m subscriptions))
  }

mkGraphQLFull
  :: forall m q mutationRow s qGql mGql sGql
   . GqlSchema m (Record q) qGql
  => GqlSchema m (Record mutationRow) mGql
  => GqlSchema m (Record s) sGql
  => Record q
  -> Record mutationRow
  -> Record s
  -> GraphQL m qGql
mkGraphQLFull queries mutations subscriptions = injectIntrospection
  { query: renameGqlType "Query" (toGqlType @m (Proxy :: _ (Record q)))
  , mutation: Just (renameGqlType "Mutation" (toGqlType @m (Proxy :: _ (Record mutationRow))))
  , subscription: Just (renameGqlType "Subscription" (toGqlType @m (Proxy :: _ (Record s))))
  , queryStep: renameStep "Query" (resolve @m queries)
  , mutationStep: Just (renameStep "Mutation" (resolve @m mutations))
  , subscriptionStep: Just (renameStep "Subscription" (resolve @m subscriptions))
  }

withMutations
  :: forall @mutationRow m mGql gql
   . GqlSchema m (Record mutationRow) mGql
  => GraphQL m gql
  -> Record mutationRow
  -> GraphQL m gql
withMutations schema mutations = injectIntrospection (stripIntrospection schema)
  { mutation = Just (renameGqlType "Mutation" (toGqlType @m (Proxy :: _ (Record mutationRow))))
  , mutationStep = Just (renameStep "Mutation" (resolve @m mutations))
  }

withSubscriptions
  :: forall @s m sGql gql
   . GqlSchema m (Record s) sGql
  => GraphQL m gql
  -> Record s
  -> GraphQL m gql
withSubscriptions schema subscriptions = injectIntrospection (stripIntrospection schema)
  { subscription = Just (renameGqlType "Subscription" (toGqlType @m (Proxy :: _ (Record s))))
  , subscriptionStep = Just (renameStep "Subscription" (resolve @m subscriptions))
  }

stripIntrospection :: forall m gql. GraphQL m gql -> GraphQL m gql
stripIntrospection schema = schema { queryStep = stripped }
  where
  stripped = case schema.queryStep of
    ObjectStep name fields -> ObjectStep name (Map.delete "__schema" (Map.delete "__type" fields))
    other -> other

executeQuery :: forall m schemaGql. Resolver m => GraphQL m schemaGql -> Array Selection -> m ResponseValue
executeQuery schema selections = executeStep [] selections schema.queryStep

type ParsedOperation =
  { operationType :: OperationType
  , selections :: Array Selection
  }

executeOperation :: forall m schemaGql. Resolver m => GraphQL m schemaGql -> ParsedOperation -> m ResponseValue
executeOperation = executeOperationWith []

executeOperationWith :: forall m schemaGql. Resolver m => Array (FieldWrapperFn m) -> GraphQL m schemaGql -> ParsedOperation -> m ResponseValue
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

renameStep :: forall m. String -> Step m -> Step m
renameStep name = case _ of
  ObjectStep _ fields -> ObjectStep name fields
  s -> s

withFederation :: forall m gql. EntityResolvers m -> GraphQL m gql -> GraphQL m gql
withFederation resolvers schema = injectIntrospection (stripIntrospection (injectFederation resolvers schema))
