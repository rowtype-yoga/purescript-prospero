-- | `Bench.Core` with only the `IO` resolvers, for a CPU profile of them alone.
module Bench.CoreIO where

import Prelude

import Bench.Core (ioSchema, request, timedIn)
import Effect (Effect)
import Effect.Ref as Ref
import Go.IO (launchIO_)

main :: Effect Unit
main = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  launchIO_ (timedIn (request (ioSchema users)))
