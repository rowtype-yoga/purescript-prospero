-- | GraphiQL, the in-browser GraphQL IDE, as one HTML page that loads its scripts from unpkg at
-- | pinned versions and sends its queries to the endpoint that served it.
module Prospero.GraphiQL
  ( graphiQLPage
  ) where

import Prelude

import Data.Maybe (Maybe, maybe)
import Yoga.JSON (writeJSON)

-- | The page, sending queries to `endpoint` and, given a websocket URL, subscriptions over
-- | graphql-ws to it.
graphiQLPage :: { endpoint :: String, subscriptionUrl :: Maybe String } -> String
graphiQLPage { endpoint, subscriptionUrl } =
  """<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>GraphiQL</title>
  <style>body { margin: 0; height: 100vh; } #graphiql { height: 100vh; }</style>
  <link rel="stylesheet" href="https://unpkg.com/graphiql@3.7.1/graphiql.min.css">
  <script crossorigin src="https://unpkg.com/react@18.3.1/umd/react.production.min.js"></script>
  <script crossorigin src="https://unpkg.com/react-dom@18.3.1/umd/react-dom.production.min.js"></script>
  <script crossorigin src="https://unpkg.com/graphiql@3.7.1/graphiql.min.js"></script>
"""
    <> subscriptionScript
    <> """</head>
<body>
  <div id="graphiql">Loading GraphiQL…</div>
  <script>
    const fetcher = GraphiQL.createFetcher({ url: """
    <> quoted endpoint
    <> subscriptionOption
    <> """ });
    ReactDOM.createRoot(document.getElementById("graphiql")).render(React.createElement(GraphiQL, { fetcher }));
  </script>
</body>
</html>
"""
  where
  subscriptionScript = subscriptionUrl # maybe ""
    (const """  <script crossorigin src="https://unpkg.com/graphql-ws@5.16.0/umd/graphql-ws.min.js"></script>
""")

  subscriptionOption = subscriptionUrl # maybe ""
    \url -> ", wsClient: graphqlWs.createClient({ url: " <> quoted url <> " })"

  quoted text = writeJSON text
