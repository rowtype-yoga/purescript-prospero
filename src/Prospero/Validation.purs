module Prospero.Validation
  ( validate
  , validateDepth
  , validateFieldCount
  , validateComplexity
  , ValidationError(..)
  , ValidationRule
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prospero.Execution (Selection(..))
import Prospero.GraphQLError (GraphQLError, mkError)
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T

data ValidationError
  = FieldNotFound String String
  | InvalidArgument String String
  | DepthExceeded Int Int
  | FieldCountExceeded Int Int
  | ComplexityExceeded Int Int

derive instance Eq ValidationError

instance Show ValidationError where
  show = case _ of
    FieldNotFound typeName fieldName -> "Field '" <> fieldName <> "' not found on type '" <> typeName <> "'"
    InvalidArgument fieldName argName -> "Invalid argument '" <> argName <> "' on field '" <> fieldName <> "'"
    DepthExceeded actual limit -> "Query depth " <> show actual <> " exceeds maximum " <> show limit
    FieldCountExceeded actual limit -> "Field count " <> show actual <> " exceeds maximum " <> show limit
    ComplexityExceeded actual limit -> "Query complexity " <> show actual <> " exceeds maximum " <> show limit

toGraphQLError :: ValidationError -> GraphQLError
toGraphQLError err = mkError (show err)

type ValidationRule = Array Selection -> GqlType -> Array ValidationError

-- | Run all validation rules, returning GraphQL errors
validate :: Array ValidationRule -> Array Selection -> GqlType -> Array GraphQLError
validate rules selections schemaType = do
  let errors = Array.concatMap (\rule -> rule selections schemaType) rules
  map toGraphQLError errors

-- | Validate that query depth does not exceed a maximum
validateDepth :: Int -> ValidationRule
validateDepth maxDepth selections _ =
  let
    depth = measureDepth selections
  in
    if depth > maxDepth then [ DepthExceeded depth maxDepth ]
    else []

measureDepth :: Array Selection -> Int
measureDepth selections
  | Array.null selections = 0
  | otherwise = 1 + maxChildDepth
      where
      maxChildDepth = Array.foldl max 0 (map childDepth selections)
      childDepth = case _ of
        Field _ subs -> measureDepth subs
        FieldWithArgs _ _ subs -> measureDepth subs

-- | Validate total number of fields does not exceed a maximum
validateFieldCount :: Int -> ValidationRule
validateFieldCount maxFields selections _ =
  let
    count = countFields selections
  in
    if count > maxFields then [ FieldCountExceeded count maxFields ]
    else []

countFields :: Array Selection -> Int
countFields = Array.foldl (\acc sel -> acc + countSel sel) 0
  where
  countSel = case _ of
    Field _ subs -> 1 + countFields subs
    FieldWithArgs _ _ subs -> 1 + countFields subs

-- | Validate query complexity with a simple cost model (each field = 1, each list multiplier = 10)
validateComplexity :: Int -> ValidationRule
validateComplexity maxComplexity selections schemaType =
  let
    cost = estimateCost schemaType selections
  in
    if cost > maxComplexity then [ ComplexityExceeded cost maxComplexity ]
    else []

estimateCost :: GqlType -> Array Selection -> Int
estimateCost schemaType selections = Array.foldl (\acc sel -> acc + selCost sel) 0 selections
  where
  selCost = case _ of
    Field fi subs -> do
      let fieldType = lookupFieldType fi.fieldName schemaType
      let multiplier = if isList fieldType then 10 else 1
      multiplier * (1 + estimateCost fieldType subs)
    FieldWithArgs fi _ subs -> do
      let fieldType = lookupFieldType fi.fieldName schemaType
      let multiplier = if isList fieldType then 10 else 1
      multiplier * (1 + estimateCost fieldType subs)

lookupFieldType :: String -> GqlType -> GqlType
lookupFieldType fieldName = case _ of
  NonNullType inner -> lookupFieldType fieldName inner
  NamedType r -> case Array.find (\f -> f.name == fieldName) r.fields of
    Just f -> f."type"
    Nothing -> NamedType { kind: Scalar, name: "String", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }
  ListType inner -> lookupFieldType fieldName inner

isList :: GqlType -> Boolean
isList = case _ of
  NonNullType inner -> isList inner
  ListType _ -> true
  _ -> false
