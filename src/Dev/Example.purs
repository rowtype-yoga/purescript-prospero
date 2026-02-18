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
import Prospero.Client (QueryResult(..), runQuery)
import Prospero.Fastify (serveGraphQL)
import Prospero.GqlQuery (GqlQuery)
import Prospero.Metadata (class IsGql, Object)
import Prospero.RootResolver (GraphQL, graphql)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, ask, fromAff, runOm)
import Yoga.Om.Layer (OmLayer, Scope, makeLayer, wireLayers, withScopedWith)

-- App

main :: Effect Unit
main = launchAff_ do
  withScopedWith handleErrors appLayer \{ server } -> do
    address <- F.listen { port: F.Port 0 } server

    Console.log "=== Prospero Example ==="
    Console.log ""

    Console.log "--- query @Queries @\"hello\" ---"
    r1 <- runQuery @Queries @"hello" (address <> "/graphql")
    case r1 of
      Success d -> Console.log ("  hello: " <> d.hello)
      _ -> Console.log "  failed"
    Console.log ""

    Console.log "--- query @Queries @\"users { name age }\" ---"
    r2 <- runQuery @Queries @"users { name age }" (address <> "/graphql")
    case r2 of
      Success d ->
        traverse_ (\u -> Console.log ("  " <> u.name <> ", age " <> show u.age)) d.users
      _ -> Console.log "  failed"
    Console.log ""

    Console.log "--- query @Queries @\"hello users { name email }\" ---"
    r3 <- runQuery @Queries @"hello users { name email }" (address <> "/graphql")
    case r3 of
      Success d -> do
        Console.log ("  hello: " <> d.hello)
        traverse_ (\u -> Console.log ("  " <> u.name <> " <" <> u.email <> ">")) d.users
      _ -> Console.log "  failed"
    Console.log ""

    Console.log "--- query @Queries @\"users { name }\" ---"
    r4 <- runQuery @Queries @"users { name }" (address <> "/graphql")
    case r4 of
      Success d -> traverse_ (\u -> Console.log ("  " <> u.name)) d.users
      _ -> Console.log "  failed"
    Console.log ""

    Console.log "--- invalid query → Failure ---"
    r5 <- runQuery @Queries @"hello" (address <> "/graphql-typo")
    case r5 of
      Success _ -> Console.log "  unexpected success"
      PartialSuccess _ _ -> Console.log "  partial success with errors"
      Failure _ -> Console.log "  got Failure (as expected)"
    Console.log ""

    F.close server
    Console.log "=== Done ==="

appLayer :: OmLayer (scope :: Scope) Errs { server :: F.Fastify, userRepo :: UserRepo, userTable :: Ref (Array User) }
appLayer = wireLayers
  { server: serverLayer
  , userRepo: userRepoLayer
  , userTable: userTableLayer
      [ User { name: "Alice", age: 30, email: "alice@example.com" }
      , User { name: "Bob", age: 25, email: "bob@example.com" }
      ]
  }

-- Server layer

serverLayer :: OmLayer (userRepo :: UserRepo, scope :: Scope) Errs { server :: F.Fastify }
serverLayer = makeLayer do
  { userRepo } <- ask
  let
    run :: forall a. Om Ctx Errs a -> Aff a
    run = runOm { userRepo } handleErrors
  server <- F.fastify {} # liftEffect
  server # serveGraphQL schema run # liftEffect
  pure { server }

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
