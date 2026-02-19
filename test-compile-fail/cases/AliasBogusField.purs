-- EXPECT: does not exist on type
module Test.CompileFail.AliasBogusField where

import Prelude
import Prospero.Client as Client
import Prospero.Gql.Query (Query) as Gql
import Effect.Aff (Aff)

type Q = { name :: String }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @"n: bogus" "" {}
  pure unit
