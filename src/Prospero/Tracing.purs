module Prospero.Tracing
  ( apolloTracing
  ) where

import Prelude

import Data.Array as Array
import Data.DateTime.Instant (unInstant)
import Data.Int as Int
import Data.Map as Map
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Now as Now
import Effect.Ref as Ref
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.Wrapper (Wrapper(..), FieldWrapper(..))

type ResolverTrace =
  { parentType :: String
  , fieldName :: String
  , startOffset :: Int
  , duration :: Int
  }

traceToResponseValue :: ResolverTrace -> ResponseValue
traceToResponseValue t = ObjectValue
  ( Map.fromFoldable
      [ "path" /\ ListValue [ StringValue t.parentType, StringValue t.fieldName ]
      , "parentType" /\ StringValue t.parentType
      , "fieldName" /\ StringValue t.fieldName
      , "startOffset" /\ IntValue t.startOffset
      , "duration" /\ IntValue t.duration
      ]
  )

apolloTracing :: forall ctx errs. Effect (Array (Wrapper ctx errs))
apolloTracing = do
  tracesRef <- Ref.new ([] :: Array ResolverTrace)
  startRef <- Ref.new 0.0
  pure
    [ WrapOverall \inner queryStr -> do
        startTime <- Now.now # liftEffect
        Ref.write (un Milliseconds (unInstant startTime)) startRef # liftEffect
        Ref.write [] tracesRef # liftEffect
        resp <- inner queryStr
        endTime <- Now.now # liftEffect
        traces <- Ref.read tracesRef # liftEffect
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
                        [ "resolvers" /\ ListValue (map traceToResponseValue traces)
                        ]
                    )
                ]
            )
        pure (resp { extensions = Map.insert "tracing" tracing resp.extensions })
    , WrapField
        ( FieldWrapper \typeName fieldName action -> do
            start <- Now.now # liftEffect
            queryStart <- Ref.read startRef # liftEffect
            result <- action
            end <- Now.now # liftEffect
            let startMs = un Milliseconds (unInstant start)
            let endMs = un Milliseconds (unInstant end)
            let startOffsetNs = Int.round ((startMs - queryStart) * 1000000.0)
            let durationNs = Int.round ((endMs - startMs) * 1000000.0)
            Ref.modify_ (_ <> [ { parentType: typeName, fieldName, startOffset: startOffsetNs, duration: durationNs } ]) tracesRef # liftEffect
            pure result
        )
    ]
