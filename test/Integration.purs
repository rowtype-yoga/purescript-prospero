module Test.Integration
  ( integrationSpec
  ) where

import Prelude

import Data.Array as Array
import Data.Map as Map
import Data.Maybe (Maybe(..))
import Data.Newtype (class Newtype)
import Data.String (contains, Pattern(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Aff (Aff)
import Yoga.Om (Om)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Fetch (Method(..), fetch) as Fetch
import Prospero.Client (Selection(..), QueryResult(..), runQuery, runSelection) as Client
import Prospero.Fastify (simpleHandlers, runServeGraphQL, SimpleErrs)
import Prospero.Federation (EntityResolvers)
import Prospero.GqlQuery (Query, Mutation) as Gql
import Prospero.InputValue (InputValue(..)) as IV
import Prospero.Metadata (class IsGql, Object)
import Prospero.ResponseValue (ResponseValue(..))
import Prospero.RootResolver (GraphQL, graphql, withFederation)
import Prospero.SDL (toSDL, federationSDL)
import Prospero.Schema (resolve)
import Prospero.Step (Step(..))
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (fail, shouldEqual)
import Yoga.Fastify.Fastify as F

-- Domain: a tiny app with users and todos

newtype User = User { name :: String, email :: String }

derive instance Newtype User _
instance IsGql Object "User" User

newtype Todo = Todo { title :: String, done :: Boolean }

derive instance Newtype Todo _
instance IsGql Object "Todo" Todo

-- The shared type: client and server both see this

type AppQueries =
  { users :: Gql.Query Unit (Array User)
  , user :: Gql.Query { name :: String } (Maybe User)
  , todos :: Gql.Query Unit (Array Todo)
  , greeting :: Gql.Query Unit String
  }

type AppSchema =
  { users :: Gql.Query Unit (Array User)
  , user :: Gql.Query { name :: String } (Maybe User)
  , todos :: Gql.Query Unit (Array Todo)
  , greeting :: Gql.Query Unit String
  , addTodo :: Gql.Mutation { title :: String } String
  }

-- One schema, everything wired together

appSchema :: forall gql. Ref.Ref (Array Todo) -> GraphQL (Om {} SimpleErrs) gql
appSchema todosRef = do
  let
    entityResolvers :: EntityResolvers (Om {} SimpleErrs)
    entityResolvers = Map.fromFoldable
      [ "User" /\
          { keys: [ "name" ]
          , resolver: \rep -> case Map.lookup "name" rep of
              Just (IV.InputString n) ->
                resolve @(Om {} SimpleErrs) (User { name: n, email: n <> "@app.com" })
              _ -> PureStep NullValue
          }
      ]
  graphql @AppSchema
    { users: pure [ User { name: "Alice", email: "alice@app.com" }, User { name: "Bob", email: "bob@app.com" } ]
    , user: \{ name } -> pure case name of
        "Alice" -> Just (User { name: "Alice", email: "alice@app.com" })
        "Bob" -> Just (User { name: "Bob", email: "bob@app.com" })
        _ -> Nothing
    , todos: liftEffect (Ref.read todosRef)
    , greeting: pure "Welcome!"
    , addTodo: \{ title } -> do
        liftEffect $ Ref.modify_ (_ <> [ Todo { title, done: false } ]) todosRef
        pure ("Added: " <> title)
    }
    # withFederation entityResolvers

-- One server with everything

startApp :: Effect { server :: F.Fastify, todos :: Ref.Ref (Array Todo) }
startApp = do
  todos <- Ref.new []
  server <- F.fastify {}
  server # runServeGraphQL (appSchema todos) {} simpleHandlers
  pure { server, todos }

-- The test: one server, full journey

integrationSpec :: Spec Unit
integrationSpec = describe "Integration" do
  it "full journey: schema → server → typed client → queries → mutations → federation → SDL" do
    { server, todos: _ } <- liftEffect startApp
    address <- F.listen { port: F.Port 0 } server
    let url = address <> "/graphql"

    -- 1. Typed client: scalar query
    r1 <- Client.runQuery @AppQueries @"greeting" url {}
    case r1 of
      Client.Success d -> d.greeting `shouldEqual` "Welcome!"
      _ -> fail "greeting: expected Success"

    -- 2. Typed client: list with nested fields
    r2 <- Client.runQuery @AppQueries @"users { name email }" url {}
    case r2 of
      Client.Success d -> do
        Array.length d.users `shouldEqual` 2
        (map _.name d.users) `shouldEqual` [ "Alice", "Bob" ]
        (map _.email d.users) `shouldEqual` [ "alice@app.com", "bob@app.com" ]
      _ -> fail "users: expected Success"

    -- 3. Raw HTTP: query with arguments
    r3 <- httpPost url """{"query":"{ user(name: \"Alice\") { name email } }"}"""
    r3 `shouldEqual` """{"data":{"user":{"name":"Alice","email":"alice@app.com"}}}"""

    -- 4. Null for missing entity
    r4 <- httpPost url """{"query":"{ user(name: \"Nobody\") { name } }"}"""
    r4 `shouldEqual` """{"data":{"user":null}}"""

    -- 5. Todos start empty
    r5 <- httpPost url """{"query":"{ todos { title done } }"}"""
    r5 `shouldEqual` """{"data":{"todos":[]}}"""

    -- 6. Mutation: add a todo
    r6 <- httpPost url """{"query":"mutation { addTodo(title: \"Write tests\") }"}"""
    r6 `shouldEqual` """{"data":{"addTodo":"Added: Write tests"}}"""

    -- 7. Mutation with variables
    r7 <- httpPost url """{"query":"mutation($t: String!) { addTodo(title: $t) }","variables":{"t":"Ship it"}}"""
    r7 `shouldEqual` """{"data":{"addTodo":"Added: Ship it"}}"""

    -- 8. Todos now have both items (mutations were stateful)
    r8 <- httpPost url """{"query":"{ todos { title } }"}"""
    (contains (Pattern "Write tests") r8) `shouldEqual` true
    (contains (Pattern "Ship it") r8) `shouldEqual` true

    -- 9. Queries still work after mutations
    r9 <- httpPost url """{"query":"{ greeting }"}"""
    r9 `shouldEqual` """{"data":{"greeting":"Welcome!"}}"""

    -- 10. Introspection
    r10 <- httpPost url """{"query":"{ __typename }"}"""
    r10 `shouldEqual` """{"data":{"__typename":"Query"}}"""

    -- 11. GET request
    r11 <- httpGet (url <> "?query=%7B%20greeting%20%7D")
    r11 `shouldEqual` """{"data":{"greeting":"Welcome!"}}"""

    -- 12. Invalid query → error
    r12 <- Client.runSelection url {}
      (Client.Selection "{ !bad }" :: Client.Selection Unit { greeting :: String } ())
    case r12 of
      Client.Failure _ -> pure unit
      _ -> fail "invalid query: expected Failure"

    -- 13. Federation: _service SDL
    r13 <- httpPost url """{"query":"{ _service { sdl } }"}"""
    (contains (Pattern "@key(fields: \\\"name\\\")") r13) `shouldEqual` true

    -- 14. Federation: _entities resolves by key
    r14 <- httpPost url """{"query":"query($r: [_Any!]!) { _entities(representations: $r) { ... on User { name email } } }","variables":{"r":[{"__typename":"User","name":"Eve"}]}}"""
    (contains (Pattern "Eve") r14) `shouldEqual` true
    (contains (Pattern "Eve@app.com") r14) `shouldEqual` true

    -- 15. SDL looks right
    sdlRef <- Ref.new [] # liftEffect
    let sdl = toSDL (appSchema sdlRef)
    (contains (Pattern "type Query") sdl) `shouldEqual` true
    (contains (Pattern "greeting: String!") sdl) `shouldEqual` true
    (contains (Pattern "users: [User!]!") sdl) `shouldEqual` true
    (contains (Pattern "user(name: String!): User") sdl) `shouldEqual` true
    (contains (Pattern "todos: [Todo!]!") sdl) `shouldEqual` true
    (contains (Pattern "type Mutation") sdl) `shouldEqual` true
    (contains (Pattern "addTodo") sdl) `shouldEqual` true
    (contains (Pattern "type User") sdl) `shouldEqual` true
    (contains (Pattern "type Todo") sdl) `shouldEqual` true

    -- 16. Federation SDL
    let fsdl = federationSDL (appSchema sdlRef)
    (contains (Pattern "extend schema @link") fsdl) `shouldEqual` true
    (contains (Pattern "@key(fields: \"name\")") fsdl) `shouldEqual` true

    F.close server

-- HTTP helpers

httpPost :: String -> String -> Aff String
httpPost url body = do
  { text } <- Fetch.fetch url { method: Fetch.POST, body, headers: { "Content-Type": "application/json" } }
  text

httpGet :: String -> Aff String
httpGet url = do
  { text } <- Fetch.fetch url {}
  text
