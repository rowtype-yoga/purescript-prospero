module Prospero.Federation
  ( EntityResolver
  , EntityResolvers
  , EntityDef
  , injectFederation
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Prospero.InputValue (InputValue(..)) as IV
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.SDL (federationSDL)
import Prospero.Step (Step(..))
import Prospero.Types (GqlType(..), GqlTypeKind(..), GqlField, GqlInputValue)

type Schema :: forall k. (Type -> Type) -> k -> Type
type Schema m schemaGql =
  { query :: GqlType
  , mutation :: Maybe GqlType
  , subscription :: Maybe GqlType
  , queryStep :: Step m
  , mutationStep :: Maybe (Step m)
  , subscriptionStep :: Maybe (Step m)
  }

type EntityResolver m = Map.Map String InputValue -> Step m

type EntityDef m =
  { keys :: Array String
  , resolver :: EntityResolver m
  }

type EntityResolvers m = Map.Map String (EntityDef m)

injectFederation :: forall m gql. EntityResolvers m -> Schema m gql -> Schema m gql
injectFederation resolvers schema = do
  let keyed = schema { query = patchKeys resolvers schema.query }
  let sdl = federationSDL keyed
  keyed
    { queryStep = injectedStep keyed.queryStep sdl resolvers
    , query = injectedQuery keyed.query
    }

injectedStep :: forall m. Step m -> String -> EntityResolvers m -> Step m
injectedStep step sdl resolvers = case step of
  ObjectStep name fields -> ObjectStep name
    (Map.insert "_service" serviceStep (Map.insert "_entities" (entitiesStep resolvers) fields))
  other -> other
  where
  serviceStep = ObjectStep "_Service"
    (Map.singleton "sdl" (PureStep (StringValue sdl)))

injectedQuery :: GqlType -> GqlType
injectedQuery = case _ of
  NonNullType (NamedType r) -> NonNullType (NamedType (r { fields = r.fields <> federationFields }))
  NamedType r -> NamedType (r { fields = r.fields <> federationFields })
  t -> t

patchKeys :: forall m. EntityResolvers m -> GqlType -> GqlType
patchKeys resolvers = patchType
  where
  patchType = case _ of
    NonNullType inner -> NonNullType (patchType inner)
    ListType inner -> ListType (patchType inner)
    NamedType r@{ kind: Object } -> case Map.lookup r.name resolvers of
      Just def -> NamedType (r { keys = def.keys, fields = map patchField r.fields })
      Nothing -> NamedType (r { fields = map patchField r.fields })
    NamedType r -> NamedType (r { fields = map patchField r.fields })

  patchField f = f { "type" = patchType f."type" }

federationFields :: Array GqlField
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

serviceFields :: Array GqlField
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

representationsArg :: Array GqlInputValue
representationsArg =
  [ { name: "representations"
    , description: Nothing
    , "type": NonNullType (ListType (NonNullType (NamedType { kind: Scalar, name: "_Any", description: Nothing, fields: [], enumValues: [], possibleTypes: [], keys: [] })))
    , defaultValue: Nothing
    }
  ]

entitiesStep :: forall m. EntityResolvers m -> Step m
entitiesStep resolvers = FunctionStep \args ->
  case Map.lookup "representations" args of
    Just (IV.InputList reps) -> ListStep (map (resolveEntity resolvers) reps)
    _ -> PureStep NullValue

resolveEntity :: forall m. EntityResolvers m -> InputValue -> Step m
resolveEntity resolvers = case _ of
  IV.InputObject fields -> case Map.lookup "__typename" fields of
    Just (IV.InputString typeName) -> case Map.lookup typeName resolvers of
      Just def -> def.resolver fields
      Nothing -> PureStep NullValue
    _ -> PureStep NullValue
  _ -> PureStep NullValue
