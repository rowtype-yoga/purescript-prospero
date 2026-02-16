module Prospero.Relay
  ( PageInfo(..)
  , Edge(..)
  , Connection(..)
  , ConnectionArgs
  , connectionFromArray
  , mkConnection
  , emptyConnection
  ) where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..), fromMaybe)
import Data.Newtype (class Newtype)
import Data.Int as Int
import Data.String as String
import Prospero.Metadata (class IsGql, Object)

newtype PageInfo = PageInfo
  { hasNextPage :: Boolean
  , hasPreviousPage :: Boolean
  , startCursor :: Maybe String
  , endCursor :: Maybe String
  }

derive instance Newtype PageInfo _
instance IsGql Object "PageInfo" PageInfo

newtype Edge a = Edge
  { node :: a
  , cursor :: String
  }

derive instance Newtype (Edge a) _

newtype Connection a = Connection
  { edges :: Array (Edge a)
  , pageInfo :: PageInfo
  , totalCount :: Maybe Int
  }

derive instance Newtype (Connection a) _

type ConnectionArgs =
  { first :: Maybe Int
  , after :: Maybe String
  , last :: Maybe Int
  , before :: Maybe String
  }

connectionFromArray :: forall a. Array a -> ConnectionArgs -> Connection a
connectionFromArray allItems args = do
  let totalCount = Array.length allItems
  let afterIndex = fromMaybe (-1) (args.after >>= decodeCursor)
  let beforeIndex = fromMaybe totalCount (args.before >>= decodeCursor)
  let startSlice = afterIndex + 1
  let endSlice = beforeIndex
  let sliced = Array.slice startSlice endSlice allItems
  let
    items = case args.first, args.last of
      Just f, _ -> Array.take f sliced
      _, Just l -> Array.drop (max 0 (Array.length sliced - l)) sliced
      _, _ -> sliced
  let
    actualStart = case args.first, args.last of
      _, Just l -> startSlice + max 0 (Array.length sliced - l)
      _, _ -> startSlice
  let edges = Array.mapWithIndex (\i node -> Edge { node, cursor: encodeCursor (actualStart + i) }) items
  let hasNextPage = actualStart + Array.length items < totalCount
  let hasPreviousPage = actualStart > 0
  let startCursor = map (\(Edge e) -> e.cursor) (Array.head edges)
  let endCursor = map (\(Edge e) -> e.cursor) (Array.last edges)
  Connection
    { edges
    , pageInfo: PageInfo { hasNextPage, hasPreviousPage, startCursor, endCursor }
    , totalCount: Just totalCount
    }

mkConnection
  :: forall a
   . { edges :: Array (Edge a)
     , hasNextPage :: Boolean
     , hasPreviousPage :: Boolean
     , totalCount :: Maybe Int
     }
  -> Connection a
mkConnection { edges, hasNextPage, hasPreviousPage, totalCount } = Connection
  { edges
  , pageInfo: PageInfo
      { hasNextPage
      , hasPreviousPage
      , startCursor: map (\(Edge e) -> e.cursor) (Array.head edges)
      , endCursor: map (\(Edge e) -> e.cursor) (Array.last edges)
      }
  , totalCount
  }

emptyConnection :: forall a. Connection a
emptyConnection = Connection
  { edges: []
  , pageInfo: PageInfo
      { hasNextPage: false
      , hasPreviousPage: false
      , startCursor: Nothing
      , endCursor: Nothing
      }
  , totalCount: Just 0
  }

encodeCursor :: Int -> String
encodeCursor i = "cursor:" <> show i

decodeCursor :: String -> Maybe Int
decodeCursor s = case String.stripPrefix (String.Pattern "cursor:") s of
  Just numStr -> Int.fromString numStr
  Nothing -> Nothing
