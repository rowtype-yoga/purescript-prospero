module Dev.Example where

import Prelude

import Data.Array (filter, head)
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
import Prospero.Client (QueryClient(..), QueryResult(..), queryClient, runQuery)
import Prospero.Fastify (serveGraphQL)
import Prospero.GqlQuery (GqlQuery)
import Prospero.Metadata (class IsGql, Object)
import Prospero.RootResolver (GraphQL, graphql)

import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, ask, fromAff, runOm)
import Yoga.Om.Layer (OmLayer, Scope, makeLayer, makeScopedLayer, scoped, wireLayers)

-- App

main :: Effect Unit
main = launchAff_ do
  scoped handleErrors appLayer \{ service } -> do
    greeting <- service.hello
    Console.log greeting
    users <- service.users
    traverse_ (\u -> Console.log (u.name <> ", age " <> show u.age)) users

appLayer
  :: OmLayer (scope :: Scope) Errs
       { service :: UserService
       , client :: QueryClient Queries
       , server :: F.Fastify
       , userRepo :: UserRepo
       , userTable :: Ref (Array User)
       }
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

type UserService =
  { hello :: Aff String
  , users :: Aff (Array { name :: String, age :: Int })
  }

serviceLayer :: OmLayer (client :: QueryClient Queries, scope :: Scope) () { service :: UserService }
serviceLayer = makeLayer do
  { client } <- ask
  pure { service: makeUserService client }

makeUserService :: QueryClient Queries -> UserService
makeUserService client = do
  let url = un QueryClient client
  { hello: runQuery @Queries @"hello" url <#> case _ of
      Success d -> d.hello
      _ -> ""
  , users: runQuery @Queries @"users { name age }" url <#> case _ of
      Success d -> d.users
      _ -> []
  }

-- Client layer

clientLayer :: OmLayer (server :: F.Fastify, scope :: Scope) () { client :: QueryClient Queries }
clientLayer = makeLayer do
  { server } <- ask
  address <- F.listen { port: F.Port 0 } server # fromAff
  pure { client: queryClient @Queries (address <> "/graphql") }

-- Server layer

serverLayer :: OmLayer (userRepo :: UserRepo, scope :: Scope) Errs { server :: F.Fastify }
serverLayer = makeScopedLayer acquire release
  where
  acquire = do
    { userRepo } <- ask
    let
      run :: forall a. Om Ctx Errs a -> Aff a
      run = runOm { userRepo } handleErrors
    server <- F.fastify {} # liftEffect
    server # serveGraphQL schema run # liftEffect
    pure { server }
  release { server } = F.close server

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
type Errs = (argumentCoercion :: String)

schema :: forall gql. GraphQL Ctx Errs gql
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

handleErrors :: forall a. { exception :: Error -> Aff a, argumentCoercion :: String -> Aff a }
handleErrors =
  { exception: \err -> liftEffect (throwException err)
  , argumentCoercion: \msg -> liftEffect (throwException (Exn.error msg))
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
