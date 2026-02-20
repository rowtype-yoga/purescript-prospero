module Test.Example.Types where

import Prelude

import Data.Generic.Rep (class Generic)
import Data.Newtype (class Newtype)
import Data.Variant (Variant)
import Prospero.InputValue (class FromInputValue)
import Prospero.Metadata (class IsGql, Enum, Object, Scalar, Union)
import Prospero.Schema (genericFromInputValue)

-- Enums

data Role = Admin | Editor | Viewer

derive instance Generic Role _
derive instance Eq Role

instance Show Role where
  show Admin = "admin"
  show Editor = "editor"
  show Viewer = "viewer"

instance FromInputValue Role where
  fromInputValue = genericFromInputValue

instance IsGql Enum "Role" Role

-- Custom scalars

newtype Email = Email String

derive instance Newtype Email _
instance IsGql Scalar "Email" Email

-- Object types

newtype User = User
  { name :: String
  , age :: Int
  , email :: Email
  , role :: Role
  }

derive instance Newtype User _
instance IsGql Object "User" User

newtype Post = Post
  { title :: String
  , name :: String
  , author :: String
  }

derive instance Newtype Post _
instance IsGql Object "Post" Post

mkPost :: String -> String -> Post
mkPost title author = Post { title, name: author, author }

-- Unions

newtype SearchResult = SearchResult (Variant ("User" :: User, "Post" :: Post))

derive instance Newtype SearchResult _
instance IsGql Union "SearchResult" SearchResult
