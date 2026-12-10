-- | The Go example's GraphQL schema served by the Bun adapter on port 8081, to compare request
-- | rates with the Go server (`go/example`).
module Test.BenchBun where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe)
import Data.Newtype (class Newtype)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero (class IsGql, GraphQL, Object)
import Prospero.Bun as Bun
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.Om (Om, runOm)

type UserRecord = { id :: Int, name :: String }

newtype User = User UserRecord

derive instance Newtype User _
instance IsGql Object "User" User

type Errs = (wrongArgumentType :: String)

main :: Effect Unit
main = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  void (Bun.serve (schema users) (runOm {} handleErrors) (\_ -> pure (pure unit)) { port: 8081 })

schema :: forall gql. Ref (Array UserRecord) -> GraphQL (Om {} Errs) gql
schema users = mkGraphQLWithMutations queries mutations
  where
  queries :: { users :: Om {} Errs (Array User), user :: { id :: Int } -> Om {} Errs (Maybe User) }
  queries =
    { users: Ref.read users <#> map User # liftEffect
    , user: \{ id } -> Ref.read users <#> (Array.find (\user -> user.id == id) >>> map User) # liftEffect
    }

  mutations :: { addUser :: { name :: String } -> Om {} Errs User }
  mutations =
    { addUser: \{ name } -> liftEffect do
        stored <- Ref.read users
        let user = { id: Array.length stored + 1, name }
        Ref.write (stored <> [ user ]) users
        pure (User user)
    }

handleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \error -> Exn.throwException error # liftEffect
  , wrongArgumentType: \error -> Exn.throwException (Exn.error error) # liftEffect
  }
