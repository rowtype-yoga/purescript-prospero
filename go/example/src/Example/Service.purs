-- | A small service on Go: typed REST routes and a GraphQL endpoint on one yoga-go-http-om server,
-- | sharing one store of users. The resolvers run in `IO`, on the goroutine Go serves each
-- | request on, with no Aff fibers.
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
import Effect.Class (class MonadEffect, liftEffect)
import Effect.Class.Console (log)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Go.IO (IO, launchIO_)
import Prospero (class IsGql, GraphQL, Object)
import Prospero.GoHTTP (serveGraphQLIO)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.Go.HTTP.Om (Handler, Host(..), Port(..), Server, createServer, defaultServerOptions, handle, listen, registerAPIWith, reject, respond)
import Yoga.Go.HTTP.Om.Route (GET, Route)
import Yoga.HTTP.API.Path (type (/), type (:))
import Yoga.Om (ask)

main :: Effect Unit
main = serve serveGraphQLIO schema

-- | The service with the GraphQL endpoint `serving` registers, on port 8080.
serve
  :: forall m gql
   . (GraphQL m gql -> Server -> Effect Unit)
  -> (Ref (Array UserRecord) -> GraphQL m gql)
  -> Effect Unit
serve serving schemaOf = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  server <- createServer defaultServerOptions
  registerAPIWith @API { users } { getUser } server
  serving (schemaOf users) server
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

schema :: forall gql. Ref (Array UserRecord) -> GraphQL IO gql
schema users = mkGraphQLWithMutations (queries users :: Queries IO) (mutations users :: Mutations IO)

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
