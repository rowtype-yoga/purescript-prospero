-- | `Example.Service` with its resolvers in `Om` on `Aff`, for comparing Aff and IO on Go:
-- | `googoo go -p prospero-go-example --entry Example.ServiceAff.main`.
module Example.ServiceAff where

import Prelude

import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Example.Service (Mutations, Queries, UserRecord, mutations, queries, serve)
import Prospero (GraphQL)
import Prospero.GoHTTP (runServeGraphQL)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Yoga.Om (Om)

type Errs = (wrongArgumentType :: String)

main :: Effect Unit
main = serve (\schema server -> runServeGraphQL schema {} handleErrors server) schemaOm

schemaOm :: forall gql. Ref (Array UserRecord) -> GraphQL (Om {} Errs) gql
schemaOm users = mkGraphQLWithMutations (queries users :: Queries (Om {} Errs)) (mutations users :: Mutations (Om {} Errs))

handleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
handleErrors =
  { exception: \error -> Exn.throwException error # liftEffect
  , wrongArgumentType: \error -> Exn.throwException (Exn.error error) # liftEffect
  }
