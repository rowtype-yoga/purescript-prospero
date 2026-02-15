module Prospero.GraphQLError where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Map (Map)
import Data.Map as Map

import Data.Tuple.Nested ((/\))
import Prospero.ResponseValue (ResponseValue(..))

data PathSegment
  = PathField String
  | PathIndex Int

derive instance Eq PathSegment
derive instance Ord PathSegment

instance Show PathSegment where
  show = case _ of
    PathField s -> show s
    PathIndex i -> show i

type SourceLocation =
  { line :: Int
  , column :: Int
  }

type GraphQLError =
  { message :: String
  , locations :: Array SourceLocation
  , path :: Array PathSegment
  , extensions :: Map String ResponseValue
  }

mkError :: String -> GraphQLError
mkError message =
  { message
  , locations: []
  , path: []
  , extensions: Map.empty
  }

mkErrorAt :: String -> Array PathSegment -> GraphQLError
mkErrorAt message path =
  { message
  , locations: []
  , path
  , extensions: Map.empty
  }

type GraphQLResponse =
  { data :: ResponseValue
  , errors :: Array GraphQLError
  }

mkResponse :: ResponseValue -> GraphQLResponse
mkResponse d = { "data": d, errors: [] }

mkErrorResponse :: Array GraphQLError -> GraphQLResponse
mkErrorResponse errs = { "data": NullValue, errors: errs }

mkResponseWithErrors :: ResponseValue -> Array GraphQLError -> GraphQLResponse
mkResponseWithErrors d errs = { "data": d, errors: errs }

errorToResponseValue :: GraphQLError -> ResponseValue
errorToResponseValue err = ObjectValue (Map.fromFoldable fields)
  where
  fields =
    [ "message" /\ StringValue err.message ]
      <> locationField
      <> pathField
      <> extensionField
  locationField
    | [] <- err.locations = []
    | otherwise =
        [ "locations" /\ ListValue
            ( map
                ( \loc -> ObjectValue
                    ( Map.fromFoldable
                        [ "line" /\ IntValue loc.line
                        , "column" /\ IntValue loc.column
                        ]
                    )
                )
                err.locations
            )
        ]
  pathField
    | [] <- err.path = []
    | otherwise =
        [ "path" /\ ListValue
            ( map
                ( case _ of
                    PathField s -> StringValue s
                    PathIndex i -> IntValue i
                )
                err.path
            )
        ]
  extensionField
    | Map.isEmpty err.extensions = []
    | otherwise = [ "extensions" /\ ObjectValue err.extensions ]

responseToResponseValue :: GraphQLResponse -> ResponseValue
responseToResponseValue resp = ObjectValue (Map.fromFoldable fields)
  where
  fields =
    [ "data" /\ resp."data" ]
      <> errorField
  errorField
    | [] <- resp.errors = []
    | otherwise = [ "errors" /\ ListValue (map errorToResponseValue resp.errors) ]
