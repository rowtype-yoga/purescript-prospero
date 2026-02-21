module Prospero.Bun
  ( graphqlOptions
  , BunGraphQLOptions
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Effect.Uncurried (mkEffectFn1, mkEffectFn2)
import Foreign (Foreign, unsafeToForeign)
import Promise (Promise)
import Promise.Aff as Promise
import Prospero.GraphQLError as GE
import Prospero.GraphQLWS (SubscriptionHandler, handleGraphQLWS)
import Prospero.Http as Http
import Prospero.ResponseValue (foreignToResponseValue, responseValueToForeign)
import Prospero.RootResolver (GraphQL)
import Prospero.WebSocket (WebSocket)
import Unsafe.Coerce (unsafeCoerce)
import Web.Fetch.Request (Request)
import Web.Fetch.Response (Response)
import Yoga.Bun.HTTP as Bun
import Yoga.JSON (readJSON_)
import Yoga.Om (Om)

type WSCallbacks =
  { onMessage :: String -> Effect Unit
  , onClose :: Effect Unit
  }

type BunGraphQLOptions =
  { fetch :: Foreign
  , websocket ::
      { open :: Foreign
      , message :: Foreign
      , close :: Foreign
      }
  }

graphqlOptions
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> SubscriptionHandler
  -> Effect BunGraphQLOptions
graphqlOptions schema run onSubscribe = do
  callbacksRef <- Ref.new (Nothing :: Maybe WSCallbacks)
  pure
    { fetch: unsafeCoerce (mkEffectFn2 (fetchHandler schema run))
    , websocket:
        { open: unsafeCoerce (mkEffectFn1 (wsOpen schema run onSubscribe callbacksRef))
        , message: unsafeCoerce (mkEffectFn2 (wsMessage callbacksRef))
        , close: unsafeCoerce (mkEffectFn2 (wsClose callbacksRef))
        }
    }

fetchHandler
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> Foreign
  -> Foreign
  -> Effect (Promise Response)
fetchHandler schema run reqF serverF = Promise.fromAff do
  let req = unsafeCoerce reqF :: Request
  let method = Bun.requestMethod req
  if upgradeRequested reqF then liftEffect do
    _ <- upgrade serverF reqF
    pure (unsafeCoerce unit)
  else case method of
    "POST" -> handlePost schema run req
    "GET" -> handleGet schema run req
    _ -> Bun.jsonResponse (unsafeToForeign { errors: [ { message: "Method not allowed" } ] }) { status: 405 } # liftEffect

handlePost
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> Request
  -> Aff Response
handlePost schema run req = do
  text <- Bun.requestText req
  case readJSON_ text of
    Nothing -> Bun.jsonResponse (unsafeToForeign { errors: [ { message: "Invalid JSON body" } ] }) { status: 400 } # liftEffect
    Just (body :: Foreign) -> do
      let rv = foreignToResponseValue body
      case Http.decodeRequest rv of
        Left err -> Bun.jsonResponse (unsafeToForeign { errors: [ { message: err } ] }) { status: 400 } # liftEffect
        Right gqlReq -> do
          resp <- run (Http.executeRequest schema gqlReq)
          Bun.jsonResponse (responseValueToForeign (GE.responseToResponseValue resp)) {} # liftEffect

handleGet
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> Request
  -> Aff Response
handleGet schema run req =
  case Bun.requestSearchParam req "query" of
    Nothing -> Bun.jsonResponse (unsafeToForeign { errors: [ { message: "Missing query parameter" } ] }) { status: 400 } # liftEffect
    Just queryStr -> do
      let operationName = Bun.requestSearchParam req "operationName"
      let gqlReq = { query: queryStr, operationName, variables: Nothing }
      resp <- run (Http.executeRequest schema gqlReq)
      Bun.jsonResponse (responseValueToForeign (GE.responseToResponseValue resp)) {} # liftEffect

wsOpen
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> SubscriptionHandler
  -> Ref.Ref (Maybe WSCallbacks)
  -> Foreign
  -> Effect Unit
wsOpen schema run onSubscribe callbacksRef bws = do
  cbs <- handleGraphQLWS schema run onSubscribe (unsafeCoerce bws :: WebSocket)
  Ref.write (Just cbs) callbacksRef

wsMessage :: Ref.Ref (Maybe WSCallbacks) -> Foreign -> Foreign -> Effect Unit
wsMessage callbacksRef _ msg = do
  mcbs <- Ref.read callbacksRef
  case mcbs of
    Just cbs -> cbs.onMessage (unsafeCoerce msg)
    Nothing -> pure unit

wsClose :: Ref.Ref (Maybe WSCallbacks) -> Foreign -> Foreign -> Effect Unit
wsClose callbacksRef _ _ = do
  mcbs <- Ref.read callbacksRef
  case mcbs of
    Just cbs -> cbs.onClose
    Nothing -> pure unit

upgradeRequested :: Foreign -> Boolean
upgradeRequested reqF = Bun.requestHeader (unsafeCoerce reqF) "upgrade" == Just "websocket"

upgrade :: Foreign -> Foreign -> Effect Boolean
upgrade serverF reqF = (unsafeCoerce serverF).upgrade reqF
