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

mkErrorWithExtensions :: String -> Map String ResponseValue -> GraphQLError
mkErrorWithExtensions message extensions =
  { message
  , locations: []
  , path: []
  , extensions
  }

mkErrorWithCode :: String -> String -> GraphQLError
mkErrorWithCode message code =
  { message
  , locations: []
  , path: []
  , extensions: Map.singleton "code" (StringValue code)
  }

type GraphQLResponse =
  { data :: ResponseValue
  , errors :: Array GraphQLError
  , extensions :: Map String ResponseValue
  }

mkResponse :: ResponseValue -> GraphQLResponse
mkResponse d = { "data": d, errors: [], extensions: Map.empty }

mkErrorResponse :: Array GraphQLError -> GraphQLResponse
mkErrorResponse errs = { "data": NullValue, errors: errs, extensions: Map.empty }

mkResponseWithErrors :: ResponseValue -> Array GraphQLError -> GraphQLResponse
mkResponseWithErrors d errs = { "data": d, errors: errs, extensions: Map.empty }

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
      <> extensionsField
  errorField
    | [] <- resp.errors = []
    | otherwise = [ "errors" /\ ListValue (map errorToResponseValue resp.errors) ]
  extensionsField
    | Map.isEmpty resp.extensions = []
    | otherwise = [ "extensions" /\ ObjectValue resp.extensions ]
