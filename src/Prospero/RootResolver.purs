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
import Prospero.GqlQuery (Query, Mutation, Subscription)
import Prospero.Metadata (Described, Cost, MaxAge, Private)
import Prospero.Schema (class GqlSchema, toGqlType, resolve)
import Prospero.Step (Step(..))
import Prospero.Subscription (EventSource)
import Prospero.Types (GqlType(..))

import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)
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
  ImplType ctx errs (RL.Cons name (Query (Record args) result) tail) implRow

else instance
  ( ImplType ctx errs tail tailImpl
  , Row.Cons name (Om ctx errs ty) tailImpl implRow
  , Row.Lacks name tailImpl
  ) =>
  ImplType ctx errs (RL.Cons name (Query Unit ty) tail) implRow

-- Strip metadata wrappers from schema fields
else instance ImplType ctx errs (RL.Cons name inner tail) implRow => ImplType ctx errs (RL.Cons name (Described desc inner) tail) implRow
else instance ImplType ctx errs (RL.Cons name inner tail) implRow => ImplType ctx errs (RL.Cons name (Cost cost inner) tail) implRow
else instance ImplType ctx errs (RL.Cons name inner tail) implRow => ImplType ctx errs (RL.Cons name (MaxAge n unit inner) tail) implRow
else instance ImplType ctx errs (RL.Cons name inner tail) implRow => ImplType ctx errs (RL.Cons name (Private inner) tail) implRow

-- | Walks a schema RowList and partitions fields into query/mutation/subscription
-- | rows based on the Query/Mutation/Subscription wrapper, plus a
-- | combined implementation row.
class
  SplitSchema
    (ctx :: Type)
    (errs :: Row Type)
    (schemaRL :: RL.RowList Type)
    (implRow :: Row Type)
    (qRow :: Row Type)
    (mRow :: Row Type)
    (sRow :: Row Type)
  | ctx errs schemaRL -> implRow qRow mRow sRow

instance SplitSchema ctx errs RL.Nil () () () ()

-- Query with Record args
else instance
  ( SplitSchema ctx errs tail tailImpl tailQ tailM tailS
  , Row.Cons name (Record args -> Om ctx errs result) tailImpl implRow
  , Row.Cons name (Record args -> Om ctx errs result) tailQ qRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailQ
  ) =>
  SplitSchema ctx errs (RL.Cons name (Query (Record args) result) tail) implRow qRow tailM tailS

-- Query Unit
else instance
  ( SplitSchema ctx errs tail tailImpl tailQ tailM tailS
  , Row.Cons name (Om ctx errs ty) tailImpl implRow
  , Row.Cons name (Om ctx errs ty) tailQ qRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailQ
  ) =>
  SplitSchema ctx errs (RL.Cons name (Query Unit ty) tail) implRow qRow tailM tailS

-- Mutation with Record args
else instance
  ( SplitSchema ctx errs tail tailImpl tailQ tailM tailS
  , Row.Cons name (Record args -> Om ctx errs result) tailImpl implRow
  , Row.Cons name (Record args -> Om ctx errs result) tailM mRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailM
  ) =>
  SplitSchema ctx errs (RL.Cons name (Mutation (Record args) result) tail) implRow tailQ mRow tailS

-- Mutation Unit
else instance
  ( SplitSchema ctx errs tail tailImpl tailQ tailM tailS
  , Row.Cons name (Om ctx errs ty) tailImpl implRow
  , Row.Cons name (Om ctx errs ty) tailM mRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailM
  ) =>
  SplitSchema ctx errs (RL.Cons name (Mutation Unit ty) tail) implRow tailQ mRow tailS

-- Subscription
else instance
  ( SplitSchema ctx errs tail tailImpl tailQ tailM tailS
  , Row.Cons name (EventSource ty) tailImpl implRow
  , Row.Cons name (EventSource ty) tailS sRow
  , Row.Lacks name tailImpl
  , Row.Lacks name tailS
  ) =>
  SplitSchema ctx errs (RL.Cons name (Subscription ty) tail) implRow tailQ tailM sRow

-- Strip metadata wrappers from schema fields
else instance SplitSchema ctx errs (RL.Cons name inner tail) implRow qRow mRow sRow => SplitSchema ctx errs (RL.Cons name (Described desc inner) tail) implRow qRow mRow sRow
else instance SplitSchema ctx errs (RL.Cons name inner tail) implRow qRow mRow sRow => SplitSchema ctx errs (RL.Cons name (Cost cost inner) tail) implRow qRow mRow sRow
else instance SplitSchema ctx errs (RL.Cons name inner tail) implRow qRow mRow sRow => SplitSchema ctx errs (RL.Cons name (MaxAge n unit inner) tail) implRow qRow mRow sRow
else instance SplitSchema ctx errs (RL.Cons name inner tail) implRow qRow mRow sRow => SplitSchema ctx errs (RL.Cons name (Private inner) tail) implRow qRow mRow sRow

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
  :: forall @schema schemaRow schemaRL ctx errs implRow qRow mRow sRow qGql mGql sGql
   . RecordRow schema schemaRow
  => RowToList schemaRow schemaRL
  => SplitSchema ctx errs schemaRL implRow qRow mRow sRow
  => GqlSchema ctx errs (Record qRow) qGql
  => GqlSchema ctx errs (Record mRow) mGql
  => GqlSchema ctx errs (Record sRow) sGql
  => Record implRow
  -> GraphQL ctx errs qGql
graphql impl = injectIntrospection
  { query: renameGqlType "Query" qType
  , mutation: nonEmptyType "Mutation" mStep mType
  , subscription: nonEmptyType "Subscription" sStep sType
  , queryStep: renameStep "Query" qStep
  , mutationStep: nonEmptyStep "Mutation" mStep
  , subscriptionStep: nonEmptyStep "Subscription" sStep
  }
  where
  qType = toGqlType @ctx @errs (Proxy :: _ (Record qRow))
  qStep = resolve @ctx @errs (unsafeCoerce impl :: Record qRow)
  mType = toGqlType @ctx @errs (Proxy :: _ (Record mRow))
  mStep = resolve @ctx @errs (unsafeCoerce impl :: Record mRow)
  sType = toGqlType @ctx @errs (Proxy :: _ (Record sRow))
  sStep = resolve @ctx @errs (unsafeCoerce impl :: Record sRow)
  nonEmptyType name step ty = case step of
    ObjectStep _ fields | Map.isEmpty fields -> Nothing
    _ -> Just (renameGqlType name ty)
  nonEmptyStep name step = case step of
    ObjectStep _ fields | Map.isEmpty fields -> Nothing
    _ -> Just (renameStep name step)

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
