module Prospero.PersistedQueries
  ( PersistedQueryCache
  , mkCache
  , persistedQueries
  ) where

import Prelude

import Data.Map as Map
import Foreign.Object as Object
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Prospero.Crypto (sha256)
import Prospero.GraphQLError (GraphQLResponse, mkErrorResponse, mkError)
import Prospero.Http (GraphQLRequest)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (GraphQL)
import Yoga.Om (Om)

type PersistedQueryCache = Ref.Ref (Map.Map String String)

mkCache :: Effect PersistedQueryCache
mkCache = Ref.new Map.empty

persistedQueries
  :: forall ctx errs gql
   . PersistedQueryCache
  -> (GraphQL ctx errs gql -> GraphQLRequest -> Om ctx errs GraphQLResponse)
  -> GraphQL ctx errs gql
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
        { extensions = Object.singleton "code" (StringValue "PERSISTED_QUERY_NOT_FOUND") }
    ]

extractHash :: ResponseValue -> Maybe String
extractHash = case _ of
  ObjectValue m
    | Just (ObjectValue pq) <- Object.lookup "persistedQuery" m
    , Just (StringValue h) <- Object.lookup "sha256Hash" pq -> Just h
  _ -> Nothing
