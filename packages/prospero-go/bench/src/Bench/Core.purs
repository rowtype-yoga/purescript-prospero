-- | Prospero's request path without HTTP: parse, validate and execute `{ users { id name } }` with
-- | resolvers in `OmIO` and write the response as JSON, many times, to compare per request with
-- | JavaScript (`test/BenchCore.purs`). The whole loop runs on one goroutine, as a request does on
-- | a server.
module Bench.Core where

import Prelude

import Control.Monad.Reader (ask)
import Data.Array as Array
import Data.DateTime.Instant (unInstant)
import Data.Either (either)
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype, unwrap)
import Data.Number.Format (fixed, toStringWith)
import Data.String as String
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Now (now)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Go.IO (IO, launchIO_)
import Go.IO.Context (Context, background)
import Prospero (class IsGql, GraphQL, Object)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.ResponseValue (ResponseValue)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.Go.HTTP.OmIO (OmIO, runOmIO)
import Yoga.JSON (writeJSON)

type UserRecord = { id :: Int, name :: String }

newtype User = User UserRecord

derive instance Newtype User _
instance IsGql Object "User" User

type Resolver = OmIO { users :: Ref (Array UserRecord), goContext :: Ref Context } (wrongArgumentType :: String)

main :: Effect Unit
main = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  goContext <- Ref.new background
  launchIO_ (timed (request { users, goContext }))

-- | Runs the request 20 000 times to warm up and 100 000 times timed, and prints the time per request.
timed :: IO String -> IO Unit
timed once = do
  first <- once
  log ("OmIO: " <> first) # liftEffect
  _ <- repeat 20000
  started <- now # liftEffect
  total <- repeat 100000
  finished <- now # liftEffect
  let elapsed = unwrap (unInstant finished) - unwrap (unInstant started)
  log ("OmIO: bytes " <> show total <> ", " <> toStringWith (fixed 2) (elapsed * 1000.0 / 100000.0) <> " µs per request") # liftEffect
  where
  repeat count = go count 0
    where
    go 0 total = pure total
    go remaining total = do
      body <- once
      go (remaining - 1) (total + String.length body)

request :: { users :: Ref (Array UserRecord), goContext :: Ref Context } -> IO String
request context = runOmIO context (Http.executeRequest schema { query: "{ users { id name } }", operationName: Nothing, variables: Nothing })
  <#> either (const "failed") \response -> writeJSON (GE.responseToResponseValue response :: ResponseValue)

schema :: forall gql. GraphQL Resolver gql
schema = mkGraphQLWithMutations queries mutations
  where
  queries :: { users :: Resolver (Array User), user :: { id :: Int } -> Resolver (Maybe User) }
  queries =
    { users: stored <#> map User
    , user: \{ id } -> stored <#> (Array.find (\user -> user.id == id) >>> map User)
    }

  mutations :: { addUser :: { name :: String } -> Resolver User }
  mutations =
    { addUser: \{ name } -> do
        { users } <- ask
        liftEffect do
          current <- Ref.read users
          let user = { id: Array.length current + 1, name }
          Ref.write (current <> [ user ]) users
          pure (User user)
    }

  stored = do
    { users } <- ask
    Ref.read users # liftEffect
