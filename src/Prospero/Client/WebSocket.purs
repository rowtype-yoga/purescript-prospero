module Prospero.Client.WebSocket
  ( ClientWebSocket
  , connect
  , send
  , close
  ) where

import Prelude

import Effect (Effect)

foreign import data ClientWebSocket :: Type

foreign import connectImpl
  :: String
  -> (ClientWebSocket -> Effect Unit)
  -> (String -> Effect Unit)
  -> Effect Unit
  -> (String -> Effect Unit)
  -> Effect ClientWebSocket
foreign import sendImpl :: ClientWebSocket -> String -> Effect Unit
foreign import closeImpl :: ClientWebSocket -> Effect Unit

connect
  :: String
  -> (ClientWebSocket -> Effect Unit)
  -> (String -> Effect Unit)
  -> Effect Unit
  -> (String -> Effect Unit)
  -> Effect ClientWebSocket
connect = connectImpl

send :: ClientWebSocket -> String -> Effect Unit
send = sendImpl

close :: ClientWebSocket -> Effect Unit
close = closeImpl
