module Prospero.GraphQLWS
  ( handleGraphQLWS
  , SubscriptionHandler
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Foldable (traverse_)
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Prospero.Resolver (class Resolver)
import Effect.Class (class MonadEffect, liftEffect)
import Ref.Lifted as Ref
import Control.Monad.Except (runExcept)
import Data.Either (hush) as Either
import Foreign.Object as Object
import Prospero.Execution (Selection(..))
import Prospero.GraphQLError as GE
import Prospero.InputValue (InputValue(..))
import Prospero.Parser (parseOperation)
import Prospero.Parser.AST (OperationType(..))
import Prospero.ResponseValue (ResponseValue(..), foreignToResponseValue, responseValueToForeign)
import Prospero.RootResolver (GraphQL, executeOperation)
import Prospero.WebSocket as WS
import Yoga.JSON (parseJSON, writeJSON)

type SubscriptionHandler =
  { fieldName :: String
  , selections :: Array Selection
  , send :: ResponseValue -> Effect Unit
  }
  -> Effect (Effect Unit)

handleGraphQLWS
  :: forall m gql
   . MonadEffect m
  => Resolver m
  => GraphQL m gql
  -> (m Unit -> Effect Unit)
  -> SubscriptionHandler
  -> WS.WebSocket
  -> Effect { onMessage :: String -> Effect Unit, onClose :: Effect Unit }
handleGraphQLWS schema launch onSubscribe ws = do
  subs <- Ref.new (Map.empty :: Map.Map String (Effect Unit))
  pure
    { onMessage: \msg ->
        case parseMessage msg of
          Just ConnectionInit ->
            WS.send ws (writeJSON { "type": "connection_ack" })
          Just Ping ->
            WS.send ws (writeJSON { "type": "pong" })
          Just (Subscribe id payload) ->
            handleSubscribe schema launch onSubscribe ws subs id payload
          Just (Complete id) -> do
            currentSubs <- Ref.read subs
            case Map.lookup id currentSubs of
              Just unsub -> do
                unsub
                Ref.modify (Map.delete id) subs
              Nothing -> pure unit
          Nothing -> pure unit
    , onClose: do
        currentSubs <- Ref.read subs
        traverse_ identity (Map.values currentSubs)
        Ref.write Map.empty subs
    }

handleSubscribe
  :: forall m gql
   . MonadEffect m
  => Resolver m
  => GraphQL m gql
  -> (m Unit -> Effect Unit)
  -> SubscriptionHandler
  -> WS.WebSocket
  -> Ref.Ref (Map.Map String (Effect Unit))
  -> String
  -> { query :: String, variables :: Maybe (Map.Map String InputValue) }
  -> Effect Unit
handleSubscribe schema launch onSubscribe ws subs id payload = do
  let
    vars = case payload.variables of
      Nothing -> Map.empty
      Just v -> v
  case parseOperation payload.query vars of
    Left err ->
      WS.send ws (encodeError id err)
    Right op -> case op.operationType of
      Subscription -> case op.selections of
        [ sel ] -> do
          unsub <- onSubscribe
            { fieldName: selFieldName sel
            , selections: selChildren sel
            , send: \value -> do
                let resp = ObjectValue (Object.fromFoldable [ selFieldName sel /\ value ])
                WS.send ws (encodeNext id resp)
            }
          Ref.modify (Map.insert id unsub) subs
        _ ->
          WS.send ws (encodeError id "Subscription must select exactly one field")
      _ -> launch do
        result <- executeOperation schema op
        let resp = GE.responseToResponseValue (GE.mkResponse result)
        liftEffect $ WS.send ws (encodeNext id resp)
        liftEffect $ WS.send ws (encodeComplete id)

-- Message types

data ClientMessage
  = ConnectionInit
  | Subscribe String { query :: String, variables :: Maybe (Map.Map String InputValue) }
  | Complete String
  | Ping

-- Helpers

selFieldName :: Selection -> String
selFieldName = case _ of
  Field fi _ -> fi.fieldName
  FieldWithArgs fi _ _ -> fi.fieldName

selChildren :: Selection -> Array Selection
selChildren = case _ of
  Field _ sels -> sels
  FieldWithArgs _ _ sels -> sels

parseMessage :: String -> Maybe ClientMessage
parseMessage str = do
  parsed <- foreignToResponseValue <$> (Either.hush (runExcept (parseJSON str)))
  case parsed of
    ObjectValue m -> do
      msgType <- case Object.lookup "type" m of
        Just (StringValue t) -> Just t
        _ -> Nothing
      case msgType of
        "connection_init" -> Just ConnectionInit
        "ping" -> Just Ping
        "subscribe" -> do
          id <- case Object.lookup "id" m of
            Just (StringValue i) -> Just i
            _ -> Nothing
          payload <- case Object.lookup "payload" m of
            Just (ObjectValue p) -> do
              q <- case Object.lookup "query" p of
                Just (StringValue s) -> Just s
                _ -> Nothing
              let
                vars = case Object.lookup "variables" p of
                  Just (ObjectValue vs) -> Just (Map.fromFoldable (Object.toUnfoldable (map responseToInput vs) :: Array _))
                  _ -> Nothing
              Just { query: q, variables: vars }
            _ -> Nothing
          Just (Subscribe id payload)
        "complete" -> do
          id <- case Object.lookup "id" m of
            Just (StringValue i) -> Just i
            _ -> Nothing
          Just (Complete id)
        _ -> Nothing
    _ -> Nothing

responseToInput :: ResponseValue -> InputValue
responseToInput = case _ of
  StringValue s -> InputString s
  IntValue i -> InputInt i
  NumberValue n -> InputNumber n
  BooleanValue b -> InputBoolean b
  EnumValue s -> InputEnum s
  NullValue -> InputNull
  ListValue vs -> InputList (map responseToInput vs)
  ObjectValue m -> InputObject (Map.fromFoldable (Object.toUnfoldable (map responseToInput m) :: Array _))

-- JSON encoding

encodeNext :: String -> ResponseValue -> String
encodeNext id payload = writeJSON
  { "type": "next"
  , id
  , payload: responseValueToForeign payload
  }

encodeError :: String -> String -> String
encodeError id msg = writeJSON
  { "type": "error"
  , id
  , payload: [ { message: msg } ]
  }

encodeComplete :: String -> String
encodeComplete id = writeJSON { "type": "complete", id }
