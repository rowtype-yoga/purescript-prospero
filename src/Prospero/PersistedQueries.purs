module Prospero.PersistedQueries
  ( PersistedQueryCache
  , mkCache
  , persistedQueries
  ) where

import Prelude

import Data.Map as Map
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Prospero.Crypto (sha256)
import Prospero.GraphQLError (GraphQLResponse, mkErrorResponse, mkError)
import Prospero.Http (GraphQLRequest)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (Schema)
import Yoga.Om (Om)

type PersistedQueryCache = Ref.Ref (Map.Map String String)

mkCache :: Effect PersistedQueryCache
mkCache = Ref.new Map.empty

persistedQueries
  :: forall ctx errs gql
   . PersistedQueryCache
  -> (Schema ctx errs gql -> GraphQLRequest -> Om ctx errs GraphQLResponse)
  -> Schema ctx errs gql
  -> GraphQLRequest
  -> ResponseValue
  -> Om ctx errs GraphQLResponse
persistedQueries cache execute schema req extensions = do
  let hash = extractHash extensions
  case hash of
    Nothing -> execute schema req
    Just h -> case req.query of
      "" -> lookupAndExecute h
      queryStr -> do
        let actual = sha256 queryStr
        if actual /= h then pure notFoundResponse
        else do
          liftEffect $ Ref.modify_ (Map.insert h queryStr) cache
          execute schema req
  where
  lookupAndExecute h = do
    cached <- Ref.read cache # liftEffect
    case Map.lookup h cached of
      Just queryStr -> execute schema (req { query = queryStr })
      Nothing -> pure notFoundResponse

  notFoundResponse = mkErrorResponse
    [ (mkError "PersistedQueryNotFound")
        { extensions = Map.singleton "code" (StringValue "PERSISTED_QUERY_NOT_FOUND") }
    ]

extractHash :: ResponseValue -> Maybe String
extractHash = case _ of
  ObjectValue m -> case Map.lookup "persistedQuery" m of
    Just (ObjectValue pq) -> case Map.lookup "sha256Hash" pq of
      Just (StringValue h) -> Just h
      _ -> Nothing
    _ -> Nothing
  _ -> Nothing
