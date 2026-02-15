module Prospero.WebSocket
  ( WebSocketServer
  , WebSocket
  , createWsServer
  , onConnection
  , onMessage
  , onClose
  , send
  ) where

import Prelude

import Effect (Effect)

foreign import data WebSocketServer :: Type
foreign import data WebSocket :: Type

foreign import createWsServerImpl :: { noServer :: Boolean } -> Effect WebSocketServer
foreign import onConnectionImpl :: WebSocketServer -> (WebSocket -> Effect Unit) -> Effect Unit
foreign import onMessageImpl :: WebSocket -> (String -> Effect Unit) -> Effect Unit
foreign import onCloseImpl :: WebSocket -> Effect Unit -> Effect Unit
foreign import sendImpl :: WebSocket -> String -> Effect Unit

createWsServer :: Effect WebSocketServer
createWsServer = createWsServerImpl { noServer: true }

onConnection :: WebSocketServer -> (WebSocket -> Effect Unit) -> Effect Unit
onConnection = onConnectionImpl

onMessage :: WebSocket -> (String -> Effect Unit) -> Effect Unit
onMessage = onMessageImpl

onClose :: WebSocket -> Effect Unit -> Effect Unit
onClose = onCloseImpl

send :: WebSocket -> String -> Effect Unit
send = sendImpl
