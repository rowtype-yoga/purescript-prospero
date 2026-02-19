module Dev.Server where

import Prelude

import Data.Array (filter, head)
import Data.Maybe (Maybe)
import Data.Newtype (un)
import Dev.Schema (Character(..), Queries)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Class.Console (log)
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero.Fastify (serveGraphQL)
import Prospero.RootResolver (GraphQL, graphql)
import Yoga.Fastify.Fastify as F
import Yoga.Om (ask, toOm)
import Yoga.Om.Layer (OmLayer, Scope, makeScopedLayer, makeLayer, scoped, wireLayers)

-- App

main :: Effect Unit
main = launchAff_ do
  scoped handleErrors appLayer \{ server } -> do
    _ <- F.listen { port: F.Port 4000, host: F.Host "0.0.0.0" } server
    log "Server running on http://localhost:4000/graphql"

appLayer :: OmLayer (scope :: Scope) Errs { characterRepo :: CharacterRepo, characterTable :: CharacterTable, server :: F.Fastify }
appLayer = wireLayers
  { server: serverLayer
  , characterRepo: characterRepoLayer
  , characterTable: characterTableLayer [ alice, bob ]
  }

-- Server layer

type ServerL r = (server :: F.Fastify | r)

serverLayer :: OmLayer (CharacterRepoL (scope :: Scope)) Errs (Record (ServerL ()))
serverLayer = makeScopedLayer acquire release
  where
  acquire = do
    { characterRepo } <- ask
    server <- F.fastify {} # liftEffect
    server # serveGraphQL schema { characterRepo } handleErrors # liftEffect
    pure { server }
  release { server } = F.close server

-- Schema

type Ctx = { characterRepo :: CharacterRepo }
type Errs = (wrongArgumentType :: String)

schema :: forall gql. GraphQL Ctx Errs gql
schema = graphql @Queries @{}
  { queries:
      { hello: pure "world"
      , characters: do
          { characterRepo } <- ask
          characterRepo.findAll # toOm
      , character: \{ name } -> do
          { characterRepo } <- ask
          characterRepo.findByName name # toOm
      }
  , mutations: {}
  , subscriptions: {}
  }

-- Errors

handleErrors :: forall a. { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  }

-- Repo

type CharacterRepo =
  { findAll :: Aff (Array Character)
  , findByName :: String -> Aff (Maybe Character)
  }

type CharacterRepoL r = (characterRepo :: CharacterRepo | r)

characterRepoLayer :: OmLayer (CharacterTableL (scope :: Scope)) () (Record (CharacterRepoL ()))
characterRepoLayer = makeLayer do
  { characterTable } <- ask
  pure { characterRepo: makeCharacterRepo characterTable }

makeCharacterRepo :: CharacterTable -> CharacterRepo
makeCharacterRepo ref =
  { findAll: Ref.read ref # liftEffect
  , findByName: \name -> do
      chars <- Ref.read ref # liftEffect
      pure (head (filter (\c -> (un Character c).name == name) chars))
  }

-- Table

type CharacterTable = Ref (Array Character)
type CharacterTableL r = (characterTable :: CharacterTable | r)

characterTableLayer :: Array Character -> OmLayer (scope :: Scope) () (Record (CharacterTableL ()))
characterTableLayer initial = makeLayer do
  ref <- Ref.new initial # liftEffect
  pure { characterTable: ref }

-- Data

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }
