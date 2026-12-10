-- | Prospero's request path without HTTP: parse, validate and execute `{ users { id name } }` and
-- | write the response as JSON, many times, to compare per request on Go with resolvers in `Om` on
-- | `Aff` and in `IO`, and with JavaScript (`test/BenchCore.purs`).
module Bench.Core where

import Prelude

import Data.Array as Array
import Data.DateTime.Instant (unInstant)
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype, unwrap)
import Data.Number.Format (fixed, toStringWith)
import Data.String as String
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (class MonadEffect, liftEffect)
import Effect.Console (log)
import Effect.Exception as Exn
import Effect.Now (now)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Go.IO (IO, toAff)
import Prospero (class IsGql, GraphQL, Object)
import Prospero.GraphQLError (GraphQLResponse)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.ResponseValue (ResponseValue)
import Prospero.Resolver (class Resolver)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.JSON (writeJSON)
import Yoga.Om (Om, runOm)

type UserRecord = { id :: Int, name :: String }

newtype User = User UserRecord

derive instance Newtype User _
instance IsGql Object "User" User

type Errs = (wrongArgumentType :: String)

main :: Effect Unit
main = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  launchAff_ do
    timed "Om on Aff" (runOm {} handleErrors <<< request (omSchema users))
    toAff (timedIn (request (ioSchema users)))

-- | `timed` with the whole loop in the monad: for `IO`, every request runs on one goroutine, as on
-- | a server, rather than handed over from `Aff` one at a time.
timedIn :: forall m. MonadEffect m => (Unit -> m String) -> m Unit
timedIn once = do
  first <- once unit
  log ("IO: " <> first) # liftEffect
  _ <- repeat 20000
  started <- now # liftEffect
  total <- repeat 100000
  finished <- now # liftEffect
  let elapsed = unwrap (unInstant finished) - unwrap (unInstant started)
  log ("IO: bytes " <> show total <> ", " <> toStringWith (fixed 2) (elapsed * 1000.0 / 100000.0) <> " µs per request") # liftEffect
  where
  repeat count = go count 0
    where
    go 0 total = pure total
    go remaining total = do
      body <- once unit
      go (remaining - 1) (total + String.length body)

-- | Runs the request 20 000 times to warm up and 100 000 times timed, and prints the time per request.
timed :: String -> (Unit -> Aff String) -> Aff Unit
timed label once = do
  first <- once unit
  log (label <> ": " <> first) # liftEffect
  _ <- repeat 20000
  started <- now # liftEffect
  total <- repeat 100000
  finished <- now # liftEffect
  let elapsed = unwrap (unInstant finished) - unwrap (unInstant started)
  log (label <> ": bytes " <> show total <> ", " <> toStringWith (fixed 2) (elapsed * 1000.0 / 100000.0) <> " µs per request") # liftEffect
  where
  repeat count = go count 0
    where
    go 0 total = pure total
    go remaining total = do
      body <- once unit
      go (remaining - 1) (total + String.length body)

request :: forall m gql. Resolver m => GraphQL m gql -> Unit -> m String
request graphQL _ = Http.executeRequest graphQL { query: "{ users { id name } }", operationName: Nothing, variables: Nothing } <#> written

written :: GraphQLResponse -> String
written response = writeJSON (GE.responseToResponseValue response :: ResponseValue)

omSchema :: forall gql. Ref (Array UserRecord) -> GraphQL (Om {} Errs) gql
omSchema users = mkGraphQLWithMutations (queries users :: Queries (Om {} Errs)) (mutations users :: Mutations (Om {} Errs))

ioSchema :: forall gql. Ref (Array UserRecord) -> GraphQL IO gql
ioSchema users = mkGraphQLWithMutations (queries users :: Queries IO) (mutations users :: Mutations IO)

type Queries m = { users :: m (Array User), user :: { id :: Int } -> m (Maybe User) }

type Mutations m = { addUser :: { name :: String } -> m User }

queries :: forall m. MonadEffect m => Ref (Array UserRecord) -> Queries m
queries users =
    { users: Ref.read users <#> map User # liftEffect
    , user: \{ id } -> Ref.read users <#> (Array.find (\user -> user.id == id) >>> map User) # liftEffect
    }

mutations :: forall m. MonadEffect m => Ref (Array UserRecord) -> Mutations m
mutations users =
  { addUser: \{ name } -> liftEffect do
      stored <- Ref.read users
      let user = { id: Array.length stored + 1, name }
      Ref.write (stored <> [ user ]) users
      pure (User user)
  }

handleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \error -> Exn.throwException error # liftEffect
  , wrongArgumentType: \error -> Exn.throwException (Exn.error error) # liftEffect
  }
