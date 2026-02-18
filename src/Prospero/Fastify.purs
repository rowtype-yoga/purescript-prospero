module Prospero.Fastify
  ( graphqlHandler
  , graphqlGetHandler
  , serveGraphQL
  , runSimple
  , SimpleErrs
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (throwException)
import Effect.Exception as Exn
import Control.Monad.Except (runExcept)
import Foreign (Foreign, unsafeToForeign, readString)
import Foreign.Object as FO
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.ResponseValue (foreignToResponseValue, responseValueToForeign)
import Prospero.RootResolver (GraphQL)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, runOm)

graphqlHandler
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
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
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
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

serveGraphQL
  :: forall ctx errs gql
   . GraphQL ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> F.Fastify
  -> Effect Unit
serveGraphQL schema run server = do
  F.post (F.RouteURL "/graphql") (graphqlHandler schema run) server
  F.get (F.RouteURL "/graphql") (graphqlGetHandler schema run) server

type SimpleErrs = (argumentCoercion :: String)

runSimple :: forall a. Om {} SimpleErrs a -> Aff a
runSimple = runOm {}
  { exception: \err -> liftEffect (throwException err)
  , argumentCoercion: \msg -> liftEffect (throwException (Exn.error msg))
  }
