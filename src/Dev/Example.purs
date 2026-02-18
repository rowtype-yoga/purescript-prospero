module Dev.Example where

import Prelude

import Data.Array (filter, head)
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Foldable (traverse_)
import Data.Maybe (Maybe)
import Data.Newtype (class Newtype, un)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Class.Console as Console
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero.Client (QueryClient, queryClient)
import Prospero.Fastify (serveGraphQL)
import Prospero.GqlQuery (GqlQuery)
import Prospero.Metadata (class IsGql, Object)
import Prospero.Om (query) as Om
import Prospero.RootResolver (GraphQL, graphql)
import Yoga.Fastify.Fastify as F
import Yoga.Om (ask, fromAff, runOmsInOm)
import Yoga.Om.Layer (OmLayer, Scope, makeLayer, makeScopedLayer, scoped, wireLayers)

-- App

main :: Effect Unit
main = launchAff_ do
  scoped serverHandleErrors appLayer \{ service } -> do
    hello <- service.hello
    users <- service.users
    Console.log hello
    traverse_ (\u -> Console.log (u.name <> ", age " <> show u.age)) users

  where
  appLayer = wireLayers
    { service: serviceLayer
    , client: clientLayer
    , server: serverLayer
    , userRepo: userRepoLayer
    , userTable: userTableLayer
        [ User { name: "Alice", age: 30, email: "alice@example.com" }
        , User { name: "Bob", age: 25, email: "bob@example.com" }
        ]
    }

-- Service layer

type UserService = { hello :: Aff String, users :: Aff (Array { name :: String, age :: Int }) }

serviceLayer :: OmLayer (client :: QueryClient Queries, scope :: Scope) () { service :: UserService }
serviceLayer = makeLayer do
  service <- runOmsInOm handleErrors
    { hello: Om.query @Queries @"hello" <#> _.hello
    , users: Om.query @Queries @"users { name age }" <#> _.users
    }
  pure { service }

-- Client layer

clientLayer :: OmLayer (server :: F.Fastify, scope :: Scope) () { client :: QueryClient Queries }
clientLayer = makeLayer do
  { server } <- ask
  address <- F.listen { port: F.Port 0 } server # fromAff
  pure { client: queryClient @Queries (address <> "/graphql") }

-- Server layer

type ServerErrs = (wrongArgumentType :: String)

serverLayer :: OmLayer (userRepo :: UserRepo, scope :: Scope) ServerErrs { server :: F.Fastify }
serverLayer = makeScopedLayer acquire release
  where
  acquire = do
    { userRepo } <- ask
    server <- F.fastify {} # liftEffect
    server # serveGraphQL schema { userRepo } serverHandleErrors # liftEffect
    pure { server }
  release { server } = F.close server

serverHandleErrors :: forall a. { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a }
serverHandleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  }

-- Schema

type Queries =
  { hello :: GqlQuery Unit String
  , users :: GqlQuery Unit (Array User)
  , user :: GqlQuery { name :: String } (Maybe User)
  }

newtype User = User { name :: String, age :: Int, email :: String }

derive instance Newtype User _
instance IsGql Object "User" User

type Ctx = { userRepo :: UserRepo }

schema :: forall gql. GraphQL Ctx ServerErrs gql
schema = graphql @Queries
  { hello: pure "world"
  , users: do
      { userRepo } <- ask
      userRepo.findAll # fromAff
  , user: \{ name } -> do
      { userRepo } <- ask
      userRepo.findByName name # fromAff
  }

-- Errors

handleErrors :: forall a. { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a, queryError :: NonEmptyArray { message :: String } -> Aff a }
handleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  , queryError: \errs -> liftEffect (throwException (Exn.error (show (map _.message errs))))
  }

-- Repo

type UserRepo =
  { findAll :: Aff (Array User)
  , findByName :: String -> Aff (Maybe User)
  }

userRepoLayer :: OmLayer (userTable :: Ref (Array User), scope :: Scope) () { userRepo :: UserRepo }
userRepoLayer = makeLayer do
  { userTable } <- ask
  pure { userRepo: makeUserRepo userTable }

makeUserRepo :: Ref (Array User) -> UserRepo
makeUserRepo ref =
  { findAll: Ref.read ref # liftEffect
  , findByName: \name -> do
      users <- Ref.read ref # liftEffect
      pure (head (filter (\u -> (un User u).name == name) users))
  }

-- Table

userTableLayer :: Array User -> OmLayer (scope :: Scope) () { userTable :: Ref (Array User) }
userTableLayer initial = makeLayer do
  Ref.new initial # liftEffect <#> \ref -> { userTable: ref }
