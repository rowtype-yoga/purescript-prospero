-- | A small service on Go: typed REST routes and a GraphQL endpoint on one yoga-http-mog server,
-- | sharing one store of users. The resolvers run in `Mog`, on the goroutine Go serves each
-- | request on, with the store in their context.
-- |
-- |   googoo run --go -p prospero-go-example
-- |   curl localhost:8080/users/1
-- |   curl localhost:8080/graphql -H 'content-type: application/json' -d '{"query":"{ users { id name } }"}'
module Example.Service where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Class.Console (log)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Go.IO (launchIO_)
import Go.IO.Context (Context)
import Prospero (class IsGql, GraphQL, Object)
import Prospero.GoHTTP (RequestHeaders, ResponseHeaders, serveGraphQL)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.HTTP.Mog (Handler, Host(..), Port(..), createServer, defaultServerOptions, handle, listen, registerAPIWith, reject, respond)
import Yoga.HTTP.Mog.Route (GET, Route)
import Yoga.HTTP.API.Path (type (/), type (:))
import Control.Monad.Reader (ask)
import Mog (Mog)

main :: Effect Unit
main = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  server <- createServer defaultServerOptions
  registerAPIWith @API { users } { getUser } server
  serveGraphQL schema { users } server
  launchIO_ do
    bound <- listen { host: Host "127.0.0.1", port: Port 8080 } server
    log ("listening on " <> show bound.port)

type UserRecord = { id :: Int, name :: String }

-- REST

type GetUser = Route GET ("users" / "id" : Int) {} (ok :: { body :: UserRecord }, notFound :: { body :: { error :: String } })

type API = { getUser :: GetUser }

getUser :: Handler GetUser (users :: Ref (Array UserRecord))
getUser = handle do
  { path, users } <- ask
  stored <- Ref.read users # liftEffect
  case Array.find (\user -> user.id == path.id) stored of
    Just user -> respond @"ok" user
    Nothing -> reject @"notFound" { error: "no user " <> show path.id }

-- GraphQL

newtype User = User UserRecord

derive instance Newtype User _
instance IsGql Object "User" User

-- | What resolvers run in: the store and the request's Go context in the context, and the
-- | failure a wrong argument type gives.
type Resolver = Mog { users :: Ref (Array UserRecord), goContext :: Ref Context, requestHeaders :: RequestHeaders, responseHeaders :: ResponseHeaders } (wrongArgumentType :: String)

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
