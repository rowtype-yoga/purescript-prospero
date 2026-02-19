module Test.Example
  ( exampleSpec
  ) where

import Prelude

import Data.Array (filter, head, snoc)
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Maybe (Maybe)
import Data.Newtype (un)
import Data.String (Pattern(..), contains, toLower)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero.Client (QueryClient, QueryResult(..), Selection(..), queryClient, runMutationSelection, runQuery, runSelection)
import Prospero.Fastify (serveGraphQL)
import Prospero.GqlQuery (GqlQuery, GqlMutation, GqlSubscription)
import Prospero.Om (query) as Om
import Prospero.RootResolver (GraphQL, graphql)
import Prospero.Subscription (EventSource)
import Prospero.Subscription as Sub
import Test.Example.Types (Email(..), Post(..), Role(..), SearchResult(..), User(..), mkPost)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Yoga.Fastify.Fastify as F
import Yoga.Om (ask, asks, toOm, onError, runOmsInOm)
import Yoga.Om.Layer (OmLayer, Scope, makeLayer, makeScopedLayer, scoped, wireLayers)
import Yoga.Pino as Pino
import Yoga.PinoOm as Log

-- Spec

exampleSpec :: Spec Unit
exampleSpec = describe "Example app" do
  it "queries hello and users via typed client through layers" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ service } -> do
      hello <- service.hello
      hello `shouldEqual` "world"
      users <- service.users
      (map _.name users) `shouldEqual` [ "Alice", "Bob" ]

  it "mutations add data visible to subsequent queries" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ url } -> do
      r1 <- runMutationSelection url
        (Selection """{ addUser(name: "Charlie", email: "c@x.com") { name } }""" :: Selection Schema { addUser :: { name :: String } })
      case r1 of
        Success d -> d.addUser.name `shouldEqual` "Charlie"
        _ -> fail "expected Success"
      r2 <- runQuery @Schema @"users { name }" url
      case r2 of
        Success d -> (map _.name d.users) `shouldEqual` [ "Alice", "Bob", "Charlie" ]
        _ -> fail "expected Success"

  it "search finds matching users and posts" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ url } -> do
      r <- runSelection url
        (Selection """{ search(term: "alice") { ... on User { name } ... on Post { title } } }""" :: Selection Schema { search :: Array { name :: String } })
      case r of
        Success d -> (map _.name d.search) `shouldEqual` [ "Alice" ]
        _ -> fail "expected Success"

  where
  appLayer logger = wireLayers
    { service: serviceLayer
    , client: clientLayer
    , server: serverLayer logger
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
    , logger: loggerLayer logger
    }

-- Service layer (typed client queries via Om.query)

type UserService =
  { hello :: Aff String
  , users :: Aff (Array { name :: String, age :: Int })
  }

serviceLayer :: OmLayer (client :: QueryClient Queries, scope :: Scope) () { service :: UserService }
serviceLayer = makeLayer do
  service <- runOmsInOm handleErrors
    { hello: ado
        { hello } <- Om.query @Queries @"hello"
          # onError @"partialSuccess" \{ "data": d } -> pure d
        in hello
    , users:
        ( Om.query @Queries @"users { name age }"
            # onError @"partialSuccess" \{ "data": d } -> pure d
        )
          <#> _.users
    }
  pure { service }

-- Client layer

clientLayer :: OmLayer (url :: String, scope :: Scope) () { client :: QueryClient Queries }
clientLayer = makeLayer do
  { url } <- ask
  pure { client: queryClient @Queries url }

-- Server layer

type ServerErrs = (wrongArgumentType :: String)

type Ctx =
  { userRepo :: UserRepo
  , postRepo :: PostRepo
  , newPostSource :: EventSource Post
  , logger :: Pino.Logger
  }

serverLayer
  :: Pino.Logger
  -> OmLayer
       ( userRepo :: UserRepo
       , postRepo :: PostRepo
       , newPostSource :: EventSource Post
       , logger :: Pino.Logger
       , scope :: Scope
       )
       ServerErrs
       { server :: F.Fastify, url :: String }
serverLayer logger = makeScopedLayer acquire release
  where
  acquire = do
    { userRepo, postRepo, newPostSource } <- ask
    server <- F.fastify {} # liftEffect
    let ctx = { userRepo, postRepo, newPostSource, logger }
    server # serveGraphQL (schema newPostSource) ctx (serverHandleErrors logger) # liftEffect
    address <- F.listen { port: F.Port 0 } server # toOm
    pure { server, url: address <> "/graphql" }
  release { server } = F.close server

serverHandleErrors :: forall a. Pino.Logger -> { exception :: Error -> Aff a, wrongArgumentType :: String -> Aff a }
serverHandleErrors logger =
  { exception: \err -> do
      Pino.error logger (Exn.message err)
      liftEffect (throwException err)
  , wrongArgumentType: \err -> do
      Pino.error logger err
      liftEffect (throwException (Exn.error err))
  }

-- Logger layer

loggerLayer :: Pino.Logger -> OmLayer (scope :: Scope) () { logger :: Pino.Logger }
loggerLayer logger = makeLayer (pure { logger })

-- Client type (for Om.query / queryClient)

type Queries =
  { hello :: GqlQuery Unit String
  , greeting :: GqlQuery Unit String
  , users :: GqlQuery Unit (Array User)
  , user :: GqlQuery { name :: String } (Maybe User)
  , posts :: GqlQuery Unit (Array Post)
  , search :: GqlQuery { term :: String } (Array SearchResult)
  }

-- Schema

type Schema =
  { hello :: GqlQuery Unit String
  , greeting :: GqlQuery Unit String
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
    , greeting: pure "Welcome!"
    , users: asks _.userRepo >>= _.findAll >>> toOm
    , user: \{ name } -> asks _.userRepo >>= \r -> r.findByName name # toOm
    , posts: asks _.postRepo >>= _.findAll >>> toOm
    , search: \{ term } -> do
        Log.logInfo "Searching" { term }
        { userRepo, postRepo } <- ask
        allUsers <- userRepo.findAll # toOm
        allPosts <- postRepo.findAll # toOm
        let t = toLower term
        let matchingUsers = filter (\u -> contains (Pattern t) (toLower (un User u).name)) allUsers <#> UserResult
        let matchingPosts = filter (\p -> contains (Pattern t) (toLower (un Post p).title)) allPosts <#> PostResult
        pure (matchingUsers <> matchingPosts)
    , addUser: \{ name, email } -> do
        Log.logInfo "Adding user" { name, email }
        { userRepo } <- ask
        let user = User { name, age: 0, email: Email email, role: Viewer }
        userRepo.addUser user # toOm
        pure user
    , addPost: \{ title, author } -> do
        Log.logInfo "Adding post" { title, author }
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
