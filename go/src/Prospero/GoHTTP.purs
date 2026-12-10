-- | Prospero on Go: a schema served at `/graphql` by a yoga-go-http-om server, next to its typed
-- | REST routes, and graphql-ws subscriptions on a go-websocket connection.
module Prospero.GoHTTP
  ( serveGraphQLIO
  , serveGraphQLOmIO
  , graphQLWSIO
  , graphQLWSOmIO
  , serveGraphQL
  , runServeGraphQL
  , graphQLWS
  ) where

import Prelude

import Control.Monad.Except (runExcept)
import Data.Either (Either(..), either, hush)
import Data.Maybe (Maybe(..))
import Data.Variant (class VariantMatchCases)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (class MonadEffect, liftEffect)
import Effect.Exception (Error, message)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Foreign (Foreign, readString)
import Foreign.Object as Object
import Go.IO (IO, catch, forkIO, launchIO_)
import Go.IO.Context (Context)
import Go.IO.Chan (Chan, newBufferedChan)
import Go.IO.Chan as Chan
import Go.IO.Internal (IO(..))
import Go.Net.HTTP (Response)
import Go.Net.WebSocket (Connection, Message(..), Subprotocol(..), accept, connectionContext, defaultAcceptOptions, normalClosure, CloseReason(..))
import Go.Net.WebSocket as Socket
import Prim.Row (class Union)
import Prim.Row as Row
import Prospero.Failure (class FailureMessage, failureMessage)
import Prospero.Http (GraphQLRequest)
import Prospero.Resolver (class Resolver)
import Prim.RowList (class RowToList)
import Prospero.GraphQLError (GraphQLResponse)
import Prospero.GraphQLError as GE
import Prospero.GraphQLWS (SubscriptionHandler, handleGraphQLWS)
import Prospero.Http as Http
import Prospero.ResponseValue (ResponseValue, foreignToResponseValue)
import Prospero.RootResolver (GraphQL)
import Prospero.WebSocket as WebSocket
import Record.Studio (class Keys)
import Record as Record
import Record.Studio.Shrink (shrink)
import Type.Proxy (Proxy(..))
import Yoga.Go.HTTP.Om (BodyKind(..), RequestHandle, Server, addRoute, addRouteAff)
import Yoga.Go.HTTP.Om.Server (Reply, ReplyBody(..), Sending, requestBody, requestContext, requestQuery, sendingAff, sendingIO)
import Yoga.Go.HTTP.OmIO (OmIO, runOmIO)
import Yoga.JSON (parseJSON, writeJSON)
import Yoga.Om (Om, ask, runOm)

-- | Answer GraphQL requests at `POST /graphql` (a JSON body) and `GET /graphql` (the `query` and
-- | `operationName` parameters) with resolvers in `IO`: each request runs on the goroutine Go's
-- | `net/http` serves it on, and the effectful fields of an object run on goroutines of their own.
serveGraphQLIO :: forall gql. GraphQL IO gql -> Server -> Effect Unit
serveGraphQLIO = serveGraphQLRunning \_ response -> response

-- | `serveGraphQLIO` with resolvers in `OmIO`. Each request gets the context with a `goContext`
-- | of its own, seeded from the request's Go context, so spans and cancellation follow the
-- | request. A failure the resolvers leave unhandled, a variant of the error row or an exception,
-- | becomes a GraphQL error.
serveGraphQLOmIO
  :: forall ctx err gql
   . Row.Lacks "goContext" ctx
  => GraphQL (OmIO { goContext :: Ref Context | ctx } err) gql
  -> { | ctx }
  -> Server
  -> Effect Unit
serveGraphQLOmIO schema context = serveGraphQLRunning running schema
  where
  running request response = do
    goContext <- (requestContext request >>= Ref.new) # liftEffect
    outcome <- runOmIO (Record.insert (Proxy :: _ "goContext") goContext context) response
    pure (either (failedResponse <<< failureMessage) identity outcome)

-- | Serves `/graphql` with resolvers in `m`, run to `IO` per request by `running`, which also
-- | turns an exception the resolvers throw into a GraphQL error.
serveGraphQLRunning
  :: forall m gql
   . Resolver m
  => (RequestHandle -> m GraphQLResponse -> IO GraphQLResponse)
  -> GraphQL m gql
  -> Server
  -> Effect Unit
serveGraphQLRunning running schema server = do
  addRoute "POST" "/graphql" JSONRequestBody (\request -> answeringPost sendingIO (executed request) request) server
  addRoute "GET" "/graphql" NoRequestBody (\request -> answeringGet sendingIO (executed request) request) server
  where
  executed request graphQLRequest =
    running request (Http.executeRequest schema graphQLRequest) `catch` \thrown ->
      pure (failedResponse (message thrown))

failedResponse :: String -> GraphQLResponse
failedResponse problem = GE.mkErrorResponse [ GE.mkError problem ]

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
  => GraphQL (Om { | ctxRow } errs) gql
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
  => GraphQL (Om ctx errs) gql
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
   . GraphQL (Om ctx errs) gql
  -> (Om ctx errs GraphQLResponse -> Aff GraphQLResponse)
  -> RequestHandle
  -> Aff Unit
answerPost schema run = answeringPost sendingAff (run <<< Http.executeRequest schema)

answerGet
  :: forall ctx errs gql
   . GraphQL (Om ctx errs) gql
  -> (Om ctx errs GraphQLResponse -> Aff GraphQLResponse)
  -> RequestHandle
  -> Aff Unit
answerGet schema run = answeringGet sendingAff (run <<< Http.executeRequest schema)

-- | Answers `POST /graphql`: the request decoded from its JSON body, or a 400 when it doesn't.
answeringPost :: forall n. Monad n => Sending n -> (GraphQLRequest -> n GraphQLResponse) -> RequestHandle -> n Unit
answeringPost sending execute request = case parsedBody >>= Http.decodeRequest of
  Left problem -> sending.reply (jsonReply 400 (errorBody problem)) request
  Right graphQLRequest -> do
    response <- execute graphQLRequest
    sending.reply (jsonReply 200 (responseBody response)) request
  where
  parsedBody = case hush (runExcept (readString (requestBody request))) >>= parsed of
    Nothing -> Left "Missing request body"
    Just body -> Right body
  parsed text = foreignToResponseValue <$> hush (runExcept (parseJSON text))

-- | Answers `GET /graphql`: the `query` and `operationName` parameters, or a 400 without a query.
answeringGet :: forall n. Monad n => Sending n -> (GraphQLRequest -> n GraphQLResponse) -> RequestHandle -> n Unit
answeringGet sending execute request = case parameter "query" of
  Nothing -> sending.reply (jsonReply 400 (errorBody "Missing query parameter")) request
  Just query -> do
    response <- execute { query, operationName: parameter "operationName", variables: Nothing }
    sending.reply (jsonReply 200 (responseBody response)) request
  where
  parameter :: String -> Maybe String
  parameter name = Object.lookup name (requestQuery request) >>= readText

  readText :: Foreign -> Maybe String
  readText = hush <<< runExcept <<< readString

jsonReply :: Int -> String -> Reply
jsonReply status json = { status, headers: Object.empty, body: JSONBody json }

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
   . GraphQL (Om ctx errs) gql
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
    callbacks <- handleGraphQLWS schema (\action -> launchAff_ (run action)) onSubscribe (socketOf connection outgoing) # liftEffect
    receiveAll connection callbacks
    Chan.close outgoing


  receiveAll :: Connection -> { onMessage :: String -> Effect Unit, onClose :: Effect Unit } -> IO Unit
  receiveAll connection callbacks = do
    received <- Socket.receive connection
    case received of
      Right (Text text) -> do
        onEventLoop (callbacks.onMessage text)
        receiveAll connection callbacks
      Right (Binary _) -> receiveAll connection callbacks
      Left _ -> onEventLoop callbacks.onClose


-- | Runs an `Effect` as a fiber on the event loop, where Prospero's handlers keep their state.
onEventLoop :: Effect Unit -> IO Unit
onEventLoop effect = launchAff_ (liftEffect effect) # liftEffect

-- | Performs an `IO` action right where an `Effect` runs: here, putting a message in the outgoing
-- | channel, which waits only while the sending goroutine is behind by a full buffer.
performed :: IO Unit -> Effect Unit
performed (IO effect) = effect

-- | A go-http response that takes the request over as a graphql-ws (`graphql-transport-ws`)
-- | connection with resolvers in `IO`. Messages are handled in order on the connection's own
-- | goroutine, each operation runs on a goroutine of its own, and what the schema sends goes out
-- | in order from another.
graphQLWSIO :: forall gql. GraphQL IO gql -> SubscriptionHandler -> Response
graphQLWSIO schema = graphQLWSRunning schema (\_ action -> action)

-- | `graphQLWSIO` with resolvers in `OmIO`: each operation runs with the context, its `goContext`
-- | seeded from the upgrade request's Go context.
graphQLWSOmIO
  :: forall ctx err gql
   . Row.Lacks "goContext" ctx
  => GraphQL (OmIO { goContext :: Ref Context | ctx } err) gql
  -> { | ctx }
  -> SubscriptionHandler
  -> Response
graphQLWSOmIO schema context = graphQLWSRunning schema running
  where
  running goContext action = do
    reference <- Ref.new goContext # liftEffect
    void (runOmIO (Record.insert (Proxy :: _ "goContext") reference context) action)

graphQLWSRunning
  :: forall m gql
   . MonadEffect m
  => Resolver m
  => GraphQL m gql
  -> (Context -> m Unit -> IO Unit)
  -> SubscriptionHandler
  -> Response
graphQLWSRunning schema running onSubscribe = accept options serveConnection
  where
  options = defaultAcceptOptions { subprotocols = [ Subprotocol "graphql-transport-ws" ] }

  serveConnection :: Connection -> IO Unit
  serveConnection connection = do
    let goContext = connectionContext connection
    outgoing <- newBufferedChan 64
    _ <- forkIO (sendAll connection outgoing)
    let launch action = launchIO_ (running goContext action)
    callbacks <- handleGraphQLWS schema launch onSubscribe (socketOf connection outgoing) # liftEffect
    receiveDirectly connection callbacks
    Chan.close outgoing

  receiveDirectly :: Connection -> { onMessage :: String -> Effect Unit, onClose :: Effect Unit } -> IO Unit
  receiveDirectly connection callbacks = do
    received <- Socket.receive connection
    case received of
      Right (Text text) -> do
        callbacks.onMessage text # liftEffect
        receiveDirectly connection callbacks
      Right (Binary _) -> receiveDirectly connection callbacks
      Left _ -> callbacks.onClose # liftEffect

-- | The socket Prospero's graphql-ws handler sends on: a message goes into the outgoing channel,
-- | which `sendAll` drains on a goroutine of its own.
socketOf :: Connection -> Chan String -> WebSocket.WebSocket
socketOf connection outgoing = WebSocket.fromCallbacks (performed <<< Chan.send outgoing) (performed closing)
  where
  closing = void (Socket.close normalClosure (CloseReason "") connection)

sendAll :: Connection -> Chan String -> IO Unit
sendAll connection outgoing = do
  next <- Chan.receive outgoing
  case next of
    Just text -> do
      _ <- Socket.sendText connection text
      sendAll connection outgoing
    Nothing -> pure unit
