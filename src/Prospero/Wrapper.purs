module Prospero.Wrapper
  ( Wrapper(..)
  , OverallWrapper
  , ParsingWrapper
  , ValidationWrapper
  , ExecutionWrapper
  , FieldWrapper(..)
  , IntrospectionWrapper
  , wrapOverall
  , wrapParsing
  , wrapValidation
  , wrapExecution
  , wrapField
  , wrapIntrospection
  , maxDepth
  , maxFields
  , maxCost
  , maxCostFor
  , validateLimits
  , validateLimitsFor
  , timeout
  , logSlowFields
  ) where

import Prelude

import Data.DateTime.Instant (unInstant)
import Data.Either (Either)
import Data.Int as Int
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Effect.Class (class MonadEffect, liftEffect)
import Effect.Console as Console
import Effect.Now as Now
import Data.Maybe (Maybe(..))
import Prospero.Execution (Selection)
import Prospero.GraphQLError (GraphQLError, GraphQLResponse, mkError, mkErrorResponse)
import Prospero.Types (GqlType)
import Prospero.ResponseValue (ResponseValue)
import Prospero.Validation (measureDepth, countFields, analyzeSelections)
import Yoga.Om (Om, delay, race)

-- | Overall wrapper: wraps the entire query processing pipeline
type OverallWrapper m =
  (String -> m GraphQLResponse) -> String -> m GraphQLResponse

-- | Parsing wrapper: wraps query parsing
type ParsingWrapper =
  (String -> Either String (Array Selection)) -> String -> Either String (Array Selection)

-- | Validation wrapper: wraps query validation
type ValidationWrapper =
  (Array Selection -> Array GraphQLError) -> Array Selection -> Array GraphQLError

-- | Execution wrapper: wraps query execution
type ExecutionWrapper m =
  (Array Selection -> m ResponseValue) -> Array Selection -> m ResponseValue

-- | Field wrapper: wraps individual field resolution
data FieldWrapper m = FieldWrapper
  (String -> String -> m ResponseValue -> m ResponseValue)

-- | Introspection wrapper: wraps introspection queries
type IntrospectionWrapper m =
  (Array Selection -> m ResponseValue) -> Array Selection -> m ResponseValue

-- | A collection of wrappers that can be applied to a schema
data Wrapper m
  = WrapOverall (OverallWrapper m)
  | WrapParsing ParsingWrapper
  | WrapValidation ValidationWrapper
  | WrapExecution (ExecutionWrapper m)
  | WrapField (FieldWrapper m)
  | WrapIntrospection (IntrospectionWrapper m)

wrapOverall :: forall m. OverallWrapper m -> Wrapper m
wrapOverall = WrapOverall

wrapParsing :: forall m. ParsingWrapper -> Wrapper m
wrapParsing = WrapParsing

wrapValidation :: forall m. ValidationWrapper -> Wrapper m
wrapValidation = WrapValidation

wrapExecution :: forall m. ExecutionWrapper m -> Wrapper m
wrapExecution = WrapExecution

wrapField :: forall m. FieldWrapper m -> Wrapper m
wrapField = WrapField

wrapIntrospection :: forall m. IntrospectionWrapper m -> Wrapper m
wrapIntrospection = WrapIntrospection

-- | Pre-built wrapper: reject queries deeper than maxDepth
maxDepth :: forall m. Int -> Wrapper m
maxDepth limit = WrapValidation \inner selections -> do
  let depth = measureDepth selections
  if depth > limit then [ mkError ("Query depth " <> show depth <> " exceeds maximum " <> show limit) ]
  else inner selections

-- | Pre-built wrapper: reject queries with more than maxFields total fields
maxFields :: forall m. Int -> Wrapper m
maxFields limit = WrapValidation \inner selections -> do
  let count = countFields selections
  if count > limit then [ mkError ("Field count " <> show count <> " exceeds maximum " <> show limit) ]
  else inner selections

-- | Pre-built wrapper: apply a timeout to execution (in milliseconds)
timeout :: forall ctx errs. Int -> Wrapper (Om ctx errs)
timeout ms = WrapOverall \inner queryStr ->
  race
    [ inner queryStr
    , do
        delay (Milliseconds (Int.toNumber ms))
        pure (mkErrorResponse [ mkError ("Query timed out after " <> show ms <> "ms") ])
    ]

-- | Pre-built wrapper: log fields that take longer than a threshold (in milliseconds)
logSlowFields :: forall m. MonadEffect m => Int -> Wrapper m
logSlowFields thresholdMs = WrapField
  ( FieldWrapper \typeName fieldName action -> do
      start <- Now.now # liftEffect
      result <- action
      end <- Now.now # liftEffect
      let elapsed = un Milliseconds (unInstant end) - un Milliseconds (unInstant start)
      when (elapsed >= Int.toNumber thresholdMs) do
        liftEffect $ Console.warn ("Slow field: " <> typeName <> "." <> fieldName <> " took " <> show elapsed <> "ms")
      pure result
  )

-- | Pre-built wrapper: reject queries exceeding a cost budget
maxCost :: forall m. GqlType -> Int -> Wrapper m
maxCost schemaType limit = WrapValidation \inner selections -> do
  let metrics = analyzeSelections schemaType selections
  if metrics.cost > limit then [ mkError ("Query cost " <> show metrics.cost <> " exceeds maximum " <> show limit) ]
  else inner selections

maxCostFor :: forall m gql. { query :: GqlType | gql } -> Int -> Wrapper m
maxCostFor schema = maxCost schema.query

-- | Pre-built wrapper: check depth, field count, and cost in a single pass
validateLimits
  :: forall m
   . GqlType
  -> { maxDepth :: Maybe Int, maxFields :: Maybe Int, maxCost :: Maybe Int }
  -> Wrapper m
validateLimits schemaType limits = WrapValidation \inner selections -> do
  let metrics = analyzeSelections schemaType selections
  let
    depthErrors = case limits.maxDepth of
      Just limit | metrics.depth > limit ->
        [ mkError ("Query depth " <> show metrics.depth <> " exceeds maximum " <> show limit) ]
      _ -> []
  let
    fieldErrors = case limits.maxFields of
      Just limit | metrics.fieldCount > limit ->
        [ mkError ("Field count " <> show metrics.fieldCount <> " exceeds maximum " <> show limit) ]
      _ -> []
  let
    costErrors = case limits.maxCost of
      Just limit | metrics.cost > limit ->
        [ mkError ("Query cost " <> show metrics.cost <> " exceeds maximum " <> show limit) ]
      _ -> []
  depthErrors <> fieldErrors <> costErrors <> inner selections

validateLimitsFor :: forall m gql. { query :: GqlType | gql } -> { maxDepth :: Maybe Int, maxFields :: Maybe Int, maxCost :: Maybe Int } -> Wrapper m
validateLimitsFor schema = validateLimits schema.query
