module Prospero.Tracing
  ( apolloTracing
  ) where

import Prelude

import Data.DateTime.Instant (unInstant)
import Data.Int as Int
import Data.Map as Map
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple.Nested ((/\))
import Effect.Class (liftEffect)
import Effect.Now as Now
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Wrapper (Wrapper(..))

apolloTracing :: forall ctx errs. Wrapper ctx errs
apolloTracing = WrapOverall \inner queryStr -> do
  startTime <- Now.now # liftEffect
  resp <- inner queryStr
  endTime <- Now.now # liftEffect
  let startMs = un Milliseconds (unInstant startTime)
  let endMs = un Milliseconds (unInstant endTime)
  let durationNs = Int.round ((endMs - startMs) * 1000000.0)
  let
    tracing = ObjectValue
      ( Map.fromFoldable
          [ "version" /\ IntValue 1
          , "duration" /\ IntValue durationNs
          , "execution" /\ ObjectValue
              ( Map.fromFoldable
                  [ "resolvers" /\ ListValue []
                  ]
              )
          ]
      )
  pure (resp { extensions = Map.insert "tracing" tracing resp.extensions })
