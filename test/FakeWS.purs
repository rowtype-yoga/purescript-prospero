module Test.FakeWS
  ( FakeWS
  , mkFakeWS
  , sentMessages
  ) where

import Prelude

import Effect (Effect)
import Effect.Ref as Ref
import Prospero.WebSocket (WebSocket, fromCallbacks)

type FakeWS =
  { ws :: WebSocket
  , sentMessages :: Effect (Array String)
  }

mkFakeWS :: Effect FakeWS
mkFakeWS = do
  sent <- Ref.new []
  let ws = fromCallbacks (\msg -> Ref.modify_ (_ <> [ msg ]) sent) (pure unit)
  pure { ws, sentMessages: Ref.read sent }

sentMessages :: FakeWS -> Effect (Array String)
sentMessages = _.sentMessages
