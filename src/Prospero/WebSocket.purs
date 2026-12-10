module Prospero.WebSocket
  ( WebSocket
  , fromCallbacks
  , send
  , close
  ) where

import Prelude

import Effect (Effect)

foreign import data WebSocket :: Type

-- | A connection made from how to send a text message on it and how to close it, for a server
-- | adapter or a test to hand to `Prospero.GraphQLWS.handleGraphQLWS`.
foreign import fromCallbacks :: (String -> Effect Unit) -> Effect Unit -> WebSocket

foreign import sendImpl :: WebSocket -> String -> Effect Unit
foreign import closeImpl :: WebSocket -> Effect Unit

send :: WebSocket -> String -> Effect Unit
send = sendImpl

close :: WebSocket -> Effect Unit
close = closeImpl
