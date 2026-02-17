module Prospero.Upload
  ( Upload(..)
  , registerMultipart
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Newtype (class Newtype)
import Effect (Effect)
import Foreign (Foreign)
import Prospero.InputValue (class FromInputValue, InputValue(..), InputError(..))
import Prospero.Metadata (class IsGql, Scalar)
import Yoga.Fastify.Fastify as F

-- | Upload scalar for GraphQL file uploads.
-- | At the schema level, Upload is a String scalar (filename).
-- | Actual file data is injected by the multipart HTTP handler.
newtype Upload = Upload String

derive instance Newtype Upload _
instance IsGql Scalar "Upload" Upload
instance FromInputValue Upload where
  fromInputValue = case _ of
    InputString s -> Right (Upload s)
    v -> Left (TypeMismatch { expected: "Upload", got: v })

-- | File metadata returned by multipart parsing
type UploadedFile =
  { filename :: String
  , mimetype :: String
  , buffer :: Foreign
  }

foreign import registerMultipart :: F.Fastify -> Effect Unit
