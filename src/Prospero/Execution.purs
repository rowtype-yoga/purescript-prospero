module Prospero.Execution where

import Prelude

import Data.Array as Array
import Data.Map (Map)
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Traversable (traverse)
import Data.Tuple.Nested ((/\))
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Yoga.Om (Om)

data Selection
  = Field String (Array Selection)
  | FieldWithArgs String (Map String InputValue) (Array Selection)

derive instance Eq Selection
derive instance Ord Selection

instance Show Selection where
  show (Field name sels) = "Field " <> show name <> " " <> show sels
  show (FieldWithArgs name args sels) = "FieldWithArgs " <> show name <> " " <> show args <> " " <> show sels

executeStep :: forall ctx errs. Array Selection -> Step ctx errs -> Om ctx errs ResponseValue
executeStep selections step = case step of
  PureStep v -> applySelections selections v
  ObjectStep _ fields -> executeObject selections fields
  ListStep steps -> do
    values <- traverse (executeStep selections) steps
    pure (ListValue values)
  FunctionStep _ -> pure NullValue
  OmStep om -> do
    innerStep <- om
    executeStep selections innerStep

executeObject :: forall ctx errs. Array Selection -> Map String (Step ctx errs) -> Om ctx errs ResponseValue
executeObject selections fields = do
  pairs <- traverse resolveSelection selections
  pure (ObjectValue (Map.fromFoldable pairs))
  where
  resolveSelection = case _ of
    Field name subSelections -> do
      value <- case Map.lookup name fields of
        Nothing -> pure NullValue
        Just fieldStep -> executeStep subSelections fieldStep
      pure (name /\ value)
    FieldWithArgs name args subSelections -> do
      value <- case Map.lookup name fields of
        Nothing -> pure NullValue
        Just (FunctionStep f) -> executeStep subSelections (f args)
        Just fieldStep -> executeStep subSelections fieldStep
      pure (name /\ value)

applySelections :: forall ctx errs. Array Selection -> ResponseValue -> Om ctx errs ResponseValue
applySelections selections value = case value of
  ObjectValue m | not (Array.null selections) -> do
    pairs <- traverse (selectFrom m) selections
    pure (ObjectValue (Map.fromFoldable pairs))
  ListValue vs | not (Array.null selections) -> do
    values <- traverse (applySelections selections) vs
    pure (ListValue values)
  _ -> pure value
  where
  selectFrom m = case _ of
    Field name _ -> pure (name /\ fromMaybe NullValue (Map.lookup name m))
    FieldWithArgs name _ _ -> pure (name /\ fromMaybe NullValue (Map.lookup name m))

  fromMaybe def = case _ of
    Nothing -> def
    Just v -> v
