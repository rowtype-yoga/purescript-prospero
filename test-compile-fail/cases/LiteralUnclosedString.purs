-- EXPECT: Unclosed string literal in argument
module Test.CompileFail.LiteralUnclosedString where

import Prelude
import Prospero.Client as Client
import Prospero.Gql.Query (Query) as Gql
import Effect.Aff (Aff)

type Q = { character :: Gql.Query { name :: String } { name :: String } }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @"character(name: \"hello) { name }" "" {}
  pure unit
