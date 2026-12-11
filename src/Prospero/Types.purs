module Prospero.Types where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe)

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
  , maxAge :: Maybe Int
  , isPrivate :: Boolean
  }

type GqlInputValue =
  { name :: String
  , description :: Maybe String
  , "type" :: GqlType
  , defaultValue :: Maybe String
  }

-- | Whether a named type only refers to an object or interface type written out elsewhere in the
-- | schema, as an object type does inside its own fields: such a reference has no fields, and an
-- | object type always has some.
isReference :: forall r. { kind :: GqlTypeKind, fields :: Array GqlField | r } -> Boolean
isReference { kind, fields } = (kind == Object || kind == Interface) && Array.null fields
