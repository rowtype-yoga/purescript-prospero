module Prospero.Types where

import Prelude

import Data.Maybe (Maybe)
import Data.Time.Duration (Seconds)

data GqlTypeKind
  = Scalar
  | Object
  | Interface
  | Union
  | Enum
  | InputObject
  | List
  | NonNull

derive instance Eq GqlTypeKind
derive instance Ord GqlTypeKind

instance Show GqlTypeKind where
  show = case _ of
    Scalar -> "SCALAR"
    Object -> "OBJECT"
    Interface -> "INTERFACE"
    Union -> "UNION"
    Enum -> "ENUM"
    InputObject -> "INPUT_OBJECT"
    List -> "LIST"
    NonNull -> "NON_NULL"

data GqlType
  = NamedType
      { kind :: GqlTypeKind
      , name :: String
      , description :: Maybe String
      , fields :: Array GqlField
      , enumValues :: Array String
      , possibleTypes :: Array String
      , keys :: Array String
      }
  | ListType GqlType
  | NonNullType GqlType

type GqlField =
  { name :: String
  , description :: Maybe String
  , "type" :: GqlType
  , args :: Array GqlInputValue
  , isDeprecated :: Boolean
  , deprecationReason :: Maybe String
  , cost :: Int
  , maxAge :: Maybe Seconds
  , isPrivate :: Boolean
  }

type GqlInputValue =
  { name :: String
  , description :: Maybe String
  , "type" :: GqlType
  , defaultValue :: Maybe String
  }
