module Prospero.Execution where

import Prelude

import Data.Array as Array
import Data.Map (Map)
import Data.Map as Map
import Foreign.Object as Object
import Data.Maybe (Maybe(..), fromMaybe)
import Data.Tuple.Nested ((/\))
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Prospero.Resolver (class Resolver, inParallel)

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

type FieldWrapperFn m = String -> String -> m ResponseValue -> m ResponseValue

-- | Executes the selections against a step. Only what needs the resolver monad runs in it: pure
-- | parts of the result are built directly, and of an object's fields or a list's elements only
-- | the effectful ones run in parallel, so a field that is already a value costs no fiber or
-- | goroutine. A field wrapper sees every field, so with wrappers each field runs in the monad.
executeStep
  :: forall m
   . Resolver m
  => Array (FieldWrapperFn m)
  -> Array Selection
  -> Step m
  -> m ResponseValue
executeStep fieldWrappers selections step = performed (resolveStep fieldWrappers selections step)

-- | A part of the response: built already, or still to be computed in the resolver monad.
data Resolved m
  = Built ResponseValue
  | Pending (m ResponseValue)

performed :: forall m. Applicative m => Resolved m -> m ResponseValue
performed = case _ of
  Built value -> pure value
  Pending action -> action

resolveStep
  :: forall m
   . Resolver m
  => Array (FieldWrapperFn m)
  -> Array Selection
  -> Step m
  -> Resolved m
resolveStep fieldWrappers selections = case _ of
  PureStep value -> Built (applySelections selections value)
  ObjectStep typeName fields -> resolveObject fieldWrappers typeName selections fields
  ListStep steps -> combined ListValue (map (resolveStep fieldWrappers selections) steps)
  FunctionStep _ -> Built NullValue
  EffectStep effect -> Pending do
    innerStep <- effect
    executeStep fieldWrappers selections innerStep

resolveObject
  :: forall m
   . Resolver m
  => Array (FieldWrapperFn m)
  -> String
  -> Array Selection
  -> Map String (Step m)
  -> Resolved m
resolveObject fieldWrappers typeName selections fields =
  combined objectOf (map resolveSelection selections)
  where
  responseKeys = map responseKeyOf selections

  objectOf values = ObjectValue (Object.fromFoldable (Array.zip responseKeys values))

  resolveSelection = case _ of
    Field info subSelections -> wrapped info.fieldName (resolveField info Map.empty subSelections)
    FieldWithArgs info arguments subSelections -> wrapped info.fieldName (resolveField info arguments subSelections)

  resolveField info arguments subSelections = case info.fieldName of
    "__typename" -> Built (StringValue typeName)
    _ -> case Map.lookup info.fieldName fields of
      Nothing -> Built NullValue
      Just (FunctionStep f) -> resolveStep fieldWrappers subSelections (f arguments)
      Just fieldStep -> resolveStep fieldWrappers subSelections fieldStep

  wrapped fieldName resolved
    | Array.null fieldWrappers = resolved
    | otherwise = Pending (Array.foldl (\action wrapper -> wrapper typeName fieldName action) (performed resolved) fieldWrappers)

responseKeyOf :: Selection -> String
responseKeyOf = case _ of
  Field info _ -> info.responseKey
  FieldWithArgs info _ _ -> info.responseKey

-- | The parts built together: directly when every one is built already, the one pending part in
-- | the monad without parallelism, and several pending parts in parallel.
combined
  :: forall m
   . Resolver m
  => (Array ResponseValue -> ResponseValue)
  -> Array (Resolved m)
  -> Resolved m
combined build parts = case Array.mapMaybe pendingAction parts of
  [] -> Built (build (map builtValue parts))
  [ single ] -> Pending (single <#> \value -> build (map (fromMaybe value <<< builtOnly) parts))
  pending -> Pending (inParallel pending <#> \values -> build (filledIn values))
  where
  pendingAction = case _ of
    Pending action -> Just action
    Built _ -> Nothing

  builtOnly = case _ of
    Built value -> Just value
    Pending _ -> Nothing

  builtValue = fromMaybe NullValue <<< builtOnly

  filledIn values = (Array.foldl fill { remaining: values, filled: [] } parts).filled

  fill { remaining, filled } = case _ of
    Built value -> { remaining, filled: Array.snoc filled value }
    Pending _ -> case Array.uncons remaining of
      Just { head, tail } -> { remaining: tail, filled: Array.snoc filled head }
      Nothing -> { remaining, filled: Array.snoc filled NullValue }

-- | The selected fields of a value a resolver returned whole.
applySelections :: Array Selection -> ResponseValue -> ResponseValue
applySelections selections value = case value of
  ObjectValue object | not (Array.null selections) ->
    ObjectValue (Object.fromFoldable (map (selectFrom object) selections))
  ListValue values | not (Array.null selections) -> ListValue (map (applySelections selections) values)
  _ -> value
  where
  selectFrom object selection = responseKeyOf selection /\ fromMaybe NullValue (Object.lookup (fieldNameOf selection) object)

  fieldNameOf = case _ of
    Field info _ -> info.fieldName
    FieldWithArgs info _ _ -> info.fieldName
