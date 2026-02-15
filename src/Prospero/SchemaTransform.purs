module Prospero.SchemaTransform
  ( renameType
  , renameField
  , excludeField
  , filterTypes
  , transformSchema
  , SchemaTransform(..)
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T
import Prospero.Step (Step(..))

data SchemaTransform ctx errs
  = RenameType String String
  | RenameField String String String
  | ExcludeField String String
  | FilterTypes (String -> Boolean)

-- | Rename a type throughout the schema
renameType :: forall ctx errs. String -> String -> SchemaTransform ctx errs
renameType = RenameType

-- | Rename a field on a specific type
renameField :: forall ctx errs. String -> String -> String -> SchemaTransform ctx errs
renameField = RenameField

-- | Exclude a field from a specific type
excludeField :: forall ctx errs. String -> String -> SchemaTransform ctx errs
excludeField = ExcludeField

-- | Keep only types matching a predicate
filterTypes :: forall ctx errs. (String -> Boolean) -> SchemaTransform ctx errs
filterTypes = FilterTypes

-- | Apply a list of transforms to a schema record
transformSchema
  :: forall ctx errs gql
   . Array (SchemaTransform ctx errs)
  -> { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType, queryStep :: Step ctx errs, mutationStep :: Maybe (Step ctx errs), subscriptionStep :: Maybe (Step ctx errs) }
  -> { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType, queryStep :: Step ctx errs, mutationStep :: Maybe (Step ctx errs), subscriptionStep :: Maybe (Step ctx errs) }
transformSchema transforms schema = Array.foldl applyTransform schema transforms

applyTransform
  :: forall ctx errs
   . { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType, queryStep :: Step ctx errs, mutationStep :: Maybe (Step ctx errs), subscriptionStep :: Maybe (Step ctx errs) }
  -> SchemaTransform ctx errs
  -> { query :: GqlType, mutation :: Maybe GqlType, subscription :: Maybe GqlType, queryStep :: Step ctx errs, mutationStep :: Maybe (Step ctx errs), subscriptionStep :: Maybe (Step ctx errs) }
applyTransform schema = case _ of
  RenameType oldName newName -> schema
    { query = renameTypeInGqlType oldName newName schema.query
    , mutation = map (renameTypeInGqlType oldName newName) schema.mutation
    , subscription = map (renameTypeInGqlType oldName newName) schema.subscription
    , queryStep = renameTypeInStep oldName newName schema.queryStep
    , mutationStep = map (renameTypeInStep oldName newName) schema.mutationStep
    , subscriptionStep = map (renameTypeInStep oldName newName) schema.subscriptionStep
    }
  RenameField typeName oldField newField -> schema
    { query = renameFieldInGqlType typeName oldField newField schema.query
    , mutation = map (renameFieldInGqlType typeName oldField newField) schema.mutation
    , queryStep = renameFieldInStep typeName oldField newField schema.queryStep
    , mutationStep = map (renameFieldInStep typeName oldField newField) schema.mutationStep
    }
  ExcludeField typeName fieldName -> schema
    { query = excludeFieldInGqlType typeName fieldName schema.query
    , mutation = map (excludeFieldInGqlType typeName fieldName) schema.mutation
    , queryStep = excludeFieldInStep typeName fieldName schema.queryStep
    , mutationStep = map (excludeFieldInStep typeName fieldName) schema.mutationStep
    }
  FilterTypes pred -> schema
    { query = filterTypesInGqlType pred schema.query
    , mutation = map (filterTypesInGqlType pred) schema.mutation
    }

-- GqlType transforms

renameTypeInGqlType :: String -> String -> GqlType -> GqlType
renameTypeInGqlType old new = case _ of
  NonNullType inner -> NonNullType (renameTypeInGqlType old new inner)
  ListType inner -> ListType (renameTypeInGqlType old new inner)
  NamedType r -> NamedType
    ( r
        { name = if r.name == old then new else r.name
        , fields = map (renameTypeInField old new) r.fields
        , possibleTypes = map (\n -> if n == old then new else n) r.possibleTypes
        }
    )

renameTypeInField :: String -> String -> T.GqlField -> T.GqlField
renameTypeInField old new f = f { "type" = renameTypeInGqlType old new f."type" }

renameFieldInGqlType :: String -> String -> String -> GqlType -> GqlType
renameFieldInGqlType typeName oldField newField = case _ of
  NonNullType inner -> NonNullType (renameFieldInGqlType typeName oldField newField inner)
  ListType inner -> ListType (renameFieldInGqlType typeName oldField newField inner)
  NamedType r -> NamedType (r { fields = map (doField r.name) r.fields })
  where
  doField tName f
    | tName == typeName && f.name == oldField = f { name = newField }
    | tName /= typeName = f { "type" = renameFieldInGqlType typeName oldField newField f."type" }
    | otherwise = f

excludeFieldInGqlType :: String -> String -> GqlType -> GqlType
excludeFieldInGqlType typeName fieldName = case _ of
  NonNullType inner -> NonNullType (excludeFieldInGqlType typeName fieldName inner)
  ListType inner -> ListType (excludeFieldInGqlType typeName fieldName inner)
  NamedType r
    | r.name == typeName -> NamedType (r { fields = Array.filter (\f -> f.name /= fieldName) r.fields })
    | otherwise -> NamedType (r { fields = map (\f -> f { "type" = excludeFieldInGqlType typeName fieldName f."type" }) r.fields })

filterTypesInGqlType :: (String -> Boolean) -> GqlType -> GqlType
filterTypesInGqlType pred = case _ of
  NonNullType inner -> NonNullType (filterTypesInGqlType pred inner)
  ListType inner -> ListType (filterTypesInGqlType pred inner)
  NamedType r -> NamedType
    ( r
        { fields = Array.filter (\f -> keepFieldType pred f."type") r.fields
        , possibleTypes = Array.filter pred r.possibleTypes
        }
    )

keepFieldType :: (String -> Boolean) -> GqlType -> Boolean
keepFieldType pred = case _ of
  NonNullType inner -> keepFieldType pred inner
  ListType inner -> keepFieldType pred inner
  NamedType r -> pred r.name

-- Step transforms

renameTypeInStep :: forall ctx errs. String -> String -> Step ctx errs -> Step ctx errs
renameTypeInStep old new = case _ of
  ObjectStep name fields
    | name == old -> ObjectStep new fields
    | otherwise -> ObjectStep name fields
  other -> other

renameFieldInStep :: forall ctx errs. String -> String -> String -> Step ctx errs -> Step ctx errs
renameFieldInStep typeName oldField newField = case _ of
  ObjectStep name fields
    | name == typeName -> case Map.lookup oldField fields of
        Just step -> ObjectStep name (Map.insert newField step (Map.delete oldField fields))
        Nothing -> ObjectStep name fields
    | otherwise -> ObjectStep name fields
  other -> other

excludeFieldInStep :: forall ctx errs. String -> String -> Step ctx errs -> Step ctx errs
excludeFieldInStep typeName fieldName = case _ of
  ObjectStep name fields
    | name == typeName -> ObjectStep name (Map.delete fieldName fields)
    | otherwise -> ObjectStep name fields
  other -> other
