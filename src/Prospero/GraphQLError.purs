module Prospero.GraphQLError where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\))
import Foreign.Object (Object)
import Foreign.Object as Object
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
  , extensions :: Object ResponseValue
  }

mkError :: String -> GraphQLError
mkError message =
  { message
  , locations: []
  , path: []
  , extensions: Object.empty
  }

mkErrorAt :: String -> Array PathSegment -> GraphQLError
mkErrorAt message path =
  { message
  , locations: []
  , path
  , extensions: Object.empty
  }

mkErrorWithExtensions :: String -> Object ResponseValue -> GraphQLError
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
  , extensions: Object.singleton "code" (StringValue code)
  }

type GraphQLResponse =
  { data :: ResponseValue
  , errors :: Array GraphQLError
  , extensions :: Object ResponseValue
  }

mkResponse :: ResponseValue -> GraphQLResponse
mkResponse d = { "data": d, errors: [], extensions: Object.empty }

mkErrorResponse :: Array GraphQLError -> GraphQLResponse
mkErrorResponse errs = { "data": NullValue, errors: errs, extensions: Object.empty }

mkResponseWithErrors :: ResponseValue -> Array GraphQLError -> GraphQLResponse
mkResponseWithErrors d errs = { "data": d, errors: errs, extensions: Object.empty }

errorToResponseValue :: GraphQLError -> ResponseValue
errorToResponseValue err = ObjectValue (Object.fromFoldable fields)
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
                    ( Object.fromFoldable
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
    | Object.isEmpty err.extensions = []
    | otherwise = [ "extensions" /\ ObjectValue err.extensions ]

responseToResponseValue :: GraphQLResponse -> ResponseValue
responseToResponseValue resp = ObjectValue (Object.fromFoldable fields)
  where
  fields =
    [ "data" /\ resp."data" ]
      <> errorField
      <> extensionsField
  errorField
    | [] <- resp.errors = []
    | otherwise = [ "errors" /\ ListValue (map errorToResponseValue resp.errors) ]
  extensionsField
    | Object.isEmpty resp.extensions = []
    | otherwise = [ "extensions" /\ ObjectValue resp.extensions ]
