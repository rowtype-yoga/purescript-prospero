-- | Prospero on Go: a schema whose resolvers run in `Mog`, served at `/graphql` by a
-- | yoga-http-mog server next to its typed REST routes, and graphql-ws subscriptions on a
-- | go-websocket connection.
module Prospero.GoHTTP
  ( serveGraphQL
  , serveGraphQLWith
  , GraphQLOptions
  , defaultGraphQLOptions
  , graphQLWebSocket
  , RequestHeaders
  , REQUEST_HEADERS
  , ResponseHeaders
  , RESPONSE_HEADERS
  ) where

import Prelude

import Control.Monad.Except (runExcept)
import Data.Either (Either(..), either, hush)
import Data.Maybe (Maybe(..), maybe)
import Data.String (Pattern(..), contains)
import Data.Variant (Variant)
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Exception (Error, message)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Foreign (Foreign, readString, unsafeToForeign)
import Foreign.Object as Object
import Go.IO (IO, catch, forkIO, launchIO_)
import Go.IO.Chan (Chan, newBufferedChan)
import Go.IO.Chan as Chan
import Go.IO.Context (Context)
import Go.IO.Internal (IO(..))
import Go.Net.HTTP (Response)
import Go.Net.WebSocket (CloseReason(..), Connection, Message(..), Subprotocol(..), accept, connectionContext, defaultAcceptOptions, normalClosure)
import Go.Net.WebSocket as Socket
import Prim.Row as Row
import Prospero.Failure (class FailureMessage, failureMessage)
import Prospero.GraphQLError (GraphQLResponse)
import Prospero.GraphQLError as GE
import Prospero.GraphQLWS (SubscriptionHandler, handleGraphQLWS)
import Prospero.Sandbox (sandboxPage)
import Prospero.Http (GraphQLRequest)
import Prospero.Http as Http
import Prospero.ResponseValue (ResponseValue, foreignToResponseValue)
import Prospero.RootResolver (GraphQL)
import Prospero.WebSocket as WebSocket
import Record as Record
import Type.Proxy (Proxy(..))
import Yoga.HTTP.Mog (BodyKind(..), RequestHandle, Server, addRoute)
import Yoga.HTTP.Mog.Server (Reply, ReplyBody(..), requestBody, requestContext, requestCookies, requestHeader, requestQuery, sendingIO)
import Mog (Mog, runMog)
import Yoga.JSON (parseJSON, writeJSON)

-- | The context resolvers get: the one given to `serveGraphQL` or `graphQLWebSocket`, with the
-- | Go context of the request in `goContext`, its headers and cookies in `requestHeaders`, and in
-- | `responseHeaders` the headers the answer goes out with.
type ResolverContext ctx = { goContext :: Ref Context, requestHeaders :: RequestHeaders, responseHeaders :: ResponseHeaders | ctx }

-- | The headers of the HTTP request a resolver answers, by name, case-insensitively: the
-- | `Authorization` a mutation checks, say, and its cookies by name. Over graphql-ws there are
-- | none: a client sends its credentials in the connection_init payload there.
type RequestHeaders = { header :: String -> Maybe String, cookie :: String -> Maybe String }

type REQUEST_HEADERS r = (requestHeaders :: RequestHeaders | r)

-- | Headers for the HTTP answer to the request a resolver runs in: `set "Set-Cookie" …` from a
-- | `logIn` mutation, say. Setting a name again replaces it. Over graphql-ws there is no HTTP
-- | answer, and setting does nothing.
type ResponseHeaders = { set :: String -> String -> Effect Unit }

type RESPONSE_HEADERS r = (responseHeaders :: ResponseHeaders | r)

-- | Answers GraphQL requests at `POST /graphql` (a JSON body) and `GET /graphql` (the `query` and
-- | `operationName` parameters), and shows Apollo Sandbox, a GraphQL IDE, to a browser that opens `/graphql`. Each
-- | request runs on the goroutine Go serves it on, with the context and a `goContext` of its own
-- | seeded from the request, so spans and cancellation follow the request; the effectful fields of
-- | an object run on goroutines of their own. A failure the resolvers leave unhandled, a variant of
-- | the error row or an exception, becomes a GraphQL error.
serveGraphQL
  :: forall ctx err gql
   . Row.Lacks "goContext" ctx
  => Row.Lacks "requestHeaders" ctx
  => Row.Lacks "responseHeaders" ctx
  => FailureMessage (Failure err)
  => GraphQL (Mog (ResolverContext ctx) err) gql
  -> { | ctx }
  -> Server
  -> Effect Unit
serveGraphQL = serveGraphQLWith defaultGraphQLOptions

-- | How `serveGraphQLWith` serves a schema: whether a browser that opens `/graphql` gets the Sandbox,
-- | and the graphql-ws URL the Sandbox sends subscriptions to, if any.
type GraphQLOptions = { sandbox :: Boolean, subscriptionUrl :: Maybe String }

-- | The Sandbox on, without subscriptions.
defaultGraphQLOptions :: GraphQLOptions
defaultGraphQLOptions = { sandbox: true, subscriptionUrl: Nothing }

-- | `serveGraphQL` with options, e.g. `serveGraphQLWith defaultGraphQLOptions { sandbox = false }`
-- | in production.
serveGraphQLWith
  :: forall ctx err gql
   . Row.Lacks "goContext" ctx
  => Row.Lacks "requestHeaders" ctx
  => Row.Lacks "responseHeaders" ctx
  => FailureMessage (Failure err)
  => GraphQLOptions
  -> GraphQL (Mog (ResolverContext ctx) err) gql
  -> { | ctx }
  -> Server
  -> Effect Unit
serveGraphQLWith options schema context server = do
  addRoute "POST" "/graphql" JSONRequestBody (\request -> answeringPost (executed request) request) server
  addRoute "GET" "/graphql" NoRequestBody answerGet server
  where
  answerGet request
    | options.sandbox && fromABrowser request = sendingIO.reply sandboxReply request
    | otherwise = answeringGet (executed request) request

  sandboxReply = htmlReply (sandboxPage { endpoint: "/graphql", subscriptionUrl: options.subscriptionUrl })

  executed request graphQLRequest = do
    goContext <- (requestContext request >>= Ref.new) # liftEffect
    answerHeaders <- Ref.new Object.empty # liftEffect
    let requestHeaders = { header: \name -> requestHeader name request, cookie: \name -> Object.lookup name (requestCookies request) }
    let responseHeaders = { set: \name value -> Ref.modify_ (Object.insert name value) answerHeaders }
    let resolverContext = context
          # Record.insert (Proxy :: _ "responseHeaders") responseHeaders
          # Record.insert (Proxy :: _ "requestHeaders") requestHeaders
          # Record.insert (Proxy :: _ "goContext") goContext
    outcome <- runMog resolverContext (Http.executeRequest schema graphQLRequest)
      `catch` \thrown -> pure (Right (failedResponse (message thrown)))
    headers <- Ref.read answerHeaders # liftEffect
    pure { response: either (failedResponse <<< failureMessage) identity outcome, headers }

-- | The failures an `Mog` with the error row `err` fails with.
type Failure err = Variant (exception :: Error | err)

failedResponse :: String -> GraphQLResponse
failedResponse problem = GE.mkErrorResponse [ GE.mkError problem ]

-- | A request's GraphQL answer, with the headers its resolvers set.
type Executed = { response :: GraphQLResponse, headers :: Object.Object String }

-- | Answers `POST /graphql`: the request decoded from its JSON body, or a 400 when it doesn't.
answeringPost :: (GraphQLRequest -> IO Executed) -> RequestHandle -> IO Unit
answeringPost execute request = case parsedBody >>= Http.decodeRequest of
  Left problem -> sendingIO.reply (jsonReply 400 (errorBody problem)) request
  Right graphQLRequest -> do
    { response, headers } <- execute graphQLRequest
    sendingIO.reply ((jsonReply 200 (responseBody response)) { headers = headers }) request
  where
  parsedBody = case hush (runExcept (readString (requestBody request))) >>= parsed of
    Nothing -> Left "Missing request body"
    Just body -> Right body
  parsed text = foreignToResponseValue <$> hush (runExcept (parseJSON text))

-- | Answers `GET /graphql`: the `query` and `operationName` parameters, or a 400 without a query.
answeringGet :: (GraphQLRequest -> IO Executed) -> RequestHandle -> IO Unit
answeringGet execute request = case parameter "query" of
  Nothing -> sendingIO.reply (jsonReply 400 (errorBody "Missing query parameter")) request
  Just query -> do
    { response, headers } <- execute { query, operationName: parameter "operationName", variables: Nothing }
    sendingIO.reply ((jsonReply 200 (responseBody response)) { headers = headers }) request
  where
  parameter :: String -> Maybe String
  parameter name = Object.lookup name (requestQuery request) >>= readText

  readText :: Foreign -> Maybe String
  readText = hush <<< runExcept <<< readString

-- | A browser asks for HTML; GraphQL clients that GET ask for JSON or anything.
fromABrowser :: RequestHandle -> Boolean
fromABrowser request = requestHeader "Accept" request
  # maybe false (contains (Pattern "text/html"))

htmlReply :: String -> Reply
htmlReply html =
  { status: 200
  , headers: Object.singleton "content-type" "text/html; charset=utf-8"
  , body: ValueBody (unsafeToForeign html)
  }

jsonReply :: Int -> String -> Reply
jsonReply status json = { status, headers: Object.empty, body: JSONBody json }

responseBody :: GraphQLResponse -> String
responseBody response = writeJSON (GE.responseToResponseValue response :: ResponseValue)

errorBody :: String -> String
errorBody message = writeJSON { errors: [ { message } ] }

-- | A go-http response that takes the request over as a graphql-ws (`graphql-transport-ws`)
-- | connection. Messages are handled in order on the connection's own goroutine, each operation
-- | runs on a goroutine of its own with the context, its `goContext` seeded from the upgrade
-- | request's Go context, and what the schema sends goes out in order from another.
graphQLWebSocket
  :: forall ctx err gql
   . Row.Lacks "goContext" ctx
  => Row.Lacks "requestHeaders" ctx
  => Row.Lacks "responseHeaders" ctx
  => GraphQL (Mog (ResolverContext ctx) err) gql
  -> { | ctx }
  -> SubscriptionHandler
  -> Response
graphQLWebSocket schema context onSubscribe = accept options serveConnection
  where
  options = defaultAcceptOptions { subprotocols = [ Subprotocol "graphql-transport-ws" ] }

  serveConnection :: Connection -> IO Unit
  serveConnection connection = do
    outgoing <- newBufferedChan 64
    _ <- forkIO (sendAll connection outgoing)
    let launch action = launchIO_ (running (connectionContext connection) action)
    callbacks <- handleGraphQLWS schema launch onSubscribe (socketOf connection outgoing) # liftEffect
    receiveAll connection callbacks
    Chan.close outgoing

  running goContext action = do
    reference <- Ref.new goContext # liftEffect
    let resolverContext = context
          # Record.insert (Proxy :: _ "responseHeaders") ignoredHeaders
          # Record.insert (Proxy :: _ "requestHeaders") noHeaders
          # Record.insert (Proxy :: _ "goContext") reference
    void (runMog resolverContext action)

  noHeaders = { header: const Nothing, cookie: const Nothing }

  ignoredHeaders = { set: \_ _ -> pure unit }

  receiveAll :: Connection -> { onMessage :: String -> Effect Unit, onClose :: Effect Unit } -> IO Unit
  receiveAll connection callbacks = do
    received <- Socket.receive connection
    case received of
      Right (Text text) -> do
        callbacks.onMessage text # liftEffect
        receiveAll connection callbacks
      Right (Binary _) -> receiveAll connection callbacks
      Left _ -> callbacks.onClose # liftEffect

-- | Performs an `IO` action right where an `Effect` runs: here, putting a message in the outgoing
-- | channel, which waits only while the sending goroutine is behind by a full buffer.
performed :: IO Unit -> Effect Unit
performed (IO effect) = effect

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
