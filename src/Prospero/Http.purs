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
import Data.Variant (Variant, on)
import Data.Variant.Internal (VariantRep(..))
import Control.Monad.Except (runExcept)
import Data.Number.Format (toString) as Number
import Foreign (Foreign, readBoolean, readNumber, readString)
import Unsafe.Coerce (unsafeCoerce)
import Effect.Exception (Error, message) as Exn
import Type.Proxy (Proxy(..))
import Yoga.Om (Om, handleErrors')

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
executeRequest :: forall ctx errs gql. GraphQL ctx errs gql -> GraphQLRequest -> Om ctx errs GraphQLResponse
executeRequest = executeRequestWith []

-- | Execute a GraphQL request with wrappers applied
executeRequestWith
  :: forall ctx errs gql
   . Array (Wrapper ctx errs)
  -> GraphQL ctx errs gql
  -> GraphQLRequest
  -> Om ctx errs GraphQLResponse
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
      else handleErrors' (\err -> pure (mkErrorResponse [ mkError (variantMessage err) ])) do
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
  :: forall ctx errs
   . Array (OverallWrapper ctx errs)
  -> (String -> Om ctx errs GraphQLResponse)
  -> String
  -> Om ctx errs GraphQLResponse
applyOverallWrappers ws inner = Array.foldl (\acc w -> w acc) inner ws

applyValidationWrappers
  :: Array ValidationWrapper
  -> Array Selection
  -> Array GE.GraphQLError
applyValidationWrappers ws sels = Array.foldl (\acc w -> acc <> w (\_ -> []) sels) [] ws

applyExecutionWrappers
  :: forall ctx errs
   . Array (ExecutionWrapper ctx errs)
  -> (Array Selection -> Om ctx errs ResponseValue)
  -> Array Selection
  -> Om ctx errs ResponseValue
applyExecutionWrappers ws inner = Array.foldl (\acc w -> w acc) inner ws

-- | Execute a GraphQL query string against a schema
query :: forall ctx errs gql. GraphQL ctx errs gql -> String -> Om ctx errs GraphQLResponse
query schema queryStr = executeRequest schema
  { query: queryStr, operationName: Nothing, variables: Nothing }

-- | Execute a GraphQL query string with wrappers
queryWith :: forall ctx errs gql. Array (Wrapper ctx errs) -> GraphQL ctx errs gql -> String -> Om ctx errs GraphQLResponse
queryWith wrappers schema queryStr = executeRequestWith wrappers schema
  { query: queryStr, operationName: Nothing, variables: Nothing }

variantMessage :: forall r. Variant (exception :: Exn.Error | r) -> String
variantMessage = on (Proxy :: _ "exception") Exn.message payloadText

-- | JavaScript's `String(error.value)` for the payloads errors carry: a string as it is, a number or
-- | boolean as JavaScript writes it, and anything else as an object.
payloadText :: forall r. Variant r -> String
payloadText variant = case unsafeCoerce variant :: VariantRep Foreign of
  VariantRep { value } -> case runExcept (readString value), runExcept (readNumber value), runExcept (readBoolean value) of
    Right text, _, _ -> text
    _, Right number, _ -> Number.toString number
    _, _, Right boolean -> show boolean
    _, _, _ -> "[object Object]"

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
