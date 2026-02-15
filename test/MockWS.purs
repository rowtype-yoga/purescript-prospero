module Test.MockWS
  ( mkMockWS
  , mockSent
  , mockReceive
  , mockClose
  ) where

import Prelude

import Effect (Effect)
import Prospero.WebSocket (WebSocket)

foreign import mkMockWS :: Effect WebSocket
foreign import mockSent :: WebSocket -> Effect (Array String)
foreign import mockReceive :: WebSocket -> String -> Effect Unit
foreign import mockClose :: WebSocket -> Effect Unit
