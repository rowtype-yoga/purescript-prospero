# Prospero

A type-safe GraphQL server library for PureScript.

## Schema Validation

PureScript's type system prevents most invalid schemas at compile time: field type mismatches, missing resolvers, and incorrect argument types are all caught by the compiler.

The following edge cases are **not** validated and will surface at runtime (via SDL rendering or first query):

- **Duplicate GraphQL field names** — two record fields using `Named` overrides that map to the same GraphQL name
- **Empty object types** — a record with zero fields (valid PureScript, invalid GraphQL)
- **Invalid enum constructors** — a sum type with constructors that carry data (only nullary constructors are valid GraphQL enum values)
- **GraphQL name conflicts** — two different PureScript types mapping to the same GraphQL type name via `IsGql`

## Go

Prospero also runs on Go with [googoo](https://github.com/i-am-the-slime/iris-go-backend). The
`prospero-go` package in `packages/prospero-go` serves a schema whose resolvers run in `Mog`
(yoga-om on Go's `IO`, no Aff fibers): `serveGraphQL` answers `/graphql` on a
[yoga-http-mog](https://github.com/rowtype-yoga/purescript-yoga-http-mog) server next to its
typed REST routes, and `graphQLWebSocket` answers graphql-ws upgrades on a `Go.Net.HTTP` server.
Each request runs on its own goroutine, the effectful fields of an object on goroutines of their
own, and resolvers find the request's Go context in a `goContext` field of their context and its
headers and cookies in `requestHeaders` (`requestHeaders.header "Authorization"` or
`requestHeaders.cookie "session"`, say, for a mutation that needs a login). `responseHeaders.set`
adds a header to the answer: a `logIn` mutation sets its session cookie with
`responseHeaders.set "Set-Cookie" …`.

```purescript
type Resolver = Mog { users :: Ref (Array UserRecord), goContext :: Ref Context, requestHeaders :: RequestHeaders, responseHeaders :: ResponseHeaders } (wrongArgumentType :: String)

main = do
  server <- createServer defaultServerOptions
  registerAPIWith @API { users } { getUser } server
  serveGraphQL schema { users } server
  launchIO_ (void (listen { host: Host "127.0.0.1", port: Port 8080 } server))
```

Open http://127.0.0.1:8080/graphql in a browser and you get Apollo Sandbox, a GraphQL IDE. Its
loader comes from jsDelivr (`@apollo/sandbox@2.7.4`) and the IDE from Apollo's
`sandbox.embed.apollographql.com`, so the browser needs the internet. To turn it off, say in
production, use `serveGraphQLWith defaultGraphQLOptions { sandbox = false }`; to send its
subscriptions somewhere, set `subscriptionUrl`.

`packages/prospero-go/example` is that service in full: `googoo run --go -p prospero-go-example`
in `packages/prospero-go`. The specs that need no server run on both backends:
`googoo go --entry Test.CoreMain.main` builds them for Go.
