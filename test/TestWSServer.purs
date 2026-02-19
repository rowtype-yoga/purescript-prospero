module Test.TestWSServer
  ( WSServer
  , startWSServer
  , closeWSServer
  , wsServerUrl
  ) where

import Prelude

import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Aff.Compat (EffectFnAff, fromEffectFnAff)
import Prospero.WebSocket (WebSocket)

foreign import data WSServer :: Type

foreign import startWSServerImpl :: (WebSocket -> Effect Unit) -> EffectFnAff WSServer
foreign import closeWSServerImpl :: WSServer -> Effect Unit
foreign import wsServerUrlImpl :: WSServer -> String

startWSServer :: (WebSocket -> Effect Unit) -> Aff WSServer
startWSServer = fromEffectFnAff <<< startWSServerImpl

closeWSServer :: WSServer -> Effect Unit
closeWSServer = closeWSServerImpl

wsServerUrl :: WSServer -> String
wsServerUrl = wsServerUrlImpl
