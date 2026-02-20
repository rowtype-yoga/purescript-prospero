-- EXPECT: Unknown argument
module Test.CompileFail.UnionWrongParam where

import Prelude
import Prospero.Client as Client
import Prospero.GqlQuery (Query) as Gql
import Data.Variant (Variant)
import Data.Newtype (class Newtype)
import Effect.Aff (Aff)
import Prospero.Metadata (class IsGql, Object, Union)

newtype Human = Human { name :: String }

derive instance Newtype Human _
instance IsGql Object "Human" Human

newtype Droid = Droid { name :: String }

derive instance Newtype Droid _
instance IsGql Object "Droid" Droid

newtype SearchResult = SearchResult (Variant ("Human" :: Human, "Droid" :: Droid))

derive instance Newtype SearchResult _
instance IsGql Union "SearchResult" SearchResult

type Q = { search :: Gql.Query { term :: String } (Array SearchResult) }

test :: Aff Unit
test = do
  _ <- Client.runQuery @Q @"search(typo: $term) { ... on Human { name } }" "" { term: "x" }
  pure unit
