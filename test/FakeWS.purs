module Test.FakeWS
  ( mkFakeWS
  , fakeSent
  ) where

import Effect (Effect)
import Prospero.WebSocket (WebSocket)

foreign import mkFakeWS :: Effect WebSocket
foreign import fakeSent :: WebSocket -> Effect (Array String)
