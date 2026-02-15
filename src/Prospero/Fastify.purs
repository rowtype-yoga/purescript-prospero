module Prospero.Fastify
  ( graphqlHandler
  , serveGraphQL
  ) where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Foreign (unsafeToForeign)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.ResponseValue (foreignToResponseValue, responseValueToForeign)
import Prospero.RootResolver (Schema)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om)

graphqlHandler
  :: forall ctx errs gql
   . Schema ctx errs gql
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

serveGraphQL
  :: forall ctx errs gql
   . Schema ctx errs gql
  -> (forall a. Om ctx errs a -> Aff a)
  -> F.Fastify
  -> Effect Unit
serveGraphQL schema run server =
  F.post (F.RouteURL "/graphql") (graphqlHandler schema run) server
