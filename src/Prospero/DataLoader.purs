module Prospero.DataLoader
  ( DataLoader
  , mkDataLoader
  , load
  ) where

import Prelude

import Data.Array as Array
import Data.Map (Map)
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Time.Duration (Milliseconds(..))
import Data.Traversable (traverse_)
import Effect.Aff (Aff, delay, forkAff)
import Effect.Aff.AVar as AVar
import Effect.Class (liftEffect)
import Effect.Ref as Ref

-- | A DataLoader batches and caches individual key lookups.
-- | Create one per request to avoid stale caches across requests.
newtype DataLoader k v = DataLoader
  { batch :: Array k -> Aff (Map k v)
  , cache :: Ref.Ref (Map k (AVar.AVar v))
  , queue :: Ref.Ref (Array { key :: k, var :: AVar.AVar v })
  , scheduled :: Ref.Ref Boolean
  }

-- | Create a new DataLoader with a batch function.
mkDataLoader :: forall k v. Ord k => (Array k -> Aff (Map k v)) -> Aff (DataLoader k v)
mkDataLoader batch = liftEffect do
  cache <- Ref.new Map.empty
  queue <- Ref.new []
  scheduled <- Ref.new false
  pure (DataLoader { batch, cache, queue, scheduled })

-- | Load a single key. Batches with other concurrent loads and caches the result.
load :: forall k v. Ord k => DataLoader k v -> k -> Aff v
load dl@(DataLoader r) key = do
  cached <- Ref.read r.cache # liftEffect
  case Map.lookup key cached of
    Just avar -> AVar.read avar
    Nothing -> do
      avar <- AVar.empty
      Ref.modify_ (Map.insert key avar) r.cache # liftEffect
      Ref.modify_ (_ <> [ { key, var: avar } ]) r.queue # liftEffect
      ensureScheduled dl
      AVar.read avar

ensureScheduled :: forall k v. Ord k => DataLoader k v -> Aff Unit
ensureScheduled dl@(DataLoader r) = do
  alreadyScheduled <- Ref.read r.scheduled # liftEffect
  unless alreadyScheduled do
    Ref.write true r.scheduled # liftEffect
    void $ forkAff do
      delay (Milliseconds 0.0)
      dispatch dl

dispatch :: forall k v. Ord k => DataLoader k v -> Aff Unit
dispatch (DataLoader r) = do
  items <- Ref.read r.queue # liftEffect
  Ref.write [] r.queue # liftEffect
  Ref.write false r.scheduled # liftEffect
  unless (Array.null items) do
    let keys = map _.key items
    results <- r.batch keys
    traverse_ (fill results) items
  where
  fill results item = case Map.lookup item.key results of
    Just val -> AVar.put val item.var
    Nothing -> pure unit
