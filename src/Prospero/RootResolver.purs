module Prospero.RootResolver where

import Prelude

import Data.Maybe (Maybe(..))
import Prospero.Execution (Selection, executeStep)
import Prospero.ResponseValue (ResponseValue)
import Prospero.Schema (class GqlSchema, toGqlType, resolve)
import Prospero.Step (Step)
import Prospero.Types (GqlType)
import Type.Proxy (Proxy(..))
import Yoga.Om (Om)

type Schema ctx errs =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step ctx errs
  , mutationStep :: Maybe (Step ctx errs)
  , subscriptionStep :: Maybe (Step ctx errs)
  }

mkSchema :: forall ctx errs q. GqlSchema ctx errs (Record q) => Record q -> Schema ctx errs
mkSchema queries =
  { query: toGqlType @ctx @errs (Proxy :: _ (Record q))
  , mutation: Nothing
  , subscription: Nothing
  , queryStep: resolve @ctx @errs queries
  , mutationStep: Nothing
  , subscriptionStep: Nothing
  }

mkSchemaWithMutations
  :: forall ctx errs q m
   . GqlSchema ctx errs (Record q)
  => GqlSchema ctx errs (Record m)
  => Record q
  -> Record m
  -> Schema ctx errs
mkSchemaWithMutations queries mutations =
  { query: toGqlType @ctx @errs (Proxy :: _ (Record q))
  , mutation: Just (toGqlType @ctx @errs (Proxy :: _ (Record m)))
  , subscription: Nothing
  , queryStep: resolve @ctx @errs queries
  , mutationStep: Just (resolve @ctx @errs mutations)
  , subscriptionStep: Nothing
  }

executeQuery :: forall ctx errs. Schema ctx errs -> Array Selection -> Om ctx errs ResponseValue
executeQuery schema selections = executeStep selections schema.queryStep
