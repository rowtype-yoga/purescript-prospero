module Test.MockWS
  ( mkMockWS
  , mockSent
  ) where

import Effect (Effect)
import Prospero.WebSocket (WebSocket)

foreign import mkMockWS :: Effect WebSocket
foreign import mockSent :: WebSocket -> Effect (Array String)
