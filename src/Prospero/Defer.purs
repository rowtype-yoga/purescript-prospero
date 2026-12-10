module Prospero.Defer
  ( DeferPatch
  , DeferredResponse
  , executeWithDefer
  , encodeInitialResponse
  , encodePatchResponse
  ) where

import Prelude

import Prospero.Resolver (class Resolver)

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
import Prospero.RootResolver (GraphQL, executeOperation)

type DeferPatch m =
  { label :: Maybe String
  , path :: Array String
  , execute :: m GraphQLResponse
  }

type DeferredResponse m =
  { initial :: m GraphQLResponse
  , deferred :: Array (DeferPatch m)
  , hasDeferred :: Boolean
  }

executeWithDefer
  :: forall m gql
   . Resolver m
  => GraphQL m gql
  -> String
  -> Map.Map String InputValue
  -> DeferredResponse m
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
  :: forall m gql
   . Resolver m
  => GraphQL m gql
  -> DeferredFragment
  -> DeferPatch m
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
encodePatchResponse resp label path hasNext = ObjectValue $ Object.fromHomogeneous
  { incremental: ListValue [ patchEntry ]
  , hasNext: BooleanValue hasNext
  }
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
