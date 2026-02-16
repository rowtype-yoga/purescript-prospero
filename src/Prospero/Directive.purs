module Prospero.Directive
  ( CustomDirective
  , DirectiveLocation(..)
  , withDirectives
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..), maybe)
import Data.Tuple.Nested ((/\))
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..), GqlInputValue)
import Yoga.Om (Om)

data DirectiveLocation
  = FIELD
  | FRAGMENT_SPREAD
  | INLINE_FRAGMENT
  | QUERY
  | MUTATION
  | SUBSCRIPTION
  | SCHEMA
  | SCALAR
  | OBJECT
  | FIELD_DEFINITION
  | ARGUMENT_DEFINITION
  | INTERFACE
  | UNION
  | ENUM
  | ENUM_VALUE
  | INPUT_OBJECT
  | INPUT_FIELD_DEFINITION

showLocation :: DirectiveLocation -> String
showLocation = case _ of
  FIELD -> "FIELD"
  FRAGMENT_SPREAD -> "FRAGMENT_SPREAD"
  INLINE_FRAGMENT -> "INLINE_FRAGMENT"
  QUERY -> "QUERY"
  MUTATION -> "MUTATION"
  SUBSCRIPTION -> "SUBSCRIPTION"
  SCHEMA -> "SCHEMA"
  SCALAR -> "SCALAR"
  OBJECT -> "OBJECT"
  FIELD_DEFINITION -> "FIELD_DEFINITION"
  ARGUMENT_DEFINITION -> "ARGUMENT_DEFINITION"
  INTERFACE -> "INTERFACE"
  UNION -> "UNION"
  ENUM -> "ENUM"
  ENUM_VALUE -> "ENUM_VALUE"
  INPUT_OBJECT -> "INPUT_OBJECT"
  INPUT_FIELD_DEFINITION -> "INPUT_FIELD_DEFINITION"

type CustomDirective ctx errs =
  { name :: String
  , description :: Maybe String
  , locations :: Array DirectiveLocation
  , args :: Array GqlInputValue
  , apply :: Map.Map String InputValue -> Om ctx errs ResponseValue -> Om ctx errs ResponseValue
  }

type Schema :: forall k. Type -> Row Type -> k -> Type
type Schema ctx errs schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step ctx errs
  , mutationStep :: Maybe (Step ctx errs)
  , subscriptionStep :: Maybe (Step ctx errs)
  }

withDirectives :: forall ctx errs gql. Array (CustomDirective ctx errs) -> Schema ctx errs gql -> Schema ctx errs gql
withDirectives directives schema = schema
  { queryStep = injectDirectiveSteps schema.queryStep
  }
  where
  injectDirectiveSteps = case _ of
    ObjectStep name fields ->
      ObjectStep name (Map.insert "__schema" (patchSchemaStep fields) fields)
    other -> other

  patchSchemaStep fields = case Map.lookup "__schema" fields of
    Just (ObjectStep schemaName schemaFields) ->
      ObjectStep schemaName (Map.insert "directives" directivesListStep schemaFields)
    _ -> ObjectStep "__Schema" (Map.singleton "directives" directivesListStep)

  directivesListStep = do
    let builtinSteps = builtinDirectiveSteps
    let customSteps = map directiveToStep directives
    ListStep (builtinSteps <> customSteps)

  directiveToStep :: CustomDirective ctx errs -> Step ctx errs
  directiveToStep d = ObjectStep "__Directive"
    ( Map.fromFoldable
        [ "name" /\ PureStep (StringValue d.name)
        , "description" /\ PureStep (maybe NullValue StringValue d.description)
        , "locations" /\ ListStep (map (\l -> PureStep (EnumValue (showLocation l))) d.locations)
        , "args" /\ ListStep (map inputValueToStep d.args)
        , "isRepeatable" /\ PureStep (BooleanValue false)
        ]
    )

inputValueToStep :: forall ctx errs. GqlInputValue -> Step ctx errs
inputValueToStep iv = ObjectStep "__InputValue"
  ( Map.fromFoldable
      [ "name" /\ PureStep (StringValue iv.name)
      , "description" /\ PureStep (maybe NullValue StringValue iv.description)
      , "type" /\ typeToStep iv."type"
      , "defaultValue" /\ PureStep (maybe NullValue StringValue iv.defaultValue)
      , "isDeprecated" /\ PureStep (BooleanValue false)
      , "deprecationReason" /\ PureStep NullValue
      ]
  )

typeToStep :: forall ctx errs. GqlType -> Step ctx errs
typeToStep = case _ of
  NonNullType inner -> ObjectStep "__Type"
    ( Map.fromFoldable
        [ "kind" /\ PureStep (EnumValue "NON_NULL")
        , "name" /\ PureStep NullValue
        , "ofType" /\ typeToStep inner
        ]
    )
  ListType inner -> ObjectStep "__Type"
    ( Map.fromFoldable
        [ "kind" /\ PureStep (EnumValue "LIST")
        , "name" /\ PureStep NullValue
        , "ofType" /\ typeToStep inner
        ]
    )
  NamedType r -> ObjectStep "__Type"
    ( Map.fromFoldable
        [ "kind" /\ PureStep (EnumValue (show r.kind))
        , "name" /\ PureStep (StringValue r.name)
        , "ofType" /\ PureStep NullValue
        ]
    )

builtinDirectiveSteps :: forall ctx errs. Array (Step ctx errs)
builtinDirectiveSteps =
  [ mkBuiltinDirective "skip" (Just "Directs the executor to skip this field or fragment when the `if` argument is true.") [ "FIELD", "FRAGMENT_SPREAD", "INLINE_FRAGMENT" ]
  , mkBuiltinDirective "include" (Just "Directs the executor to include this field or fragment only when the `if` argument is true.") [ "FIELD", "FRAGMENT_SPREAD", "INLINE_FRAGMENT" ]
  ]

mkBuiltinDirective :: forall ctx errs. String -> Maybe String -> Array String -> Step ctx errs
mkBuiltinDirective name description locations = ObjectStep "__Directive"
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
        , "type" /\ typeToStep (NonNullType (NamedType { kind: Scalar, name: "Boolean", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }))
        , "defaultValue" /\ PureStep NullValue
        , "isDeprecated" /\ PureStep (BooleanValue false)
        , "deprecationReason" /\ PureStep NullValue
        ]
    )
