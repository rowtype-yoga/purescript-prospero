-- EXPECT: Unknown argument
module Test.CompileFail.UnionWrongParam where

import Prelude
import Prospero.Client as Client
import Prospero.Gql.Query (Query) as Gql
import Data.Generic.Rep (class Generic)
import Data.Newtype (class Newtype)
import Effect.Aff (Aff)
import Prospero.Metadata (class IsGql, Object, Union)

newtype Human = Human { name :: String }

derive instance Newtype Human _
instance IsGql Object "Human" Human

newtype Droid = Droid { name :: String }

derive instance Newtype Droid _
instance IsGql Object "Droid" Droid

data SearchResult = HumanResult Human | DroidResult Droid

derive instance Generic SearchResult _
instance IsGql Union "SearchResult" SearchResult

type Q = { search :: Gql.Query { term :: String } (Array SearchResult) }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @"search(typo: $term) { ... on Human { name } }" "" { term: "x" }
  pure unit
