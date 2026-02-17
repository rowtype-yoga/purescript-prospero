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
import Effect.Exception (throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero.Fastify (serveGraphQL)
import Prospero.RootResolver (GraphQL, graphql)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, ask, fromAff, runOm)
import Yoga.Om as Om
import Yoga.Om.Layer (OmLayer, makeLayer, runLayer, (>->))

-- Table

type CharacterTable = Ref (Array Character)
type CharacterTableL r = (characterTable :: CharacterTable | r)

characterTableLayer :: forall r. Array Character -> OmLayer r () (Record (CharacterTableL ()))
characterTableLayer initial = makeLayer do
  ref <- Ref.new initial # liftEffect
  pure { characterTable: ref }

-- Repo

type CharacterRepo =
  { findAll :: Aff (Array Character)
  , findByName :: String -> Aff (Maybe Character)
  }

type CharacterRepoL r = (characterRepo :: CharacterRepo | r)

makeCharacterRepo :: CharacterTable -> CharacterRepo
makeCharacterRepo ref =
  { findAll: Ref.read ref # liftEffect
  , findByName: \name -> do
      chars <- Ref.read ref # liftEffect
      pure (head (filter (\c -> (un Character c).name == name) chars))
  }

characterRepoLayer :: forall r. OmLayer (CharacterTableL r) () (Record (CharacterRepoL ()))
characterRepoLayer = makeLayer do
  { characterTable } <- ask
  pure { characterRepo: makeCharacterRepo characterTable }

-- Context

type Ctx = { characterRepo :: CharacterRepo }
type Errs = (argumentCoercion :: String)

-- Schema

schema :: forall gql. GraphQL Ctx Errs gql
schema = graphql @Queries
  { hello: pure "world"
  , characters: do
      { characterRepo } <- ask
      characterRepo.findAll # fromAff
  , character: \{ name } -> do
      { characterRepo } <- ask
      characterRepo.findByName name # fromAff
  }

-- Server

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }

main :: Effect Unit
main = launchAff_ do
  let
    appLayer :: OmLayer () () (Record (CharacterRepoL ()))
    appLayer = characterRepoLayer >-> characterTableLayer [ alice, bob ]
  { characterRepo } <- Om.runOm {}
    { exception: \err -> liftEffect (throwException err) }
    (runLayer {} appLayer)
  let
    run :: forall a. Om Ctx Errs a -> Aff a
    run = runOm { characterRepo }
      { exception: \err -> liftEffect (throwException err)
      , argumentCoercion: \msg -> liftEffect (throwException (Exn.error msg))
      }
  server <- F.fastify {} # liftEffect
  serveGraphQL schema run server # liftEffect
  _ <- F.listen { port: F.Port 4000, host: F.Host "0.0.0.0" } server
  log "Server running on http://localhost:4000/graphql"
