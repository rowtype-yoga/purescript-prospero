module Test.TestWSServer
  ( WSServer
  , startWSServer
  , closeWSServer
  , wsServerUrl
  ) where

import Prelude

import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Ref as Ref
import Effect.Uncurried (mkEffectFn1, mkEffectFn2)
import Foreign (Foreign)
import Prospero.WebSocket (WebSocket)
import Unsafe.Coerce (unsafeCoerce)
import Yoga.Bun.HTTP as Bun

type WSServer =
  { url :: String
  , close :: Aff Unit
  }

type WSCallbacks =
  { onMessage :: String -> Effect Unit
  , onClose :: Effect Unit
  }

startWSServer
  :: (WebSocket -> Effect WSCallbacks)
  -> Effect WSServer
startWSServer onConnection = do
  callbacksRef <- Ref.new (Nothing :: _ WSCallbacks)
  server <- Bun.serve
    { port: 0
    , fetch: unsafeCoerce (mkEffectFn2 fetchWithUpgrade)
    , websocket:
        { open: mkEffectFn1 \bws -> do
            cbs <- onConnection (unsafeCoerce bws)
            Ref.write (Just cbs) callbacksRef
        , message: mkEffectFn2 \_ msg -> do
            mcbs <- Ref.read callbacksRef
            case mcbs of
              Just cbs -> cbs.onMessage (unsafeCoerce msg)
              _ -> pure unit
        , close: mkEffectFn2 \_ _ -> do
            mcbs <- Ref.read callbacksRef
            case mcbs of
              Just cbs -> cbs.onClose
              _ -> pure unit
        }
    }
  pure
    { url: "ws://localhost:" <> show server.port
    , close: server.stop Bun.ForceTerminateAllOpenConnections
    }
  where
  fetchWithUpgrade :: Foreign -> Foreign -> Effect Foreign
  fetchWithUpgrade req srv = do
    _ <- (unsafeCoerce srv :: { upgrade :: Foreign -> Effect Boolean }).upgrade req
    pure (unsafeCoerce unit)

closeWSServer :: WSServer -> Aff Unit
closeWSServer = _.close

wsServerUrl :: WSServer -> String
wsServerUrl = _.url
