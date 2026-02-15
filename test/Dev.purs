module Test.Dev where

import Prelude

import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Exception (throwException)
import Foreign (unsafeToForeign)
import Prospero.GraphQLError as GE
import Prospero.Http as Http
import Prospero.Metadata (GqlName)
import Prospero.ResponseValue (foreignToResponseValue, responseValueToForeign)
import Prospero.RootResolver (Schema, mkSchema)
import Type.Function (type (#))
import Unsafe.Coerce (unsafeCoerce)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, runOm)

type Character = { name :: String, age :: Int } # GqlName "Character"

type Queries ctx errs =
  { characters :: Om ctx errs (Array Character)
  , character :: { name :: String } -> Om ctx errs (Maybe Character)
  , hello :: Om ctx errs String
  }

type Ctx = {}

type Errs :: Row Type
type Errs = ()

alice :: Character
alice = unsafeCoerce { name: "Alice", age: 30 }

bob :: Character
bob = unsafeCoerce { name: "Bob", age: 25 }

charlie :: Character
charlie = unsafeCoerce { name: "Charlie", age: 35 }

queries :: forall ctx errs. Queries ctx errs
queries =
  { characters: pure [ alice, bob, charlie ]
  , character: \{ name } ->
      pure case name of
        "Alice" -> Just alice
        "Bob" -> Just bob
        "Charlie" -> Just charlie
        _ -> Nothing
  , hello: pure "world"
  }

schema :: forall gql. Schema Ctx Errs gql
schema = mkSchema (queries :: Queries Ctx Errs)

runOm' :: forall a. Om Ctx Errs a -> Aff a
runOm' = runOm {} { exception: \err -> liftEffect (throwException err) }

main :: Effect Unit
main = launchAff_ do
  server <- liftEffect do
    s <- F.fastify {}
    F.post (F.RouteURL "/graphql") graphqlHandler s
    pure s
  _ <- F.listen { port: F.Port 4000, host: F.Host "0.0.0.0" } server
  liftEffect $ log $ "GraphQL running on http://localhost:4000/graphql"
  liftEffect $ log $ "Run 'bunx vite --config dev/vite.config.js' for GraphiQL"
  where
  graphqlHandler req reply = do
    bodyForeign <- F.body req # liftEffect
    case bodyForeign of
      Nothing -> do
        _ <- F.status (F.StatusCode 400) reply # liftEffect
        F.sendJson (unsafeToForeign { errors: [ { message: "Missing request body" } ] }) reply
      Just b -> do
        let decoded = Http.decodeRequest (foreignToResponseValue b)
        case decoded of
          Left err -> do
            _ <- F.status (F.StatusCode 400) reply # liftEffect
            F.sendJson (unsafeToForeign { errors: [ { message: err } ] }) reply
          Right req' -> do
            resp <- runOm' $ Http.executeRequest schema req'
            F.sendJson (responseValueToForeign (GE.responseToResponseValue resp)) reply
