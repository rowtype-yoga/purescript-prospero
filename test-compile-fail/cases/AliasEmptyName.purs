-- EXPECT: Expected alias name before ':'
module Test.CompileFail.AliasEmptyName where

import Prelude
import Prospero.Client as Client
import Prospero.Gql.Query (Query) as Gql
import Effect.Aff (Aff)

type Q = { name :: String }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @": name" "" {}
  pure unit
