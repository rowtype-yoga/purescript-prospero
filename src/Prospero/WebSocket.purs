module Prospero.WebSocket
  ( WebSocket
  , send
  , close
  ) where

import Prelude

import Effect (Effect)

foreign import data WebSocket :: Type

foreign import sendImpl :: WebSocket -> String -> Effect Unit
foreign import closeImpl :: WebSocket -> Effect Unit

send :: WebSocket -> String -> Effect Unit
send = sendImpl

close :: WebSocket -> Effect Unit
close = closeImpl
