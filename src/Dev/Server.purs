module Dev.Server where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Prospero.Metadata (class IsGql, Object)
import Prospero.RootResolver (mkSchema)
import Prospero.Fastify (startSimple)
import Yoga.Om (Om)

main :: Effect Unit
main = launchAff_ do
  _ <- startSimple { port: 4000 } schema
  log "Server running on http://localhost:4000/graphql" # liftEffect

schema = mkSchema (queries :: Queries {} ())

-- Schema

type Queries ctx errs =
  { hello :: Om ctx errs String
  , characters :: Om ctx errs (Array Character)
  , character :: { name :: String } -> Om ctx errs (Maybe Character)
  }

queries :: forall ctx errs. Queries ctx errs
queries =
  { hello: pure "world"
  , characters: pure [ alice, bob ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        _ -> Nothing
  }

-- Types

newtype Character = Character { name :: String, age :: Int }

derive instance Newtype Character _
instance IsGql Object "Character" Character

alice :: Character
alice = Character { name: "Alice", age: 30 }

bob :: Character
bob = Character { name: "Bob", age: 25 }
