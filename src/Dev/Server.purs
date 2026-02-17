module Dev.Server where

import Prelude

import Data.Array (filter, head)
import Data.Maybe (Maybe)
import Data.Newtype (class Newtype, un)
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
import Yoga.Om (Om, ask, runOm)

-- Context

type Errs = (argumentCoercion :: String)

newtype CharacterRepo = CharacterRepo
  { findAll :: Om Ctx Errs (Array Character)
  , findByName :: String -> Om Ctx Errs (Maybe Character)
  }

derive instance Newtype CharacterRepo _

type Ctx = { characterRepo :: CharacterRepo }

-- Repo

makeCharacterRepo :: Ref (Array Character) -> CharacterRepo
makeCharacterRepo ref = CharacterRepo
  { findAll: Ref.read ref # liftEffect
  , findByName: \name -> do
      chars <- Ref.read ref # liftEffect
      pure (head (filter (\c -> (un Character c).name == name) chars))
  }

-- Schema

schema :: forall gql. GraphQL Ctx Errs gql
schema = graphql @Queries
  { hello: pure "world"
  , characters: do
      { characterRepo } <- ask
      (un CharacterRepo characterRepo).findAll
  , character: \{ name } -> do
      { characterRepo } <- ask
      (un CharacterRepo characterRepo).findByName name
  }

-- Server

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }

main :: Effect Unit
main = launchAff_ do
  ref <- Ref.new [ alice, bob ] # liftEffect
  let repo = makeCharacterRepo ref
  let
    run :: forall a. Om Ctx Errs a -> Aff a
    run = runOm { characterRepo: repo }
      { exception: \err -> liftEffect (throwException err)
      , argumentCoercion: \msg -> liftEffect (throwException (Exn.error msg))
      }
  server <- F.fastify {} # liftEffect
  serveGraphQL schema run server # liftEffect
  _ <- F.listen { port: F.Port 4000, host: F.Host "0.0.0.0" } server
  log "Server running on http://localhost:4000/graphql"
