module Test.Example.Types where

import Prelude

import Data.Generic.Rep (class Generic)
import Data.Newtype (class Newtype)
import Data.Variant (Variant)
import Prospero.InputValue (class FromInputValue)
import Prospero.Metadata (class IsGql, Enum, Scalar, GqlObject_, GqlUnion_)
import Prospero.Schema (genericFromInputValue)
import Yoga.JSON (class ReadForeign)

-- Scalars

newtype UserName = UserName String
derive instance Newtype UserName _
derive newtype instance Eq UserName
derive newtype instance Show UserName
derive newtype instance ReadForeign UserName
instance IsGql Scalar "String" UserName

newtype Age = Age Int
derive instance Newtype Age _
derive newtype instance Eq Age
derive newtype instance Show Age
derive newtype instance ReadForeign Age
instance IsGql Scalar "Int" Age

newtype UserEmail = UserEmail String
derive instance Newtype UserEmail _
derive newtype instance Eq UserEmail
derive newtype instance Show UserEmail
derive newtype instance ReadForeign UserEmail
instance IsGql Scalar "String" UserEmail

newtype PostTitle = PostTitle String
derive instance Newtype PostTitle _
derive newtype instance Eq PostTitle
derive newtype instance Show PostTitle
derive newtype instance ReadForeign PostTitle
instance IsGql Scalar "String" PostTitle

newtype AuthorName = AuthorName String
derive instance Newtype AuthorName _
derive newtype instance Eq AuthorName
derive newtype instance Show AuthorName
derive newtype instance ReadForeign AuthorName
instance IsGql Scalar "String" AuthorName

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

-- Domain types

type User =
  { name :: UserName
  , age :: Age
  , email :: UserEmail
  , role :: Role
  }

type Post =
  { title :: PostTitle
  , name :: AuthorName
  , author :: AuthorName
  }

mkPost :: String -> String -> Post
mkPost title author = { title: PostTitle title, name: AuthorName author, author: AuthorName author }

-- Schema-level types

type GqlUser = GqlObject_ "User" User
type GqlPost = GqlObject_ "Post" Post
type GqlSearchResult = GqlUnion_ "SearchResult" (Variant ("User" :: GqlUser, "Post" :: GqlPost))
