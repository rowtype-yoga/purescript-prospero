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
`go/` workspace has `Prospero.GoHTTP`, which serves a schema at `/graphql` on a
[yoga-go-http-om](https://github.com/rowtype-yoga/purescript-yoga-go-http-om) server next to its
typed REST routes, and answers graphql-ws upgrades on a `Go.Net.HTTP` server with `graphQLWS`.

```purescript
main = do
  server <- createServer defaultServerOptions
  registerAPIWith @API { users } { getUser } server
  runServeGraphQL (schema users) {} handleErrors server
  launchIO_ (void (listen { host: Host "127.0.0.1", port: Port 8080 } server))
```

`go/example` is that service in full: `googoo run --go -p prospero-go-example` in `go/`. The specs
that need no server run on both backends: `googoo go --entry Test.CoreMain.main` builds them for Go.
