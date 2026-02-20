module Test.Example
  ( exampleSpec
  ) where

import Prelude

import Data.Array (filter, head, snoc)
import Data.Array.NonEmpty (NonEmptyArray)
import Data.Maybe (Maybe(..))
import Data.Newtype (un)
import Data.String (Pattern(..), contains, toLower)
import Prospero.Client.GqlUnion (match, on, case_)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Exception (Error, throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Prospero (Om)
import Prospero.Client (recoverPartialSuccess, runMutation, runQuery)
import Prospero.Fastify (serveGraphQL)
import Prospero.GqlQuery (Query, Mutation, Subscription) as Gql
import Prospero.Om (query, recoverPartialSuccess) as Om
import Prospero.RootResolver (GraphQL, graphql)
import Prospero.Subscription (EventSource)
import Prospero.Subscription as Sub
import Ref.Lifted as Ref
import Test.Example.Types (Email(..), Post(..), Role(..), SearchResult(..), User(..), mkPost)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Yoga.Fastify.Fastify as F
import Yoga.Om (ask, asks, toOm, runOmsInOm)
import Yoga.Om.Layer (OmLayer, Scope, makeLayer, makeScopedLayer, scoped, wireLayers)
import Prospero.Client (GqlUnion(..), QueryResult(..), selection, runSelection)
import Yoga.Pino as Pino
import Yoga.PinoOm (logInfo)

-- Spec

exampleSpec :: Spec Unit
exampleSpec = describe "Example app" do
  it "queries hello and users via typed client through layers" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ service } -> do
      hello <- service.hello
      hello `shouldEqual` "world"
      users <- service.users
      (users <#> _.name) `shouldEqual` [ "Alice", "Bob" ]

  it "mutations add data visible to subsequent queries" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ url } -> do
      r1 <- runMutation @Schema @"addUser(name: $name, email: $email) { name }" url { name: "Charlie", email: "c@x.com" }
      case recoverPartialSuccess r1 of
        Just { result: d } -> d.addUser.name `shouldEqual` "Charlie"
        Nothing -> fail "expected Success"
      r2 <- runQuery @Schema @"users { name }" url {}
      case recoverPartialSuccess r2 of
        Just { result: d } -> (map _.name d.users) `shouldEqual` [ "Alice", "Bob", "Charlie" ]
        Nothing -> fail "expected Success"

  it "search with same-shape fragments produces GqlUnion" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ url } -> do
      r <- runQuery @Schema @"""search(term: $term) { ... on User { name } ... on Post { name } }""" url { term: "alice" }
      case recoverPartialSuccess r of
        Just { result: { search } } -> do
          let result = search <#> match { user: _.name, post: _.name }
          result `shouldEqual` [ "Alice", "Bob" ]
        Nothing -> fail "expected Success"

  it "search with different-shape fragments uses GqlUnion" do
    logger <- Pino.pino # liftEffect
    scoped (serverHandleErrors logger) (appLayer logger) \{ url } -> do
      r <- runQuery @Schema
        @"""search(term: "alice") {
          ... on User { name }
          ... on Post { title, name }
        }"""
        url
        {}
      case r of
        Success { search } -> do
          let
            toNameAndTitle = match
              { user: \u -> { name: u.name, title: Nothing }
              , post: \p -> { name: p.name, title: Just p.title }
              }

          (search # map toNameAndTitle) `shouldEqual`
            [ { name: "Alice", title: Nothing }
            , { name: "Bob", title: Just "Alice in Wonderland" }
            ]
        _ -> fail "expected Success"

  where
  appLayer logger = wireLayers
    { service: serviceLayer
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
        , mkPost "Alice in Wonderland" "Bob"
        ]
    , newPostSource: newPostSourceLayer
    , logger: loggerLayer logger
    }

-- Service layer (typed client queries via Om.query)

type UserService =
  { hello :: Aff String
  , users :: Aff (Array { name :: String, age :: Int })
  }

serviceLayer :: OmLayer (url :: String, scope :: Scope) () { service :: UserService }
serviceLayer = makeLayer do
  service <- runOmsInOm handleErrors
    { hello: ado
        { hello } <- Om.query @Schema @"hello" # Om.recoverPartialSuccess
        in hello
    , users: ado
        { users } <- Om.query @Schema @"users { name age }" # Om.recoverPartialSuccess
        in users
    }
  pure { service }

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
    { newPostSource } <- ask
    server <- F.fastify {} # liftEffect
    server # serveGraphQL (schema newPostSource) (serverHandleErrors logger)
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

-- Schema

type Schema =
  { hello :: Gql.Query Unit String
  , greeting :: Gql.Query Unit String
  , users :: Gql.Query Unit (Array User)
  , user :: Gql.Query { name :: String } (Maybe User)
  , posts :: Gql.Query Unit (Array Post)
  , search :: Gql.Query { term :: String } (Array SearchResult)
  , addUser :: Gql.Mutation { name :: String, email :: String } User
  , addPost :: Gql.Mutation { title :: String, author :: String } Post
  , newPost :: Gql.Subscription Post
  }

schema :: EventSource Post -> forall gql. GraphQL Ctx ServerErrs gql
schema newPostSource =
  graphql @Schema
    { hello
    , greeting
    , users
    , user
    , posts
    , search
    , addUser
    , addPost
    , newPost: newPostSource
    }
  where
  hello = pure "world"

  greeting = pure "Welcome!"

  users = asks _.userRepo >>= _.findAll >>> toOm

  posts = asks _.postRepo >>= _.findAll >>> toOm

  user { name } = do
    { userRepo } <- ask
    userRepo.findByName name # toOm

  search { term } = do
    logInfo "Searching" { term }
    { userRepo, postRepo } <- ask
    allUsers <- userRepo.findAll # toOm
    allPosts <- postRepo.findAll # toOm
    let t = toLower term
    let matchingUsers = filter (\u -> contains (Pattern t) (toLower (un User u).name)) allUsers <#> UserResult
    let matchingPosts = filter (\p -> contains (Pattern t) (toLower (un Post p).title)) allPosts <#> PostResult
    pure (matchingUsers <> matchingPosts)

  addUser { name, email } = do
    logInfo "Adding user" { name, email }
    { userRepo } <- ask
    let user = User { name, age: 0, email: Email email, role: Viewer }
    userRepo.addUser user # toOm
    pure user

  addPost { title, author } = do
    logInfo "Adding post" { title, author }
    { postRepo } <- ask
    let post = mkPost title author
    postRepo.addPost post # toOm
    Sub.emit newPostSource post
    pure post

-- Errors

handleErrors
  :: forall a
   . { exception :: Error -> Aff a
     , wrongArgumentType :: String -> Aff a
     , queryError :: NonEmptyArray { message :: String } -> Aff a
     }
handleErrors =
  { exception: \err -> throwException err # liftEffect
  , wrongArgumentType: \err -> throwException (Exn.error err) # liftEffect
  , queryError: \errs -> throwException (Exn.error (show (_.message <$> errs))) # liftEffect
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
  , addUser: \user -> Ref.modify (flip snoc user) ref # liftEffect
  }

postRepoLayer :: OmLayer (postTable :: Ref (Array Post), scope :: Scope) () { postRepo :: PostRepo }
postRepoLayer = makeLayer do
  { postTable } <- ask
  pure { postRepo: makePostRepo postTable }

makePostRepo :: Ref (Array Post) -> PostRepo
makePostRepo ref =
  { findAll: Ref.read ref # liftEffect
  , addPost: \post -> Ref.modify (flip snoc post) ref # liftEffect
  }

-- Tables

userTableLayer :: Array User -> OmLayer (scope :: Scope) () { userTable :: Ref (Array User) }
userTableLayer initial = makeLayer $ Ref.new initial <#> { userTable: _ }

postTableLayer :: Array Post -> OmLayer (scope :: Scope) () { postTable :: Ref (Array Post) }
postTableLayer initial = makeLayer $ Ref.new initial <#> { postTable: _ }

newPostSourceLayer :: OmLayer (scope :: Scope) () { newPostSource :: EventSource Post }
newPostSourceLayer = makeLayer do
  liftEffect Sub.mkEventSource <#> { newPostSource: _ }
