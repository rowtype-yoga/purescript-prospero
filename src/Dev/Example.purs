module Dev.Example where

import Prelude

import Data.Array (filter, head, snoc)
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Foldable (traverse_)
import Data.Maybe (Maybe)
import Data.Newtype (un)
import Data.String (Pattern(..), contains, toLower)
import Dev.Example.Types (Email(..), Post(..), Role(..), SearchResult(..), User(..), mkPost)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Class.Console as Console
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero.Client (QueryClient, queryClient)
import Prospero.Fastify (serveGraphQL)
import Prospero.GqlQuery (GqlQuery, GqlMutation, GqlSubscription)
import Prospero.Om (query) as Om
import Prospero.RootResolver (GraphQL, graphql)
import Prospero.Subscription (EventSource)
import Prospero.Subscription as Sub
import Yoga.Fastify.Fastify as F
import Yoga.Om (ask, asks, toOm, onError, runOmsInOm)
import Yoga.Om.Layer (OmLayer, Scope, makeLayer, makeScopedLayer, scoped, wireLayers)

-- App

main :: Effect Unit
main = launchAff_ do
  scoped serverHandleErrors appLayer \{ service } -> do
    hello <- service.hello
    users <- service.users
    Console.log hello
    traverse_ (\u -> Console.log (u.name <> ", age " <> show u.age)) users

  where
  appLayer = wireLayers
    { service: serviceLayer
    , client: clientLayer
    , server: serverLayer
    , userRepo: userRepoLayer
    , postRepo: postRepoLayer
    , userTable: userTableLayer
        [ User { name: "Alice", age: 30, email: Email "alice@example.com", role: Admin }
        , User { name: "Bob", age: 25, email: Email "bob@example.com", role: Editor }
        ]
    , postTable: postTableLayer
        [ mkPost "Hello World" "Alice"
        , mkPost "GraphQL is great" "Bob"
        ]
    , newPostSource: newPostSourceLayer
    }

-- Service layer

type UserService =
  { hello :: Aff String
  , users :: Aff (Array { name :: String, age :: Int })
  }

serviceLayer :: OmLayer (client :: QueryClient Queries, scope :: Scope) () { service :: UserService }
serviceLayer = makeLayer do
  service <- runOmsInOm handleErrors
    { hello:
        ( Om.query @Queries @"hello"
            # onError @"partialSuccess" \{ "data": d } -> pure d
        )
          <#> _.hello
    , users:
        ( Om.query @Queries @"users { name age }"
            # onError @"partialSuccess" \{ "data": d } -> pure d
        )
          <#> _.users
    }
  pure { service }

-- Client layer

clientLayer :: OmLayer (server :: F.Fastify, scope :: Scope) () { client :: QueryClient Queries }
clientLayer = makeLayer do
  { server } <- ask
  address <- F.listen { port: F.Port 0 } server # toOm
  pure { client: queryClient @Queries (address <> "/graphql") }

-- Server layer

type ServerErrs = (wrongArgumentType :: String)

type Ctx =
  { userRepo :: UserRepo
  , postRepo :: PostRepo
  , newPostSource :: EventSource Post
  }

serverLayer
  :: OmLayer
       ( userRepo :: UserRepo
       , postRepo :: PostRepo
       , newPostSource :: EventSource Post
       , scope :: Scope
       )
       ServerErrs
       { server :: F.Fastify }
serverLayer = makeScopedLayer acquire release
  where
  acquire = do
    { userRepo, postRepo, newPostSource } <- ask
    server <- F.fastify {} # liftEffect
    let ctx = { userRepo, postRepo, newPostSource }
    server # serveGraphQL (schema newPostSource) ctx serverHandleErrors # liftEffect
    pure { server }
  release { server } = F.close server

serverHandleErrors :: forall a. { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a }
serverHandleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error err))
  }

-- Client type (for Om.query / queryClient)

type Queries =
  { hello :: GqlQuery Unit String
  , users :: GqlQuery Unit (Array User)
  , user :: GqlQuery { name :: String } (Maybe User)
  , posts :: GqlQuery Unit (Array Post)
  , search :: GqlQuery { term :: String } (Array SearchResult)
  }

-- Schema

type Schema =
  { hello :: GqlQuery Unit String
  , users :: GqlQuery Unit (Array User)
  , user :: GqlQuery { name :: String } (Maybe User)
  , posts :: GqlQuery Unit (Array Post)
  , search :: GqlQuery { term :: String } (Array SearchResult)
  , addUser :: GqlMutation { name :: String, email :: String } User
  , addPost :: GqlMutation { title :: String, author :: String } Post
  , newPost :: GqlSubscription Post
  }

schema :: EventSource Post -> forall gql. GraphQL Ctx ServerErrs gql
schema newPostSource =
  graphql @Schema
    { hello: pure "world"
    , users: asks _.userRepo >>= _.findAll >>> toOm
    , user: \{ name } -> asks _.userRepo >>= \r -> r.findByName name # toOm
    , posts: asks _.postRepo >>= _.findAll >>> toOm
    , search: \{ term } -> do
        { userRepo, postRepo } <- ask
        allUsers <- userRepo.findAll # toOm
        allPosts <- postRepo.findAll # toOm
        let t = toLower term
        let matchingUsers = filter (\u -> contains (Pattern t) (toLower (un User u).name)) allUsers <#> UserResult
        let matchingPosts = filter (\p -> contains (Pattern t) (toLower (un Post p).title)) allPosts <#> PostResult
        pure (matchingUsers <> matchingPosts)
    , addUser: \{ name, email } -> do
        { userRepo } <- ask
        let user = User { name, age: 0, email: Email email, role: Viewer }
        userRepo.addUser user # toOm
        pure user
    , addPost: \{ title, author } -> do
        { postRepo } <- ask
        let post = mkPost title author
        postRepo.addPost post # toOm
        Sub.emit newPostSource post # liftEffect
        pure post
    , newPost: newPostSource
    }

-- Errors

handleErrors
  :: forall a
   . { exception :: Error -> Aff a
     , wrongArgumentType :: String -> Aff a
     , queryError :: NonEmptyArray { message :: String } -> Aff a
     }
handleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error err))
  , queryError: \errs -> liftEffect (throwException (Exn.error (show (map _.message errs))))
  }

-- Repos

type UserRepo =
  { findAll :: Aff (Array User)
  , findByName :: String -> Aff (Maybe User)
  , addUser :: User -> Aff Unit
  }

type PostRepo =
  { findAll :: Aff (Array Post)
  , addPost :: Post -> Aff Unit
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
  , addUser: \user -> Ref.modify_ (flip snoc user) ref # liftEffect
  }

postRepoLayer :: OmLayer (postTable :: Ref (Array Post), scope :: Scope) () { postRepo :: PostRepo }
postRepoLayer = makeLayer do
  { postTable } <- ask
  pure { postRepo: makePostRepo postTable }

makePostRepo :: Ref (Array Post) -> PostRepo
makePostRepo ref =
  { findAll: Ref.read ref # liftEffect
  , addPost: \post -> Ref.modify_ (flip snoc post) ref # liftEffect
  }

-- Tables

userTableLayer :: Array User -> OmLayer (scope :: Scope) () { userTable :: Ref (Array User) }
userTableLayer initial = makeLayer do
  Ref.new initial # liftEffect <#> \ref -> { userTable: ref }

postTableLayer :: Array Post -> OmLayer (scope :: Scope) () { postTable :: Ref (Array Post) }
postTableLayer initial = makeLayer do
  Ref.new initial # liftEffect <#> \ref -> { postTable: ref }

newPostSourceLayer :: OmLayer (scope :: Scope) () { newPostSource :: EventSource Post }
newPostSourceLayer = makeLayer do
  Sub.mkEventSource # liftEffect <#> \source -> { newPostSource: source }
