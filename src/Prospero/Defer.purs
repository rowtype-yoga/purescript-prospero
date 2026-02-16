module Prospero.Defer
  ( DeferPatch
  , DeferredResponse
  , executeWithDefer
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prospero.Execution (executeStep)
import Prospero.GraphQLError (GraphQLResponse, mkResponse, mkErrorResponse, mkError)
import Prospero.InputValue (InputValue)
import Prospero.Parser (parseOperationWithDefer, DeferredFragment)
import Prospero.ResponseValue (ResponseValue)
import Prospero.RootResolver (Schema, executeOperation)
import Yoga.Om (Om)

type DeferPatch ctx errs =
  { label :: Maybe String
  , execute :: Om ctx errs GraphQLResponse
  }

type DeferredResponse ctx errs =
  { initial :: Om ctx errs GraphQLResponse
  , deferred :: Array (DeferPatch ctx errs)
  }

executeWithDefer
  :: forall ctx errs gql
   . Schema ctx errs gql
  -> String
  -> Map.Map String InputValue
  -> DeferredResponse ctx errs
executeWithDefer schema queryStr variables =
  case parseOperationWithDefer queryStr variables of
    Left err ->
      { initial: pure (mkErrorResponse [ mkError err ])
      , deferred: []
      }
    Right op ->
      { initial: do
          result <- executeOperation schema { operationType: op.operationType, selections: op.selections }
          pure (mkResponse result)
      , deferred: map (mkPatch schema) op.deferred
      }

mkPatch
  :: forall ctx errs gql
   . Schema ctx errs gql
  -> DeferredFragment
  -> DeferPatch ctx errs
mkPatch schema frag =
  { label: frag.label
  , execute: do
      result <- executeStep [] frag.selections schema.queryStep
      pure (mkResponse result)
  }
