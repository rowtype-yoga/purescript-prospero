module Prospero.Execution where

import Prelude

import Data.Array as Array
import Data.Map (Map)
import Data.Map as Map
import Foreign.Object as Object
import Data.Maybe (Maybe(..))
import Data.Traversable (traverse)
import Data.Tuple.Nested ((/\))
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Yoga.Om (Om, inParallel)

type FieldInfo =
  { responseKey :: String
  , fieldName :: String
  }

data Selection
  = Field FieldInfo (Array Selection)
  | FieldWithArgs FieldInfo (Map String InputValue) (Array Selection)

derive instance Eq Selection
derive instance Ord Selection

instance Show Selection where
  show (Field fi sels) = "Field " <> show fi <> " " <> show sels
  show (FieldWithArgs fi args sels) = "FieldWithArgs " <> show fi <> " " <> show args <> " " <> show sels

field :: String -> Array Selection -> Selection
field name = Field { responseKey: name, fieldName: name }

fieldWithArgs :: String -> Map String InputValue -> Array Selection -> Selection
fieldWithArgs name = FieldWithArgs { responseKey: name, fieldName: name }

type FieldWrapperFn ctx errs = String -> String -> Om ctx errs ResponseValue -> Om ctx errs ResponseValue

executeStep :: forall ctx errs. Array (FieldWrapperFn ctx errs) -> Array Selection -> Step ctx errs -> Om ctx errs ResponseValue
executeStep fieldWrappers selections step = case step of
  PureStep v -> applySelections selections v
  ObjectStep typeName fields -> executeObject fieldWrappers typeName selections fields
  ListStep steps -> do
    values <- inParallel (map (executeStep fieldWrappers selections) steps)
    pure (ListValue values)
  FunctionStep _ -> pure NullValue
  OmStep om -> do
    innerStep <- om
    executeStep fieldWrappers selections innerStep

executeObject :: forall ctx errs. Array (FieldWrapperFn ctx errs) -> String -> Array Selection -> Map String (Step ctx errs) -> Om ctx errs ResponseValue
executeObject fieldWrappers typeName selections fields = do
  pairs <- inParallel (map resolveSelection selections)
  pure (ObjectValue (Object.fromFoldable pairs))
  where
  applyFieldWrappers tName fName action =
    Array.foldl (\acc w -> w tName fName acc) action fieldWrappers

  resolveSelection = case _ of
    Field fi subSelections -> do
      let
        value = case fi.fieldName of
          "__typename" -> pure (StringValue typeName)
          _ -> case Map.lookup fi.fieldName fields of
            Nothing -> pure NullValue
            Just (FunctionStep f) -> executeStep fieldWrappers subSelections (f Map.empty)
            Just fieldStep -> executeStep fieldWrappers subSelections fieldStep
      result <- applyFieldWrappers typeName fi.fieldName value
      pure (fi.responseKey /\ result)
    FieldWithArgs fi args subSelections -> do
      let
        value = case fi.fieldName of
          "__typename" -> pure (StringValue typeName)
          _ -> case Map.lookup fi.fieldName fields of
            Nothing -> pure NullValue
            Just (FunctionStep f) -> executeStep fieldWrappers subSelections (f args)
            Just fieldStep -> executeStep fieldWrappers subSelections fieldStep
      result <- applyFieldWrappers typeName fi.fieldName value
      pure (fi.responseKey /\ result)

applySelections :: forall ctx errs. Array Selection -> ResponseValue -> Om ctx errs ResponseValue
applySelections selections value = case value of
  ObjectValue m | not (Array.null selections) -> do
    pairs <- traverse (selectFrom m) selections
    pure (ObjectValue (Object.fromFoldable pairs))
  ListValue vs | not (Array.null selections) -> do
    values <- traverse (applySelections selections) vs
    pure (ListValue values)
  _ -> pure value
  where
  selectFrom m = case _ of
    Field fi _ -> pure (fi.responseKey /\ fromMaybe NullValue (Object.lookup fi.fieldName m))
    FieldWithArgs fi _ _ -> pure (fi.responseKey /\ fromMaybe NullValue (Object.lookup fi.fieldName m))

  fromMaybe def = case _ of
    Nothing -> def
    Just v -> v
