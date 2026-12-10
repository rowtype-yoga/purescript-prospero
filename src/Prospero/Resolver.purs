-- | What Prospero needs of the monad that resolvers run in.
module Prospero.Resolver
  ( class Resolver
  , inParallel
  , recover
  ) where

import Prelude

import Control.Monad.Error.Class (class MonadError, catchError)
import Control.Parallel (class Parallel, parSequence)
import Prospero.Failure (class FailureMessage, failureMessage)

-- | A monad resolvers run in: it resolves independent fields at the same time, and a failure in it
-- | can be caught and described in a GraphQL error.
-- |
-- | Every monad that has a `Parallel` applicative and a `MonadError` whose failure Prospero can
-- | describe is one: `Aff` and `Om` on JavaScript, `IO` and `OmIO` on Go.
class Monad m <= Resolver m where
  -- | Runs the actions at the same time and collects their results in order.
  inParallel :: forall a. Array (m a) -> m (Array a)
  -- | Runs the action, and on a failure the handler with the failure's message.
  recover :: forall a. m a -> (String -> m a) -> m a

instance
  ( MonadError failure m
  , FailureMessage failure
  , Parallel parallel m
  , Applicative parallel
  ) =>
  Resolver m where
  inParallel = parSequence
  recover action handle = catchError action (handle <<< failureMessage)
