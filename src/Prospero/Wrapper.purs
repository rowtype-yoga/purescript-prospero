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
import Effect.Class (liftEffect)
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
type OverallWrapper ctx errs =
  (String -> Om ctx errs GraphQLResponse) -> String -> Om ctx errs GraphQLResponse

-- | Parsing wrapper: wraps query parsing
type ParsingWrapper =
  (String -> Either String (Array Selection)) -> String -> Either String (Array Selection)

-- | Validation wrapper: wraps query validation
type ValidationWrapper =
  (Array Selection -> Array GraphQLError) -> Array Selection -> Array GraphQLError

-- | Execution wrapper: wraps query execution
type ExecutionWrapper ctx errs =
  (Array Selection -> Om ctx errs ResponseValue) -> Array Selection -> Om ctx errs ResponseValue

-- | Field wrapper: wraps individual field resolution
data FieldWrapper ctx errs = FieldWrapper
  (String -> String -> Om ctx errs ResponseValue -> Om ctx errs ResponseValue)

-- | Introspection wrapper: wraps introspection queries
type IntrospectionWrapper ctx errs =
  (Array Selection -> Om ctx errs ResponseValue) -> Array Selection -> Om ctx errs ResponseValue

-- | A collection of wrappers that can be applied to a schema
data Wrapper ctx errs
  = WrapOverall (OverallWrapper ctx errs)
  | WrapParsing ParsingWrapper
  | WrapValidation ValidationWrapper
  | WrapExecution (ExecutionWrapper ctx errs)
  | WrapField (FieldWrapper ctx errs)
  | WrapIntrospection (IntrospectionWrapper ctx errs)

wrapOverall :: forall ctx errs. OverallWrapper ctx errs -> Wrapper ctx errs
wrapOverall = WrapOverall

wrapParsing :: forall ctx errs. ParsingWrapper -> Wrapper ctx errs
wrapParsing = WrapParsing

wrapValidation :: forall ctx errs. ValidationWrapper -> Wrapper ctx errs
wrapValidation = WrapValidation

wrapExecution :: forall ctx errs. ExecutionWrapper ctx errs -> Wrapper ctx errs
wrapExecution = WrapExecution

wrapField :: forall ctx errs. FieldWrapper ctx errs -> Wrapper ctx errs
wrapField = WrapField

wrapIntrospection :: forall ctx errs. IntrospectionWrapper ctx errs -> Wrapper ctx errs
wrapIntrospection = WrapIntrospection

-- | Pre-built wrapper: reject queries deeper than maxDepth
maxDepth :: forall ctx errs. Int -> Wrapper ctx errs
maxDepth limit = WrapValidation \inner selections -> do
  let depth = measureDepth selections
  if depth > limit then [ mkError ("Query depth " <> show depth <> " exceeds maximum " <> show limit) ]
  else inner selections

-- | Pre-built wrapper: reject queries with more than maxFields total fields
maxFields :: forall ctx errs. Int -> Wrapper ctx errs
maxFields limit = WrapValidation \inner selections -> do
  let count = countFields selections
  if count > limit then [ mkError ("Field count " <> show count <> " exceeds maximum " <> show limit) ]
  else inner selections

-- | Pre-built wrapper: apply a timeout to execution (in milliseconds)
timeout :: forall ctx errs. Int -> Wrapper ctx errs
timeout ms = WrapOverall \inner queryStr ->
  race
    [ inner queryStr
    , do
        delay (Milliseconds (Int.toNumber ms))
        pure (mkErrorResponse [ mkError ("Query timed out after " <> show ms <> "ms") ])
    ]

-- | Pre-built wrapper: log fields that take longer than a threshold (in milliseconds)
logSlowFields :: forall ctx errs. Int -> Wrapper ctx errs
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
maxCost :: forall ctx errs. GqlType -> Int -> Wrapper ctx errs
maxCost schemaType limit = WrapValidation \inner selections -> do
  let metrics = analyzeSelections schemaType selections
  if metrics.cost > limit then [ mkError ("Query cost " <> show metrics.cost <> " exceeds maximum " <> show limit) ]
  else inner selections

maxCostFor :: forall ctx errs gql. { query :: GqlType | gql } -> Int -> Wrapper ctx errs
maxCostFor schema = maxCost schema.query

-- | Pre-built wrapper: check depth, field count, and cost in a single pass
validateLimits
  :: forall ctx errs
   . GqlType
  -> { maxDepth :: Maybe Int, maxFields :: Maybe Int, maxCost :: Maybe Int }
  -> Wrapper ctx errs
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

validateLimitsFor :: forall ctx errs gql. { query :: GqlType | gql } -> { maxDepth :: Maybe Int, maxFields :: Maybe Int, maxCost :: Maybe Int } -> Wrapper ctx errs
validateLimitsFor schema = validateLimits schema.query
