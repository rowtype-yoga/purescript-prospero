module Prospero.Subscription
  ( EventSource
  , mkEventSource
  , emit
  , subscribe
  ) where

import Prelude

import Data.Foldable (traverse_)
import Data.Map as Map
import Effect (Effect)
import Effect.Class (class MonadEffect, liftEffect)
import Ref.Lifted as Ref

-- | An EventSource emits values to subscribers.
newtype EventSource a = EventSource
  { listeners :: Ref.Ref (Map.Map Int (a -> Effect Unit))
  , nextId :: Ref.Ref Int
  }

-- | Create a new EventSource.
mkEventSource :: forall a m. MonadEffect m => m (EventSource a)
mkEventSource = do
  listeners <- Ref.new Map.empty
  nextId <- Ref.new 0
  pure (EventSource { listeners, nextId })

-- | Emit a value to all current subscribers.
emit :: forall a m. MonadEffect m => EventSource a -> a -> m Unit
emit (EventSource es) value = do
  ls <- Ref.read es.listeners
  traverse_ (\f -> f value # liftEffect) ls

-- | Subscribe to an EventSource. Returns an unsubscribe effect.
subscribe :: forall a m. MonadEffect m => EventSource a -> (a -> Effect Unit) -> m (Effect Unit)
subscribe (EventSource es) listener = do
  id <- Ref.modifyAndRead (_ + 1) es.nextId
  Ref.modify (Map.insert id listener) es.listeners
  pure (Ref.modify (Map.delete id) es.listeners)
