-- | Prospero on Go: a schema served at `/graphql` by a yoga-go-http-om server, next to its typed
-- | REST routes, and graphql-ws subscriptions on a go-websocket connection.
module Prospero.GoHTTP
  ( serveGraphQL
  , runServeGraphQL
  , graphQLWS
  ) where

import Prelude

import Control.Monad.Except (runExcept)
import Data.Either (Either(..), hush)
import Data.Maybe (Maybe(..))
import Data.Variant (class VariantMatchCases)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Exception (Error)
import Foreign (Foreign, readString)
import Foreign.Object as Object
import Go.IO (IO, forkIO)
import Go.IO.Chan (Chan, newBufferedChan)
import Go.IO.Chan as Chan
import Go.IO.Internal (IO(..))
import Go.Net.HTTP (Response)
import Go.Net.WebSocket (Connection, Message(..), Subprotocol(..), accept, defaultAcceptOptions, normalClosure, CloseReason(..))
import Go.Net.WebSocket as Socket
import Prim.Row (class Union)
import Prim.RowList (class RowToList)
import Prospero.GraphQLError (GraphQLResponse)
import Prospero.GraphQLError as GE
import Prospero.GraphQLWS (SubscriptionHandler, handleGraphQLWS)
import Prospero.Http as Http
import Prospero.ResponseValue (ResponseValue, foreignToResponseValue)
import Prospero.RootResolver (GraphQL)
import Prospero.WebSocket as WebSocket
import Record.Studio (class Keys)
import Record.Studio.Shrink (shrink)
import Yoga.Go.HTTP.Om (BodyKind(..), RequestHandle, Server, addRouteAff)
import Yoga.Go.HTTP.Om.Server (ReplyBody(..), requestBody, requestQuery, sendingAff)
import Yoga.JSON (parseJSON, writeJSON)
import Yoga.Om (Om, ask, runOm)

-- | Answer GraphQL requests at `POST /graphql` (a JSON body) and `GET /graphql` (the `query` and
-- | `operationName` parameters), with the context taken from the surrounding `Om`, as
-- | `Prospero.Fastify.serveGraphQL` does on Fastify.
serveGraphQL
  :: forall ctxRow errs gql r rl err_ outerRow extra errs'
   . RowToList (exception :: Error -> Aff GraphQLResponse | r) rl
  => VariantMatchCases rl err_ (Aff GraphQLResponse)
  => Union err_ () (exception :: Error | errs)
  => Union ctxRow extra outerRow
  => Keys ctxRow
  => GraphQL { | ctxRow } errs gql
  -> { exception :: Error -> Aff GraphQLResponse | r }
  -> Server
  -> Om { | outerRow } errs' Unit
serveGraphQL schema handlers server = do
  context <- ask <#> shrink
  runServeGraphQL schema context handlers server # liftEffect

runServeGraphQL
  :: forall ctx errs gql r rl err_
   . RowToList (exception :: Error -> Aff GraphQLResponse | r) rl
  => VariantMatchCases rl err_ (Aff GraphQLResponse)
  => Union err_ () (exception :: Error | errs)
  => GraphQL ctx errs gql
  -> ctx
  -> { exception :: Error -> Aff GraphQLResponse | r }
  -> Server
  -> Effect Unit
runServeGraphQL schema context handlers server = do
  addRouteAff "POST" "/graphql" JSONRequestBody (answerPost schema run) server
  addRouteAff "GET" "/graphql" NoRequestBody (answerGet schema run) server
  where
  run :: Om ctx errs GraphQLResponse -> Aff GraphQLResponse
  run = runOm context handlers

answerPost
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (Om ctx errs GraphQLResponse -> Aff GraphQLResponse)
  -> RequestHandle
  -> Aff Unit
answerPost schema run request = case parsedBody >>= Http.decodeRequest of
  Left problem -> reply 400 (errorBody problem) request
  Right graphQLRequest -> do
    response <- run (Http.executeRequest schema graphQLRequest)
    reply 200 (responseBody response) request
  where
  parsedBody = case hush (runExcept (readString (requestBody request))) >>= parsed of
    Nothing -> Left "Missing request body"
    Just body -> Right body
  parsed text = foreignToResponseValue <$> hush (runExcept (parseJSON text))

answerGet
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (Om ctx errs GraphQLResponse -> Aff GraphQLResponse)
  -> RequestHandle
  -> Aff Unit
answerGet schema run request = case parameter "query" of
  Nothing -> reply 400 (errorBody "Missing query parameter") request
  Just query -> do
    response <- run (Http.executeRequest schema { query, operationName: parameter "operationName", variables: Nothing })
    reply 200 (responseBody response) request
  where
  parameter :: String -> Maybe String
  parameter name = Object.lookup name (requestQuery request) >>= readText

  readText :: Foreign -> Maybe String
  readText = hush <<< runExcept <<< readString

reply :: Int -> String -> RequestHandle -> Aff Unit
reply status json = sendingAff.reply { status, headers: Object.empty, body: JSONBody json }

responseBody :: GraphQLResponse -> String
responseBody response = writeJSON (GE.responseToResponseValue response :: ResponseValue)

errorBody :: String -> String
errorBody message = writeJSON { errors: [ { message } ] }

-- | A go-http response that takes the request over as a graphql-ws (`graphql-transport-ws`)
-- | connection, for a `Go.Net.HTTP` handler to answer an upgrade with. Each message is handled on
-- | the event loop, in the order it arrives, and what the schema sends goes out in order from a
-- | goroutine of its own.
graphQLWS
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> SubscriptionHandler
  -> Response
graphQLWS schema run onSubscribe = accept options serveConnection
  where
  options = defaultAcceptOptions { subprotocols = [ Subprotocol "graphql-transport-ws" ] }

  serveConnection :: Connection -> IO Unit
  serveConnection connection = do
    outgoing <- newBufferedChan 64
    _ <- forkIO (sendAll connection outgoing)
    callbacks <- handleGraphQLWS schema run onSubscribe (socketOf connection outgoing) # liftEffect
    receiveAll connection callbacks
    Chan.close outgoing

  socketOf :: Connection -> Chan String -> WebSocket.WebSocket
  socketOf connection outgoing = WebSocket.fromCallbacks (performed <<< Chan.send outgoing) (performed closing)
    where
    closing = void (Socket.close normalClosure (CloseReason "") connection)

  receiveAll :: Connection -> { onMessage :: String -> Effect Unit, onClose :: Effect Unit } -> IO Unit
  receiveAll connection callbacks = do
    received <- Socket.receive connection
    case received of
      Right (Text text) -> do
        onEventLoop (callbacks.onMessage text)
        receiveAll connection callbacks
      Right (Binary _) -> receiveAll connection callbacks
      Left _ -> onEventLoop callbacks.onClose

  sendAll :: Connection -> Chan String -> IO Unit
  sendAll connection outgoing = do
    next <- Chan.receive outgoing
    case next of
      Just text -> do
        _ <- Socket.sendText connection text
        sendAll connection outgoing
      Nothing -> pure unit

-- | Runs an `Effect` as a fiber on the event loop, where Prospero's handlers keep their state.
onEventLoop :: Effect Unit -> IO Unit
onEventLoop effect = launchAff_ (liftEffect effect) # liftEffect

-- | Performs an `IO` action right where an `Effect` runs: here, putting a message in the outgoing
-- | channel, which waits only while the sending goroutine is behind by a full buffer.
performed :: IO Unit -> Effect Unit
performed (IO effect) = effect
