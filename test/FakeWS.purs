module Test.FakeWS
  ( FakeWS
  , mkFakeWS
  , sentMessages
  ) where

import Prelude

import Effect (Effect)
import Effect.Ref as Ref
import Effect.Uncurried (mkEffectFn1)
import Prospero.WebSocket (WebSocket)
import Unsafe.Coerce (unsafeCoerce)

type FakeWS =
  { ws :: WebSocket
  , sentMessages :: Effect (Array String)
  }

mkFakeWS :: Effect FakeWS
mkFakeWS = do
  sent <- Ref.new []
  let
    ws = unsafeCoerce
      { send: mkEffectFn1 \(msg :: String) -> Ref.modify (_ <> [ msg ]) sent
      , close: pure unit :: Effect Unit
      }
  pure { ws, sentMessages: Ref.read sent }

sentMessages :: FakeWS -> Effect (Array String)
sentMessages = _.sentMessages
