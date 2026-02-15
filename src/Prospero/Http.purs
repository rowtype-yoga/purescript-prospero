module Prospero.Http
  ( GraphQLRequest
  , decodeRequest
  , encodeResponse
  , executeRequest
  , query
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\))
import Prospero.Execution (Selection)
import Prospero.GraphQLError (GraphQLError, GraphQLResponse, mkError, mkErrorResponse, mkResponse, mkResponseWithErrors, responseToResponseValue)
import Prospero.InputValue (InputValue(..))
import Prospero.Parser (parseOperation)
import Prospero.Parser.AST (OperationType(..))
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema, executeOperation)
import Yoga.Om (Om)

type GraphQLRequest =
  { query :: String
  , operationName :: Maybe String
  , variables :: Maybe (Map.Map String InputValue)
  }

-- | Decode a GraphQL request from a ResponseValue (parsed JSON)
decodeRequest :: ResponseValue -> Either String GraphQLRequest
decodeRequest = case _ of
  ObjectValue m -> do
    query <- case Map.lookup "query" m of
      Just (StringValue s) -> Right s
      _ -> Left "Missing 'query' field"
    let
      operationName = case Map.lookup "operationName" m of
        Just (StringValue s) -> Just s
        _ -> Nothing
    let
      variables = case Map.lookup "variables" m of
        Just (ObjectValue vars) -> Just (map responseToInput vars)
        _ -> Nothing
    Right { query, operationName, variables }
  _ -> Left "Expected object"

-- | Encode a GraphQL response to a ResponseValue (for JSON serialization)
encodeResponse :: GraphQLResponse -> ResponseValue
encodeResponse = responseToResponseValue

-- | Execute a GraphQL request against a schema, returning a structured response
executeRequest :: forall ctx errs gql. Schema ctx errs gql -> GraphQLRequest -> Om ctx errs GraphQLResponse
executeRequest schema req = do
  let
    vars = case req.variables of
      Nothing -> Map.empty
      Just v -> v
  case parseOperation req.query vars of
    Left err -> pure (mkErrorResponse [ mkError err ])
    Right op -> do
      result <- executeOperation schema op
      pure (mkResponse result)

-- | Execute a GraphQL query string against a schema
query :: forall ctx errs gql. Schema ctx errs gql -> String -> Om ctx errs GraphQLResponse
query schema queryStr = executeRequest schema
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
  ObjectValue m -> InputObject (map responseToInput m)
