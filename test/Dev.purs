module Test.Dev where

import Prelude

import Data.Generic.Rep (class Generic)
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff, launchAff_)
import Effect.Class (liftEffect)
import Effect.Console (log)
import Effect.Exception (throwException)
import Prospero.Fastify as PF
import Prospero.InputValue (class FromInputValue)
import Prospero.Metadata (GqlCustomScalar, GqlEnum, GqlInterface, GqlName, GqlUnion)
import Prospero.RootResolver (Schema, mkSchemaWithMutations)
import Prospero.Scalars (ID(..))
import Prospero.Schema (genericFromInputValue)
import Type.Function (type (#))
import Unsafe.Coerce (unsafeCoerce)
import Yoga.Fastify.Fastify as F
import Yoga.Om (Om, runOm)

-- Enums

data Status = Active | Inactive | Banned

derive instance Generic Status _
derive instance Eq Status
instance FromInputValue Status where
  fromInputValue = genericFromInputValue

data Role = Admin | Editor | Viewer

derive instance Generic Role _
derive instance Eq Role
instance FromInputValue Role where
  fromInputValue = genericFromInputValue

data Episode = NewHope | Empire | Jedi

derive instance Generic Episode _
derive instance Eq Episode
instance FromInputValue Episode where
  fromInputValue = genericFromInputValue

-- Custom scalars

type DateTime = String # GqlCustomScalar "DateTime"
type Email = String # GqlCustomScalar "Email"

-- Interfaces

type Node = { id :: ID, label :: String } # GqlInterface "Node"

-- Named object types

type User =
  { id :: ID
  , name :: String
  , email :: Email
  , age :: Int
  , role :: Role # GqlEnum "Role"
  , status :: Status # GqlEnum "Status"
  , score :: Number
  , favoriteEpisode :: Maybe (Episode # GqlEnum "Episode")
  , createdAt :: DateTime
  }
    # GqlName "User"

type Post =
  { id :: ID
  , title :: String
  , body :: String
  , published :: Boolean
  , author :: User
  , tags :: Array String
  , createdAt :: DateTime
  }
    # GqlName "Post"

type Comment =
  { id :: ID
  , text :: String
  , author :: User
  , post :: Post
  , createdAt :: DateTime
  }
    # GqlName "Comment"

-- Unions

data SearchResult = UserResult User | PostResult Post | CommentResult Comment

derive instance Generic SearchResult _

-- Coercion helper (phantom wrappers are zero-cost at runtime)

coerce :: forall a b. a -> b
coerce = unsafeCoerce

-- Data

alice :: User
alice = coerce
  { id: ID "user-1"
  , name: "Alice"
  , email: "alice@example.com"
  , age: 30
  , role: Admin
  , status: Active
  , score: 98.5
  , favoriteEpisode: Just Empire
  , createdAt: "2024-01-15T10:00:00Z"
  }

bob :: User
bob = coerce
  { id: ID "user-2"
  , name: "Bob"
  , email: "bob@example.com"
  , age: 25
  , role: Editor
  , status: Active
  , score: 72.3
  , favoriteEpisode: Just NewHope
  , createdAt: "2024-02-20T14:30:00Z"
  }

charlie :: User
charlie = coerce
  { id: ID "user-3"
  , name: "Charlie"
  , email: "charlie@example.com"
  , age: 35
  , role: Viewer
  , status: Inactive
  , score: 45.0
  , favoriteEpisode: Just Jedi
  , createdAt: "2024-03-10T09:15:00Z"
  }

diana :: User
diana = coerce
  { id: ID "user-4"
  , name: "Diana"
  , email: "diana@example.com"
  , age: 28
  , role: Editor
  , status: Active
  , score: 88.1
  , favoriteEpisode: Just Empire
  , createdAt: "2024-04-05T16:45:00Z"
  }

eve :: User
eve = coerce
  { id: ID "user-5"
  , name: "Eve"
  , email: "eve@example.com"
  , age: 22
  , role: Viewer
  , status: Banned
  , score: 15.7
  , favoriteEpisode: Nothing :: Maybe Episode
  , createdAt: "2024-05-01T08:00:00Z"
  }

users :: Array User
users = [ alice, bob, charlie, diana, eve ]

post1 :: Post
post1 = coerce
  { id: ID "post-1"
  , title: "Introduction to GraphQL"
  , body: "GraphQL is a query language for APIs that provides a complete description of the data."
  , published: true
  , author: alice
  , tags: [ "graphql", "api", "tutorial" ]
  , createdAt: "2024-06-01T12:00:00Z"
  }

post2 :: Post
post2 = coerce
  { id: ID "post-2"
  , title: "PureScript Type Safety"
  , body: "PureScript brings type safety to the frontend with a powerful type system."
  , published: true
  , author: bob
  , tags: [ "purescript", "types", "functional" ]
  , createdAt: "2024-06-15T09:00:00Z"
  }

post3 :: Post
post3 = coerce
  { id: ID "post-3"
  , title: "Building a GraphQL Server"
  , body: "Let's build a GraphQL server from scratch using PureScript and Prospero."
  , published: true
  , author: alice
  , tags: [ "graphql", "server", "purescript" ]
  , createdAt: "2024-07-01T15:00:00Z"
  }

post4 :: Post
post4 = coerce
  { id: ID "post-4"
  , title: "Draft: Advanced Unions"
  , body: "This is still a work in progress covering union types in GraphQL."
  , published: false
  , author: charlie
  , tags: [ "graphql", "advanced" ]
  , createdAt: "2024-07-20T11:00:00Z"
  }

post5 :: Post
post5 = coerce
  { id: ID "post-5"
  , title: "Functional Programming Patterns"
  , body: "Common patterns in functional programming including functors, monads, and applicatives."
  , published: true
  , author: diana
  , tags: [ "fp", "patterns", "purescript" ]
  , createdAt: "2024-08-01T08:00:00Z"
  }

posts :: Array Post
posts = [ post1, post2, post3, post4, post5 ]

comment1 :: Comment
comment1 = coerce
  { id: ID "comment-1"
  , text: "Great article!"
  , author: bob
  , post: post1
  , createdAt: "2024-06-02T10:00:00Z"
  }

comment2 :: Comment
comment2 = coerce
  { id: ID "comment-2"
  , text: "Very helpful, thanks!"
  , author: charlie
  , post: post1
  , createdAt: "2024-06-03T14:00:00Z"
  }

comment3 :: Comment
comment3 = coerce
  { id: ID "comment-3"
  , text: "I love PureScript!"
  , author: alice
  , post: post2
  , createdAt: "2024-06-16T11:00:00Z"
  }

comment4 :: Comment
comment4 = coerce
  { id: ID "comment-4"
  , text: "Can you elaborate on the type system?"
  , author: diana
  , post: post2
  , createdAt: "2024-06-17T09:30:00Z"
  }

comment5 :: Comment
comment5 = coerce
  { id: ID "comment-5"
  , text: "Looking forward to part 2!"
  , author: bob
  , post: post3
  , createdAt: "2024-07-02T16:00:00Z"
  }

allComments :: Array Comment
allComments = [ comment1, comment2, comment3, comment4, comment5 ]

-- Field accessors (phantom wrappers are erased at runtime)

getId :: forall a. a -> ID
getId a = (coerce a :: { id :: ID }).id

getName :: forall a. a -> String
getName a = (coerce a :: { name :: String }).name

getTitle :: forall a. a -> String
getTitle a = (coerce a :: { title :: String }).title

getPublished :: forall a. a -> Boolean
getPublished a = (coerce a :: { published :: Boolean }).published

getTags :: forall a. a -> Array String
getTags a = (coerce a :: { tags :: Array String }).tags

getRole' :: User -> Role
getRole' u = coerce (coerce u :: { role :: Role }).role

getStatus' :: User -> Status
getStatus' u = coerce (coerce u :: { status :: Status }).status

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

-- Helpers

foreign import filterArray :: forall a. (a -> Boolean) -> Array a -> Array a
foreign import includes :: forall a. a -> Array a -> Boolean
foreign import containsStr :: String -> String -> Boolean
foreign import toLower :: String -> String
foreign import arrayIdx :: forall a. Array a -> Int -> Maybe a

findById :: forall a. ID -> Array a -> Maybe a
findById (ID targetId) arr = go 0
  where
  go i = case arrayIdx arr i of
    Nothing -> Nothing
    Just a
      | let (ID s) = getId a in s == targetId -> Just a
      | otherwise -> go (i + 1)

findUserById :: forall ctx errs. ID -> Om ctx errs (Maybe User)
findUserById id = pure (findById id users)

-- Queries

type Queries ctx errs =
  { users :: Om ctx errs (Array User)
  , user :: { id :: ID } -> Om ctx errs (Maybe User)
  , usersByRole :: { role :: String } -> Om ctx errs (Array User)
  , usersByStatus :: { status :: String } -> Om ctx errs (Array User)
  , posts :: Om ctx errs (Array Post)
  , post :: { id :: ID } -> Om ctx errs (Maybe Post)
  , publishedPosts :: Om ctx errs (Array Post)
  , postsByTag :: { tag :: String } -> Om ctx errs (Array Post)
  , comments :: Om ctx errs (Array Comment)
  , search :: { term :: String } -> Om ctx errs (Array (SearchResult # GqlUnion "SearchResult"))
  , node :: { id :: ID } -> Om ctx errs (Maybe Node)
  , serverTime :: Om ctx errs DateTime
  , version :: Om ctx errs String
  }

queries :: Queries {} ()
queries =
  { users: pure users
  , user: \{ id } -> findUserById id
  , usersByRole: \{ role } -> pure (filterArray (\u -> showRole (getRole' u) == role) users)
  , usersByStatus: \{ status } -> pure (filterArray (\u -> showStatus (getStatus' u) == status) users)
  , posts: pure posts
  , post: \{ id } -> pure (findById id posts)
  , publishedPosts: pure (filterArray getPublished posts)
  , postsByTag: \{ tag } -> pure (filterArray (\p -> includes tag (getTags p)) posts)
  , comments: pure allComments
  , search: \{ term } -> do
      let t = toLower term
      let
        matchingUsers = filterArray (\u -> containsStr t (toLower (getName u))) users
          # map (\u -> coerce (UserResult u))
      let
        matchingPosts = filterArray (\p -> containsStr t (toLower (getTitle p))) posts
          # map (\p -> coerce (PostResult p))
      pure (matchingUsers <> matchingPosts)
  , node: \{ id: ID targetId } -> do
      let
        found = filterArray (\u -> let (ID s) = getId u in s == targetId) users
          # map (\u -> coerce { id: getId u, label: getName u } :: Node)
      let
        foundPosts = filterArray (\p -> let (ID s) = getId p in s == targetId) posts
          # map (\p -> coerce { id: getId p, label: getTitle p } :: Node)
      pure (arrayIdx (found <> foundPosts) 0)
  , serverTime: pure (coerce "2024-08-15T12:00:00Z")
  , version: pure "1.0.0"
  }

-- Mutations

type Mutations ctx errs =
  { createUser :: { name :: String, email :: String } -> Om ctx errs User
  , updateUserStatus :: { id :: ID, status :: String } -> Om ctx errs (Maybe User)
  , createPost :: { title :: String, body :: String, authorId :: ID } -> Om ctx errs (Maybe Post)
  , deletePost :: { id :: ID } -> Om ctx errs Boolean
  }

mutations :: Mutations {} ()
mutations =
  { createUser: \{ name, email } -> pure
      ( coerce
          { id: ID "user-new"
          , name
          , email
          , age: 0
          , role: Viewer
          , status: Active
          , score: 0.0
          , favoriteEpisode: Nothing :: Maybe Episode
          , createdAt: "2024-08-15T12:00:00Z"
          }
      )
  , updateUserStatus: \{ id, status } -> do
      mUser <- findUserById id
      let s = parseStatus status
      pure (map (\u -> coerce ((coerce u :: { status :: Status }) { status = s })) mUser)
  , createPost: \{ title, body, authorId } -> do
      mAuthor <- findUserById authorId
      pure
        ( map
            ( \author -> coerce
                { id: ID "post-new"
                , title
                , body
                , published: false
                , author
                , tags: ([] :: Array String)
                , createdAt: "2024-08-15T12:00:00Z"
                }
            )
            mAuthor
        )
  , deletePost: \{ id } -> pure case findById id posts of
      Nothing -> false
      Just _ -> true
  }

-- Schema

schema :: forall gql. Schema {} () gql
schema = mkSchemaWithMutations queries mutations

runOm' :: forall a. Om {} () a -> Aff a
runOm' = runOm {} { exception: \err -> liftEffect (throwException err) }

-- Server

main :: Effect Unit
main = launchAff_ do
  server <- liftEffect do
    s <- F.fastify {}
    PF.serveGraphQL schema runOm' s
    pure s
  _ <- F.listen { port: F.Port 4000, host: F.Host "0.0.0.0" } server
  liftEffect $ log "GraphQL running on http://localhost:4000/graphql"
  liftEffect $ log "Run 'bunx vite --config dev/vite.config.js' for GraphiQL"
