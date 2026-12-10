module Prospero.Http
  ( GraphQLRequest
  , decodeRequest
  , encodeResponse
  , executeRequest
  , executeRequestWith
  , query
  , queryWith
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Map as Map
import Foreign.Object as Object
import Data.Maybe (Maybe(..))
import Prospero.Execution (Selection)
import Prospero.GraphQLError as GE
import Prospero.GraphQLError (GraphQLResponse, mkError, mkErrorResponse, mkResponse, responseToResponseValue)
import Prospero.InputValue (InputValue(..))
import Prospero.Parser (parseOperation)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (GraphQL, executeOperationWith)
import Prospero.Wrapper (Wrapper(..), OverallWrapper, ValidationWrapper, ExecutionWrapper, FieldWrapper(..))
import Prospero.Resolver (class Resolver, recover)

type GraphQLRequest =
  { query :: String
  , operationName :: Maybe String
  , variables :: Maybe (Map.Map String InputValue)
  }

-- | Decode a GraphQL request from a ResponseValue (parsed JSON)
decodeRequest :: ResponseValue -> Either String GraphQLRequest
decodeRequest = case _ of
  ObjectValue m -> do
    query <- case Object.lookup "query" m of
      Just (StringValue s) -> Right s
      _ -> Left "Missing 'query' field"
    let
      operationName = case Object.lookup "operationName" m of
        Just (StringValue s) -> Just s
        _ -> Nothing
    let
      variables = case Object.lookup "variables" m of
        Just (ObjectValue vars) -> Just (Map.fromFoldable (Object.toUnfoldable (map responseToInput vars) :: Array _))
        _ -> Nothing
    Right { query, operationName, variables }
  _ -> Left "Expected object"

-- | Encode a GraphQL response to a ResponseValue (for JSON serialization)
encodeResponse :: GraphQLResponse -> ResponseValue
encodeResponse = responseToResponseValue

-- | Execute a GraphQL request against a schema, returning a structured response
executeRequest :: forall m gql. Resolver m => GraphQL m gql -> GraphQLRequest -> m GraphQLResponse
executeRequest = executeRequestWith []

-- | Execute a GraphQL request with wrappers applied
executeRequestWith
  :: forall m gql
   . Resolver m
  => Array (Wrapper m)
  -> GraphQL m gql
  -> GraphQLRequest
  -> m GraphQLResponse
executeRequestWith wrappers schema req = applyOverallWrappers overallWrappers inner req.query
  where
  vars = case req.variables of
    Nothing -> Map.empty
    Just v -> v

  overallWrappers = Array.mapMaybe extractOverall wrappers
  validationWrappers = Array.mapMaybe extractValidation wrappers
  executionWrappers = Array.mapMaybe extractExecution wrappers
  fieldWrapperFns = Array.mapMaybe extractField wrappers

  inner queryStr = case parseOperation queryStr vars of
    Left err -> pure (mkErrorResponse [ mkError err ])
    Right op -> do
      let validationErrors = applyValidationWrappers validationWrappers op.selections
      if not (Array.null validationErrors) then pure (mkErrorResponse validationErrors)
      else recover (executed op) \problem -> pure (mkErrorResponse [ mkError problem ])

  executed op = do
    let execute sels = executeOperationWith fieldWrapperFns schema (op { selections = sels })
    result <- applyExecutionWrappers executionWrappers execute op.selections
    pure (mkResponse result)

  extractOverall = case _ of
    WrapOverall f -> Just f
    _ -> Nothing
  extractValidation = case _ of
    WrapValidation f -> Just f
    _ -> Nothing
  extractExecution = case _ of
    WrapExecution f -> Just f
    _ -> Nothing
  extractField = case _ of
    WrapField (FieldWrapper f) -> Just f
    _ -> Nothing

applyOverallWrappers
  :: forall m
   . Array (OverallWrapper m)
  -> (String -> m GraphQLResponse)
  -> String
  -> m GraphQLResponse
applyOverallWrappers ws inner = Array.foldl (\acc w -> w acc) inner ws

applyValidationWrappers
  :: Array ValidationWrapper
  -> Array Selection
  -> Array GE.GraphQLError
applyValidationWrappers ws sels = Array.foldl (\acc w -> acc <> w (\_ -> []) sels) [] ws

applyExecutionWrappers
  :: forall m
   . Array (ExecutionWrapper m)
  -> (Array Selection -> m ResponseValue)
  -> Array Selection
  -> m ResponseValue
applyExecutionWrappers ws inner = Array.foldl (\acc w -> w acc) inner ws

-- | Execute a GraphQL query string against a schema
query :: forall m gql. Resolver m => GraphQL m gql -> String -> m GraphQLResponse
query schema queryStr = executeRequest schema
  { query: queryStr, operationName: Nothing, variables: Nothing }

-- | Execute a GraphQL query string with wrappers
queryWith :: forall m gql. Resolver m => Array (Wrapper m) -> GraphQL m gql -> String -> m GraphQLResponse
queryWith wrappers schema queryStr = executeRequestWith wrappers schema
  { query: queryStr, operationName: Nothing, variables: Nothing }

-- Convert ResponseValue back to InputValue for variable handling
responseToInput :: ResponseValue -> InputValue
responseToInput = case _ of
  StringValue s -> InputString s
  IntValue i -> InputInt i
  NumberValue n -> InputNumber n
  BooleanValue b -> InputBoolean b
  EnumValue s -> InputEnum s
  NullValue -> InputNull
  ListValue vs -> InputList (map responseToInput vs)
  ObjectValue m -> InputObject (Map.fromFoldable (Object.toUnfoldable (map responseToInput m) :: Array _))
