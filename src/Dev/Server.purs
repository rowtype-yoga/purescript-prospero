module Dev.Server where

import Prelude

import Data.Maybe (Maybe(..))
import Dev.Schema (Queries, alice, bob)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class.Console (log)
import Prospero.RootResolver (Schema, makeSchema)
import Prospero.Fastify (startSimple)

main :: Effect Unit
main = launchAff_ do
  _ <- startSimple { port: 4000 } schema
  log "Server running on http://localhost:4000/graphql"

schema :: forall ctx errs gql. Schema ctx errs gql
schema = makeSchema @Queries
  { hello: pure "world"
  , characters: pure [ alice, bob ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        _ -> Nothing
  }
