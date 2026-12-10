-- | Prospero's request path without HTTP: parse, validate and execute `{ users { id name } }` and
-- | write the response as JSON, many times, to compare JavaScript and Go per request.
module Test.BenchCore where

import Prelude

import Data.Array as Array
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.Number.Format (fixed, toStringWith)
import Data.String as String
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Exception as Exn
import Effect.Now (now)
import Data.DateTime.Instant (unInstant)
import Data.Newtype (unwrap)
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero (class IsGql, GraphQL, Object)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.ResponseValue (ResponseValue)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.JSON (writeJSON)
import Yoga.Om (Om, runOm)

type UserRecord = { id :: Int, name :: String }

newtype User = User UserRecord

derive instance Newtype User _
instance IsGql Object "User" User

type Errs = (wrongArgumentType :: String)

main :: Effect Unit
main = do
  users <- Ref.new [ { id: 1, name: "Alice" }, { id: 2, name: "Bob" } ]
  let graphQL = schema users
  launchAff_ do
    first <- once graphQL
    log first # liftEffect
    _ <- repeat 20000 graphQL
    started <- now # liftEffect
    total <- repeat 100000 graphQL
    finished <- now # liftEffect
    let elapsed = unwrap (unInstant finished) - unwrap (unInstant started)
    log ("bytes " <> show total <> ", " <> toStringWith (fixed 2) (elapsed * 1000.0 / 100000.0) <> " µs per request") # liftEffect
  where
  repeat :: Int -> GraphQL (Om {} Errs) _ -> Aff Int
  repeat count graphQL = go count 0
    where
    go 0 total = pure total
    go remaining total = do
      body <- once graphQL
      go (remaining - 1) (total + String.length body)

once :: forall gql. GraphQL (Om {} Errs) gql -> Aff String
once graphQL = do
  response <- runOm {} handleErrors (Http.executeRequest graphQL { query: "{ users { id name } }", operationName: Nothing, variables: Nothing })
  pure (writeJSON (GE.responseToResponseValue response :: ResponseValue))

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
