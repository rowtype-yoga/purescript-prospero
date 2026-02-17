module Dev.Example where

import Prelude

import Data.Foldable (traverse_)
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class.Console as Console
import Prospero.Client (QueryResult(..), runQuery)
import Effect.Class (liftEffect)
import Prospero.Fastify (serveGraphQL, runSimple, SimpleErrs)
import Prospero.GqlQuery (GqlQuery)
import Prospero.Metadata (class IsGql, Object)
import Prospero.RootResolver (Schema, makeSchema)
import Yoga.Fastify.Fastify as F

-- Pure schema — shared by server and client, no effects

type Queries =
  { hello :: GqlQuery Unit String
  , users :: GqlQuery Unit (Array User)
  , user :: GqlQuery { name :: String } (Maybe User)
  }

newtype User = User { name :: String, age :: Int, email :: String }

derive instance Newtype User _
instance IsGql Object "User" User

-- Server implementation — makeSchema @Queries derives Om types

schema :: forall gql. Schema {} SimpleErrs gql
schema = makeSchema @Queries
  { hello: pure "world"
  , users: pure
      [ User { name: "Alice", age: 30, email: "alice@example.com" }
      , User { name: "Bob", age: 25, email: "bob@example.com" }
      ]
  , user: \{ name } ->
      pure case name of
        "Alice" -> Just (User { name: "Alice", age: 30, email: "alice@example.com" })
        "Bob" -> Just (User { name: "Bob", age: 25, email: "bob@example.com" })
        _ -> Nothing
  }

-- Client — type-safe queries with compile-time field validation

main :: Effect Unit
main = launchAff_ do
  server <- F.fastify {} # liftEffect
  serveGraphQL schema runSimple server # liftEffect
  address <- F.listen { port: F.Port 0 } server

  Console.log "=== Prospero Example ==="
  Console.log ""

  -- 1. Scalar field
  Console.log "--- query @Queries @\"hello\" ---"
  r1 <- runQuery @Queries @"hello" (address <> "/graphql")
  case r1 of
    Success d -> Console.log ("  hello: " <> d.hello)
    _ -> Console.log "  failed"
  Console.log ""

  -- 2. Nested selection (only name and age, not email)
  Console.log "--- query @Queries @\"users { name age }\" ---"
  r2 <- runQuery @Queries @"users { name age }" (address <> "/graphql")
  case r2 of
    Success d ->
      traverse_ (\u -> Console.log ("  " <> u.name <> ", age " <> show u.age)) d.users
    _ -> Console.log "  failed"
  Console.log ""

  -- 3. Multiple fields in one query
  Console.log "--- query @Queries @\"hello users { name email }\" ---"
  r3 <- runQuery @Queries @"hello users { name email }" (address <> "/graphql")
  case r3 of
    Success d -> do
      Console.log ("  hello: " <> d.hello)
      traverse_ (\u -> Console.log ("  " <> u.name <> " <" <> u.email <> ">")) d.users
    _ -> Console.log "  failed"
  Console.log ""

  -- 4. Just one field
  Console.log "--- query @Queries @\"users { name }\" ---"
  r4 <- runQuery @Queries @"users { name }" (address <> "/graphql")
  case r4 of
    Success d -> traverse_ (\u -> Console.log ("  " <> u.name)) d.users
    _ -> Console.log "  failed"
  Console.log ""

  -- 5. Bad endpoint → Failure
  Console.log "--- invalid query → Failure ---"
  r5 <- runQuery @Queries @"hello" (address <> "/graphql-typo")
  case r5 of
    Success _ -> Console.log "  unexpected success"
    PartialSuccess _ _ -> Console.log "  partial success with errors"
    Failure _ -> Console.log "  got Failure (as expected)"
  Console.log ""

  F.close server
  Console.log "=== Done ==="
