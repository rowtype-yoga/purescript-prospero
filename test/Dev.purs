module Test.Dev where

import Prelude

import Data.Array (elem, filter, head)
import Data.Generic.Rep (class Generic)
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype, un)
import Data.Variant (Variant)
import Data.String (Pattern(..), contains, toLower)
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Class.Console (log)
import Effect.Exception (throwException)
import Effect.Exception as Exn
import Effect.Ref (Ref)
import Effect.Ref as Ref
import Prospero (class IsGql, class FromInputValue, Object, Enum, Union, Interface, Scalar, GraphQL, ID(..), genericFromInputValue, runServeGraphQL)
import Prospero.RootResolver (mkGraphQLWithMutations)
import Prospero.VariantHelper (tag)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, ask)

-- Enums

data Status = Active | Inactive | Banned

derive instance Generic Status _
derive instance Eq Status
instance FromInputValue Status where
  fromInputValue = genericFromInputValue

instance IsGql Enum "Status" Status

data Role = Admin | Editor | Viewer

derive instance Generic Role _
derive instance Eq Role
instance FromInputValue Role where
  fromInputValue = genericFromInputValue

instance IsGql Enum "Role" Role

data Episode = NewHope | Empire | Jedi

derive instance Generic Episode _
derive instance Eq Episode
instance FromInputValue Episode where
  fromInputValue = genericFromInputValue

instance IsGql Enum "Episode" Episode

-- Custom scalars

newtype DateTime = DateTime String

derive instance Newtype DateTime _
instance IsGql Scalar "DateTime" DateTime

newtype Email = Email String

derive instance Newtype Email _
instance IsGql Scalar "Email" Email

-- Interfaces

newtype Node = Node { id :: ID, label :: String }

derive instance Newtype Node _
instance IsGql Interface "Node" Node

-- Named object types

newtype User = User
  { id :: ID
  , name :: String
  , email :: Email
  , age :: Int
  , role :: Role
  , status :: Status
  , score :: Number
  , favoriteEpisode :: Maybe Episode
  , createdAt :: DateTime
  }

derive instance Newtype User _
instance IsGql Object "User" User

newtype Post = Post
  { id :: ID
  , title :: String
  , body :: String
  , published :: Boolean
  , author :: User
  , tags :: Array String
  , createdAt :: DateTime
  }

derive instance Newtype Post _
instance IsGql Object "Post" Post

newtype Comment = Comment
  { id :: ID
  , text :: String
  , author :: User
  , post :: Post
  , createdAt :: DateTime
  }

derive instance Newtype Comment _
instance IsGql Object "Comment" Comment

-- Unions

newtype SearchResult = SearchResult (Variant ("User" :: User, "Post" :: Post, "Comment" :: Comment))

derive instance Newtype SearchResult _
instance IsGql Union "SearchResult" SearchResult

-- Data

alice :: User
alice = User
  { id: ID "user-1"
  , name: "Alice"
  , email: Email "alice@example.com"
  , age: 30
  , role: Admin
  , status: Active
  , score: 98.5
  , favoriteEpisode: Just Empire
  , createdAt: DateTime "2024-01-15T10:00:00Z"
  }

bob :: User
bob = User
  { id: ID "user-2"
  , name: "Bob"
  , email: Email "bob@example.com"
  , age: 25
  , role: Editor
  , status: Active
  , score: 72.3
  , favoriteEpisode: Just NewHope
  , createdAt: DateTime "2024-02-20T14:30:00Z"
  }

charlie :: User
charlie = User
  { id: ID "user-3"
  , name: "Charlie"
  , email: Email "charlie@example.com"
  , age: 35
  , role: Viewer
  , status: Inactive
  , score: 45.0
  , favoriteEpisode: Just Jedi
  , createdAt: DateTime "2024-03-10T09:15:00Z"
  }

diana :: User
diana = User
  { id: ID "user-4"
  , name: "Diana"
  , email: Email "diana@example.com"
  , age: 28
  , role: Editor
  , status: Active
  , score: 88.1
  , favoriteEpisode: Just Empire
  , createdAt: DateTime "2024-04-05T16:45:00Z"
  }

eve :: User
eve = User
  { id: ID "user-5"
  , name: "Eve"
  , email: Email "eve@example.com"
  , age: 22
  , role: Viewer
  , status: Banned
  , score: 15.7
  , favoriteEpisode: Nothing
  , createdAt: DateTime "2024-05-01T08:00:00Z"
  }

users :: Array User
users = [ alice, bob, charlie, diana, eve ]

post1 :: Post
post1 = Post
  { id: ID "post-1"
  , title: "Introduction to GraphQL"
  , body: "GraphQL is a query language for APIs that provides a complete description of the data."
  , published: true
  , author: alice
  , tags: [ "graphql", "api", "tutorial" ]
  , createdAt: DateTime "2024-06-01T12:00:00Z"
  }

post2 :: Post
post2 = Post
  { id: ID "post-2"
  , title: "PureScript Type Safety"
  , body: "PureScript brings type safety to the frontend with a powerful type system."
  , published: true
  , author: bob
  , tags: [ "purescript", "types", "functional" ]
  , createdAt: DateTime "2024-06-15T09:00:00Z"
  }

post3 :: Post
post3 = Post
  { id: ID "post-3"
  , title: "Building a GraphQL Server"
  , body: "Let's build a GraphQL server from scratch using PureScript and Prospero."
  , published: true
  , author: alice
  , tags: [ "graphql", "server", "purescript" ]
  , createdAt: DateTime "2024-07-01T15:00:00Z"
  }

post4 :: Post
post4 = Post
  { id: ID "post-4"
  , title: "Draft: Advanced Unions"
  , body: "This is still a work in progress covering union types in GraphQL."
  , published: false
  , author: charlie
  , tags: [ "graphql", "advanced" ]
  , createdAt: DateTime "2024-07-20T11:00:00Z"
  }

post5 :: Post
post5 = Post
  { id: ID "post-5"
  , title: "Functional Programming Patterns"
  , body: "Common patterns in functional programming including functors, monads, and applicatives."
  , published: true
  , author: diana
  , tags: [ "fp", "patterns", "purescript" ]
  , createdAt: DateTime "2024-08-01T08:00:00Z"
  }

posts :: Array Post
posts = [ post1, post2, post3, post4, post5 ]

comment1 :: Comment
comment1 = Comment
  { id: ID "comment-1"
  , text: "Great article!"
  , author: bob
  , post: post1
  , createdAt: DateTime "2024-06-02T10:00:00Z"
  }

comment2 :: Comment
comment2 = Comment
  { id: ID "comment-2"
  , text: "Very helpful, thanks!"
  , author: charlie
  , post: post1
  , createdAt: DateTime "2024-06-03T14:00:00Z"
  }

comment3 :: Comment
comment3 = Comment
  { id: ID "comment-3"
  , text: "I love PureScript!"
  , author: alice
  , post: post2
  , createdAt: DateTime "2024-06-16T11:00:00Z"
  }

comment4 :: Comment
comment4 = Comment
  { id: ID "comment-4"
  , text: "Can you elaborate on the type system?"
  , author: diana
  , post: post2
  , createdAt: DateTime "2024-06-17T09:30:00Z"
  }

comment5 :: Comment
comment5 = Comment
  { id: ID "comment-5"
  , text: "Looking forward to part 2!"
  , author: bob
  , post: post3
  , createdAt: DateTime "2024-07-02T16:00:00Z"
  }

allComments :: Array Comment
allComments = [ comment1, comment2, comment3, comment4, comment5 ]

-- Helpers

showRole :: Role -> String
showRole = case _ of
  Admin -> "Admin"
  Editor -> "Editor"
  Viewer -> "Viewer"

showStatus :: Status -> String
showStatus = case _ of
  Active -> "Active"
  Inactive -> "Inactive"
  Banned -> "Banned"

parseStatus :: String -> Status
parseStatus = case _ of
  "Inactive" -> Inactive
  "Banned" -> Banned
  _ -> Active

findById :: ID -> Array User -> Maybe User
findById targetId = filter (\(User { id }) -> id == targetId) >>> head

findPostById :: ID -> Maybe Post
findPostById targetId = filter (\p -> (un Post p).id == targetId) posts # head

findUserById :: forall ctx errs. ID -> Om ctx errs (Maybe User)
findUserById id = pure (findById id users)

-- Context & errors

type Ctx = { requestCount :: Ref Int }

type Errs :: Row Type
type Errs = (wrongArgumentType :: String)

-- Queries

type Queries =
  { users :: Om Ctx Errs (Array User)
  , user :: { id :: ID } -> Om Ctx Errs (Maybe User)
  , usersByRole :: { role :: String } -> Om Ctx Errs (Array User)
  , usersByStatus :: { status :: String } -> Om Ctx Errs (Array User)
  , posts :: Om Ctx Errs (Array Post)
  , post :: { id :: ID } -> Om Ctx Errs (Maybe Post)
  , publishedPosts :: Om Ctx Errs (Array Post)
  , postsByTag :: { tag :: String } -> Om Ctx Errs (Array Post)
  , comments :: Om Ctx Errs (Array Comment)
  , search :: { term :: String } -> Om Ctx Errs (Array SearchResult)
  , node :: { id :: ID } -> Om Ctx Errs (Maybe Node)
  , serverTime :: Om Ctx Errs DateTime
  , version :: Om Ctx Errs String
  , stats :: Om Ctx Errs String
  }

queries :: Queries
queries =
  { users: pure users
  , user: \{ id } -> findUserById id
  , usersByRole: \{ role } -> pure (filter (\(User u) -> showRole u.role == role) users)
  , usersByStatus: \{ status } -> pure (filter (\u -> showStatus (un User u).status == status) users)
  , posts: pure posts
  , post: \{ id } -> pure (findPostById id)
  , publishedPosts: pure (filter (\p -> (un Post p).published) posts)
  , postsByTag: \{ tag } -> pure (filter (\p -> elem tag (un Post p).tags) posts)
  , comments: pure allComments
  , search: \{ term } -> do
      let t = toLower term
      let matchingUsers = filter (\u -> contains (Pattern t) (toLower (un User u).name)) users # map (tag @"User")
      let matchingPosts = filter (\p -> contains (Pattern t) (toLower (un Post p).title)) posts # map (tag @"Post")
      pure (matchingUsers <> matchingPosts)
  , node: \{ id: targetId } -> do
      let
        found = filter (\u -> (un User u).id == targetId) users
          # map (\u -> Node { id: (un User u).id, label: (un User u).name })
      let
        foundPosts = filter (\p -> (un Post p).id == targetId) posts
          # map (\p -> Node { id: (un Post p).id, label: (un Post p).title })
      pure (head (found <> foundPosts))
  , serverTime: pure (DateTime "2024-08-15T12:00:00Z")
  , version: pure "1.0.0"
  , stats: do
      ctx <- ask
      count <- Ref.modify (_ + 1) ctx.requestCount # liftEffect
      pure ("Requests served: " <> show count)
  }

-- Mutations

type Mutations =
  { createUser :: { name :: String, email :: String } -> Om Ctx Errs User
  , updateUserStatus :: { id :: ID, status :: String } -> Om Ctx Errs (Maybe User)
  , createPost :: { title :: String, body :: String, authorId :: ID } -> Om Ctx Errs (Maybe Post)
  , deletePost :: { id :: ID } -> Om Ctx Errs Boolean
  }

mutations :: Mutations
mutations =
  { createUser: \{ name, email } -> pure $ User
      { id: ID "user-new"
      , name
      , email: Email email
      , age: 0
      , role: Viewer
      , status: Active
      , score: 0.0
      , favoriteEpisode: Nothing
      , createdAt: DateTime "2024-08-15T12:00:00Z"
      }
  , updateUserStatus: \{ id, status } -> do
      mUser <- findUserById id
      let s = parseStatus status
      pure (map (\(User u) -> User (u { status = s })) mUser)
  , createPost: \{ title, body, authorId } -> do
      mAuthor <- findUserById authorId
      pure $ map
        ( \author -> Post
            { id: ID "post-new"
            , title
            , body
            , published: false
            , author
            , tags: []
            , createdAt: DateTime "2024-08-15T12:00:00Z"
            }
        )
        mAuthor
  , deletePost: \{ id } -> pure case findPostById id of
      Nothing -> false
      Just _ -> true
  }

-- Schema

schema :: forall gql. GraphQL (Om Ctx Errs) gql
schema = mkGraphQLWithMutations queries mutations

devHandleErrors :: forall a. { exception :: Exn.Error -> Aff a, wrongArgumentType :: String -> Aff a }
devHandleErrors =
  { exception: \err -> liftEffect (throwException err)
  , wrongArgumentType: \err -> liftEffect (throwException (Exn.error (show err)))
  }

-- Server

main :: Effect Unit
main = launchAff_ do
  ref <- Ref.new 0 # liftEffect
  server <- F.fastify {} # liftEffect
  server # runServeGraphQL schema { requestCount: ref } devHandleErrors # liftEffect
  _ <- F.listen { port: F.Port 4000, host: F.Host "0.0.0.0" } server
  log "GraphQL running on http://localhost:4000/graphql"
  log "Run 'bunx vite --config dev/vite.config.js' for GraphiQL"
