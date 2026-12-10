module Prospero.Fastify
  ( serveGraphQL
  , runServeGraphQL
  , runSimple
  , simpleHandlers
  , SimpleErrs
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Variant (class VariantMatchCases)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Control.Monad.Except (runExcept)
import Foreign (Foreign, unsafeToForeign, readString)
import Foreign.Object as FO
import Prim.RowList (class RowToList)
import Prim.Row (class Union)
import Prospero.GraphQLError (GraphQLResponse)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.ResponseValue (foreignToResponseValue, responseValueToForeign)
import Prospero.RootResolver (GraphQL)
import Yoga.Fastify.Fastify as F
import Record.Studio (class Keys)
import Record.Studio.Shrink (shrink)
import Yoga.Om (Om, ask, runOm)

serveGraphQL
  :: forall ctxRow errs gql r rl err_ outerRow extra errs'
   . RowToList (exception :: Error -> Aff GraphQLResponse | r) rl
  => VariantMatchCases rl err_ (Aff GraphQLResponse)
  => Union err_ () (exception :: Error | errs)
  => Union ctxRow extra outerRow
  => Keys ctxRow
  => GraphQL (Om { | ctxRow } errs) gql
  -> { exception :: Error -> Aff GraphQLResponse | r }
  -> F.Fastify
  -> Om { | outerRow } errs' Unit
serveGraphQL schema handlers server = do
  ctx <- ask <#> shrink
  runServeGraphQL schema ctx handlers server # liftEffect

runServeGraphQL
  :: forall ctx errs gql r rl err_
   . RowToList (exception :: Error -> Aff GraphQLResponse | r) rl
  => VariantMatchCases rl err_ (Aff GraphQLResponse)
  => Union err_ () (exception :: Error | errs)
  => GraphQL (Om ctx errs) gql
  -> ctx
  -> { exception :: Error -> Aff GraphQLResponse | r }
  -> F.Fastify
  -> Effect Unit
runServeGraphQL schema ctx handlers server = do
  let run om = runOm ctx handlers om
  F.post (F.RouteURL "/graphql") (graphqlHandler schema run) server
  F.get (F.RouteURL "/graphql") (graphqlGetHandler schema run) server

graphqlHandler
  :: forall ctx errs gql
   . GraphQL (Om ctx errs) gql
  -> (Om ctx errs GraphQLResponse -> Aff GraphQLResponse)
  -> F.RouteHandler
graphqlHandler schema run req reply = do
  bodyForeign <- F.body req # liftEffect
  case bodyForeign of
    Nothing -> do
      _ <- F.status (F.StatusCode 400) reply # liftEffect
      F.sendJson (unsafeToForeign { errors: [ { message: "Missing request body" } ] }) reply
    Just b -> case Http.decodeRequest (foreignToResponseValue b) of
      Left err -> do
        _ <- F.status (F.StatusCode 400) reply # liftEffect
        F.sendJson (unsafeToForeign { errors: [ { message: err } ] }) reply
      Right req' -> do
        resp <- run $ Http.executeRequest schema req'
        F.sendJson (responseValueToForeign (GE.responseToResponseValue resp)) reply

graphqlGetHandler
  :: forall ctx errs gql
   . GraphQL (Om ctx errs) gql
  -> (Om ctx errs GraphQLResponse -> Aff GraphQLResponse)
  -> F.RouteHandler
graphqlGetHandler schema run req reply = do
  qs <- F.query req # liftEffect
  case readForeignString =<< FO.lookup "query" qs of
    Nothing -> do
      _ <- F.status (F.StatusCode 400) reply # liftEffect
      F.sendJson (unsafeToForeign { errors: [ { message: "Missing query parameter" } ] }) reply
    Just queryStr -> do
      let operationName = readForeignString =<< FO.lookup "operationName" qs
      let gqlReq = { query: queryStr, operationName, variables: Nothing }
      resp <- run $ Http.executeRequest schema gqlReq
      F.sendJson (responseValueToForeign (GE.responseToResponseValue resp)) reply

readForeignString :: Foreign -> Maybe String
readForeignString f = case runExcept (readString f) of
  Left _ -> Nothing
  Right s -> Just s

type SimpleErrs = (wrongArgumentType :: String)

simpleHandlers :: forall a. { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a }
simpleHandlers =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  }

runSimple :: forall a. Om {} SimpleErrs a -> Aff a
runSimple = runOm {} simpleHandlers
