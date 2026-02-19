-- EXPECT: does not exist on type
module Test.CompileFail.AliasNestedBogusField where

import Prelude
import Prospero.Client as Client
import Prospero.GqlQuery (GqlQuery)
import Data.Newtype (class Newtype)
import Effect.Aff (Aff)
import Prospero.Metadata (class IsGql, Object)

newtype User = User { name :: String }

derive instance Newtype User _
instance IsGql Object "User" User

type Q = { users :: GqlQuery Unit (Array User) }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @"users { n: bogus }" "" {}
  pure unit
