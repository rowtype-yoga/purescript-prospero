-- EXPECT: does not exist on type
module Test.CompileFail.NonUnionFragmentSpread where

import Prelude
import Prospero.Client as Client
import Prospero.Gql.Query (Query) as Gql
import Data.Newtype (class Newtype)
import Effect.Aff (Aff)
import Prospero.Metadata (class IsGql, Object)

newtype User = User { name :: String, age :: Int }

derive instance Newtype User _
instance IsGql Object "User" User

type Q = { users :: Gql.Query Unit (Array User) }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @"users { ... on User { name } }" "" {}
  pure unit
