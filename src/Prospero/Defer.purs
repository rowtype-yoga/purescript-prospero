module Prospero.Defer
  ( DeferPatch
  , DeferredResponse
  , executeWithDefer
  , encodeInitialResponse
  , encodePatchResponse
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Either (Either(..))
import Foreign.Object as Object
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\))
import Prospero.Execution (executeStep)
import Prospero.GraphQLError (GraphQLResponse, mkResponse, mkErrorResponse, mkError, responseToResponseValue)
import Prospero.InputValue (InputValue)
import Prospero.Parser (parseOperationWithDefer, DeferredFragment)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema, executeOperation)
import Yoga.Om (Om)

type DeferPatch ctx errs =
  { label :: Maybe String
  , path :: Array String
  , execute :: Om ctx errs GraphQLResponse
  }

type DeferredResponse ctx errs =
  { initial :: Om ctx errs GraphQLResponse
  , deferred :: Array (DeferPatch ctx errs)
  , hasDeferred :: Boolean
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
      , hasDeferred: false
      }
    Right op ->
      { initial: do
          result <- executeOperation schema { operationType: op.operationType, selections: op.selections }
          pure (mkResponse result)
      , deferred: map (mkPatch schema) op.deferred
      , hasDeferred: not (Array.null op.deferred)
      }

mkPatch
  :: forall ctx errs gql
   . Schema ctx errs gql
  -> DeferredFragment
  -> DeferPatch ctx errs
mkPatch schema frag =
  { label: frag.label
  , path: []
  , execute: do
      result <- executeStep [] frag.selections schema.queryStep
      pure (mkResponse result)
  }

encodeInitialResponse :: GraphQLResponse -> Boolean -> ResponseValue
encodeInitialResponse resp hasDeferred = do
  let base = responseToResponseValue resp
  case base of
    ObjectValue m -> ObjectValue (Object.insert "hasNext" (BooleanValue hasDeferred) m)
    other -> other

encodePatchResponse :: GraphQLResponse -> Maybe String -> Array String -> Boolean -> ResponseValue
encodePatchResponse resp label path hasNext = ObjectValue
  ( Object.fromFoldable
      [ "incremental" /\ ListValue [ patchEntry ]
      , "hasNext" /\ BooleanValue hasNext
      ]
  )
  where
  patchEntry = ObjectValue
    ( Object.fromFoldable
        ( [ "data" /\ resp."data"
          , "path" /\ ListValue (map StringValue path)
          ]
            <> labelField
        )
    )
  labelField = case label of
    Just l -> [ "label" /\ StringValue l ]
    Nothing -> []
