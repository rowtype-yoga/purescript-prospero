module Prospero.Federation
  ( EntityResolver
  , EntityResolvers
  , injectFederation
  ) where

import Prelude

import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prospero.InputValue (InputValue(..)) as IV
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.SDL (federationSDL)
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..))

type Schema :: forall k. Type -> Row Type -> k -> Type
type Schema ctx errs schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step ctx errs
  , mutationStep :: Maybe (Step ctx errs)
  , subscriptionStep :: Maybe (Step ctx errs)
  }

type EntityResolver ctx errs = Map.Map String InputValue -> Step ctx errs
type EntityResolvers ctx errs = Map.Map String (EntityResolver ctx errs)

injectFederation :: forall ctx errs gql. EntityResolvers ctx errs -> Schema ctx errs gql -> Schema ctx errs gql
injectFederation resolvers schema = schema
  { queryStep = injectedStep
  , query = injectedQuery
  }
  where
  sdl = federationSDL schema

  injectedStep = case schema.queryStep of
    ObjectStep name fields -> ObjectStep name
      (Map.insert "_service" serviceStep (Map.insert "_entities" (entitiesStep resolvers) fields))
    other -> other

  injectedQuery = case schema.query of
    NonNullType (NamedType r) -> NonNullType (NamedType (r { fields = r.fields <> federationFields }))
    NamedType r -> NamedType (r { fields = r.fields <> federationFields })
    t -> t

  serviceStep = ObjectStep "_Service"
    (Map.singleton "sdl" (PureStep (StringValue sdl)))

  federationFields =
    [ { name: "_service"
      , description: Just "Federation service metadata"
      , "type": NonNullType (NamedType { kind: Object, name: "_Service", description: Nothing, fields: serviceFields, enumValues: [], possibleTypes: [], keys: [] })
      , args: []
      , isDeprecated: false
      , deprecationReason: Nothing
      , cost: 1
      , maxAge: Nothing
      , isPrivate: false
      }
    , { name: "_entities"
      , description: Just "Federation entity resolution"
      , "type": NonNullType (ListType (NamedType { kind: Scalar, name: "_Any", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] }))
      , args: representationsArg
      , isDeprecated: false
      , deprecationReason: Nothing
      , cost: 1
      , maxAge: Nothing
      , isPrivate: false
      }
    ]

  serviceFields =
    [ { name: "sdl"
      , description: Nothing
      , "type": NonNullType (NamedType { kind: Scalar, name: "String", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })
      , args: []
      , isDeprecated: false
      , deprecationReason: Nothing
      , cost: 1
      , maxAge: Nothing
      , isPrivate: false
      }
    ]

  representationsArg =
    [ { name: "representations"
      , description: Nothing
      , "type": NonNullType (ListType (NonNullType (NamedType { kind: Scalar, name: "_Any", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })))
      , defaultValue: Nothing
      }
    ]

entitiesStep :: forall ctx errs. EntityResolvers ctx errs -> Step ctx errs
entitiesStep resolvers = FunctionStep \args ->
  case Map.lookup "representations" args of
    Just (IV.InputList reps) -> ListStep (map (resolveEntity resolvers) reps)
    _ -> PureStep NullValue

resolveEntity :: forall ctx errs. EntityResolvers ctx errs -> InputValue -> Step ctx errs
resolveEntity resolvers = case _ of
  IV.InputObject fields -> case Map.lookup "__typename" fields of
    Just (IV.InputString typeName) -> case Map.lookup typeName resolvers of
      Just resolver -> resolver fields
      Nothing -> PureStep NullValue
    _ -> PureStep NullValue
  _ -> PureStep NullValue
