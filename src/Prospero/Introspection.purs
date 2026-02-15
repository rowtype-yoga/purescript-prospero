module Prospero.Introspection
  ( injectIntrospection
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..), maybe)
import Data.Tuple.Nested ((/\))
import Prospero.InputValue (InputValue(..)) as IV
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..))
import Prospero.Types as T

type Schema :: forall k. Type -> Row Type -> k -> Type
type Schema ctx errs schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step ctx errs
  , mutationStep :: Maybe (Step ctx errs)
  , subscriptionStep :: Maybe (Step ctx errs)
  }

injectIntrospection :: forall ctx errs gql. Schema ctx errs gql -> Schema ctx errs gql
injectIntrospection schema = schema { queryStep = injectedStep }
  where
  injectedStep = case schema.queryStep of
    ObjectStep name fields -> do
      let typesMap = collectAllTypes schema.query schema.mutation schema.subscription
      let schemaS = schemaStep typesMap schema
      let typeS = typeByNameStep typesMap
      ObjectStep name (Map.insert "__schema" schemaS (Map.insert "__type" typeS fields))
    other -> other

-- Collect all named types from the schema into a deduplicated map
collectAllTypes :: GqlType -> Maybe GqlType -> Maybe GqlType -> Map.Map String GqlType
collectAllTypes query mutation subscription = do
  let queryTypes = collectFrom query
  let mutationTypes = maybe Map.empty collectFrom mutation
  let subscriptionTypes = maybe Map.empty collectFrom subscription
  Map.union (Map.union (Map.union queryTypes mutationTypes) subscriptionTypes) builtinScalars

collectFrom :: GqlType -> Map.Map String GqlType
collectFrom = case _ of
  NonNullType inner -> collectFrom inner
  ListType inner -> collectFrom inner
  NamedType r -> do
    let self = Map.singleton r.name (NamedType r)
    let fromFields = Array.foldl (\acc f -> Map.union acc (collectFromField f)) Map.empty r.fields
    Map.union self fromFields

collectFromField :: T.GqlField -> Map.Map String GqlType
collectFromField f = do
  let fromType = collectFrom f."type"
  let fromArgs = Array.foldl (\acc arg -> Map.union acc (collectFrom arg."type")) Map.empty f.args
  Map.union fromType fromArgs

builtinScalars :: Map.Map String GqlType
builtinScalars = Map.fromFoldable
  [ mkScalar "String"
  , mkScalar "Int"
  , mkScalar "Float"
  , mkScalar "Boolean"
  , mkScalar "ID"
  ]
  where
  mkScalar name = name /\ NamedType
    { kind: Scalar
    , name
    , description: Nothing
    , fields: []
    , enumValues: []
    , possibleTypes: []
    , keys: []
    }

unwrapNonNull :: GqlType -> GqlType
unwrapNonNull = case _ of
  NonNullType inner -> inner
  t -> t

-- Build the __schema Step
schemaStep :: forall ctx errs gql. Map.Map String GqlType -> Schema ctx errs gql -> Step ctx errs
schemaStep typesMap schema = ObjectStep "__Schema"
  ( Map.fromFoldable
      [ "types" /\ ListStep (map (typeToStep typesMap) (Array.fromFoldable (Map.values typesMap)))
      , "queryType" /\ typeToStep typesMap (unwrapNonNull schema.query)
      , "mutationType" /\ maybe (PureStep NullValue) (typeToStep typesMap <<< unwrapNonNull) schema.mutation
      , "subscriptionType" /\ maybe (PureStep NullValue) (typeToStep typesMap <<< unwrapNonNull) schema.subscription
      , "directives" /\ ListStep builtinDirectives
      , "description" /\ PureStep NullValue
      ]
  )

-- Build __type(name: String!) FunctionStep
typeByNameStep :: forall ctx errs. Map.Map String GqlType -> Step ctx errs
typeByNameStep typesMap = FunctionStep \args ->
  case Map.lookup "name" args of
    Just (IV.InputString name) -> case Map.lookup name typesMap of
      Just t -> typeToStep typesMap t
      Nothing -> PureStep NullValue
    _ -> PureStep NullValue

-- Convert a GqlType to its __Type introspection Step
typeToStep :: forall ctx errs. Map.Map String GqlType -> GqlType -> Step ctx errs
typeToStep typesMap = case _ of
  NonNullType inner -> wrapperStep "NON_NULL" typesMap inner
  ListType inner -> wrapperStep "LIST" typesMap inner
  NamedType r -> namedTypeStep typesMap r

wrapperStep :: forall ctx errs. String -> Map.Map String GqlType -> GqlType -> Step ctx errs
wrapperStep kindName typesMap inner = ObjectStep "__Type"
  ( Map.fromFoldable
      [ "kind" /\ PureStep (EnumValue kindName)
      , "name" /\ PureStep NullValue
      , "description" /\ PureStep NullValue
      , "fields" /\ PureStep NullValue
      , "interfaces" /\ PureStep NullValue
      , "possibleTypes" /\ PureStep NullValue
      , "enumValues" /\ PureStep NullValue
      , "inputFields" /\ PureStep NullValue
      , "ofType" /\ typeToStep typesMap inner
      , "specifiedByURL" /\ PureStep NullValue
      , "isOneOf" /\ PureStep NullValue
      ]
  )

namedTypeStep :: forall ctx errs. Map.Map String GqlType -> NamedTypeRecord -> Step ctx errs
namedTypeStep typesMap r = ObjectStep "__Type"
  ( Map.fromFoldable
      [ "kind" /\ PureStep (EnumValue (show r.kind))
      , "name" /\ PureStep (StringValue r.name)
      , "description" /\ PureStep (maybe NullValue StringValue r.description)
      , "fields" /\ fieldsStep typesMap r
      , "interfaces" /\ interfacesStep r
      , "possibleTypes" /\ possibleTypesStep typesMap r
      , "enumValues" /\ enumValuesStep r
      , "inputFields" /\ inputFieldsStep typesMap r
      , "ofType" /\ PureStep NullValue
      , "specifiedByURL" /\ PureStep NullValue
      , "isOneOf" /\ PureStep NullValue
      ]
  )

type NamedTypeRecord = { kind :: GqlTypeKind, name :: String, description :: Maybe String, fields :: Array T.GqlField, enumValues :: Array String, possibleTypes :: Array String, keys :: Array String }

fieldsStep :: forall ctx errs. Map.Map String GqlType -> NamedTypeRecord -> Step ctx errs
fieldsStep typesMap r = case r.kind of
  Object -> withDeprecatedFilter
  Interface -> withDeprecatedFilter
  _ -> PureStep NullValue
  where
  withDeprecatedFilter = FunctionStep \args -> do
    let
      includeDeprecated = case Map.lookup "includeDeprecated" args of
        Just (IV.InputBoolean true) -> true
        _ -> false
    let filtered = if includeDeprecated then r.fields else Array.filter (not _.isDeprecated) r.fields
    ListStep (map (fieldToStep typesMap) filtered)

interfacesStep :: forall ctx errs. NamedTypeRecord -> Step ctx errs
interfacesStep r = case r.kind of
  Object -> ListStep []
  Interface -> ListStep []
  _ -> PureStep NullValue

possibleTypesStep :: forall ctx errs. Map.Map String GqlType -> NamedTypeRecord -> Step ctx errs
possibleTypesStep typesMap r = case r.kind of
  Union -> ListStep (Array.mapMaybe lookupType r.possibleTypes)
  Interface -> ListStep (Array.mapMaybe lookupType r.possibleTypes)
  _ -> PureStep NullValue
  where
  lookupType name = case Map.lookup name typesMap of
    Just t -> Just (typeToStep typesMap t)
    Nothing -> Nothing

inputFieldsStep :: forall ctx errs. Map.Map String GqlType -> NamedTypeRecord -> Step ctx errs
inputFieldsStep typesMap r = case r.kind of
  InputObject -> ListStep (map (inputValueToStep typesMap <<< fieldToInputValue) r.fields)
  _ -> PureStep NullValue
  where
  fieldToInputValue f =
    { name: f.name
    , description: f.description
    , "type": f."type"
    , defaultValue: Nothing
    }

enumValuesStep :: forall ctx errs. NamedTypeRecord -> Step ctx errs
enumValuesStep r = case r.kind of
  Enum -> FunctionStep \args -> do
    let _ = args -- includeDeprecated not relevant yet since we don't track deprecated enum values
    ListStep (map enumValueToStep r.enumValues)
  _ -> PureStep NullValue

enumValueToStep :: forall ctx errs. String -> Step ctx errs
enumValueToStep name = ObjectStep "__EnumValue"
  ( Map.fromFoldable
      [ "name" /\ PureStep (StringValue name)
      , "description" /\ PureStep NullValue
      , "isDeprecated" /\ PureStep (BooleanValue false)
      , "deprecationReason" /\ PureStep NullValue
      ]
  )

fieldToStep :: forall ctx errs. Map.Map String GqlType -> T.GqlField -> Step ctx errs
fieldToStep typesMap f = ObjectStep "__Field"
  ( Map.fromFoldable
      [ "name" /\ PureStep (StringValue f.name)
      , "description" /\ PureStep (maybe NullValue StringValue f.description)
      , "args" /\ ListStep (map (inputValueToStep typesMap) f.args)
      , "type" /\ typeToStep typesMap f."type"
      , "isDeprecated" /\ PureStep (BooleanValue f.isDeprecated)
      , "deprecationReason" /\ PureStep (maybe NullValue StringValue f.deprecationReason)
      ]
  )

inputValueToStep :: forall ctx errs. Map.Map String GqlType -> T.GqlInputValue -> Step ctx errs
inputValueToStep typesMap iv = ObjectStep "__InputValue"
  ( Map.fromFoldable
      [ "name" /\ PureStep (StringValue iv.name)
      , "description" /\ PureStep (maybe NullValue StringValue iv.description)
      , "type" /\ typeToStep typesMap iv."type"
      , "defaultValue" /\ PureStep (maybe NullValue StringValue iv.defaultValue)
      , "isDeprecated" /\ PureStep (BooleanValue false)
      , "deprecationReason" /\ PureStep NullValue
      ]
  )

-- Built-in directives: @skip and @include
builtinDirectives :: forall ctx errs. Array (Step ctx errs)
builtinDirectives =
  [ directiveStep "skip" (Just "Directs the executor to skip this field or fragment when the `if` argument is true.") executableLocations
  , directiveStep "include" (Just "Directs the executor to include this field or fragment only when the `if` argument is true.") executableLocations
  ]
  where
  executableLocations = [ "FIELD", "FRAGMENT_SPREAD", "INLINE_FRAGMENT" ]

directiveStep :: forall ctx errs. String -> Maybe String -> Array String -> Step ctx errs
directiveStep name description locations = ObjectStep "__Directive"
  ( Map.fromFoldable
      [ "name" /\ PureStep (StringValue name)
      , "description" /\ PureStep (maybe NullValue StringValue description)
      , "locations" /\ ListStep (map (\l -> PureStep (EnumValue l)) locations)
      , "args" /\ ListStep [ ifArgStep ]
      , "isRepeatable" /\ PureStep (BooleanValue false)
      ]
  )
  where
  ifArgStep = ObjectStep "__InputValue"
    ( Map.fromFoldable
        [ "name" /\ PureStep (StringValue "if")
        , "description" /\ PureStep NullValue
        , "type" /\ typeToStep Map.empty (NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }))
        , "defaultValue" /\ PureStep NullValue
        , "isDeprecated" /\ PureStep (BooleanValue false)
        , "deprecationReason" /\ PureStep NullValue
        ]
    )
