-- | `sandbox.embed.apollographql.com`, which Apollo hosts and doesn't version. The iframe hands
-- | every request, introspection included, to `handleRequest`, which fetches from this page: the
-- | request goes to the endpoint on the page's own origin, so a local server needs no CORS setup.| Apollo Sandbox, a GraphQL IDE, as one full-page HTML page. Its loader comes from jsDelivr at a
-- | pinned version (`@apollo/sandbox@2.7.4`); the IDE itself runs in an iframe from
-- | `sandbox.embed.apollographql.com`, which Apollo hosts and doesn't version. Queries go from this
-- | page to the endpoint that served it, so a local server needs no CORS setup.
module Prospero.Sandbox
  ( sandboxPage
  ) where

import Prelude

import Data.Maybe (Maybe, maybe)
import Yoga.JSON (writeJSON)

-- | The page, sending queries to `endpoint` on the page's own origin and, given a websocket URL,
-- | subscriptions over graphql-ws to it.
sandboxPage :: { endpoint :: String, subscriptionUrl :: Maybe String } -> String
sandboxPage { endpoint, subscriptionUrl } =
  """<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>GraphQL Sandbox</title>
  <style>html, body { margin: 0; height: 100%; background: #0f1115; } #sandbox { height: 100vh; }</style>
</head>
<body>
  <div id="sandbox"></div>
  <script type="module">
    import { ApolloSandbox } from "https://cdn.jsdelivr.net/npm/@apollo/sandbox@2.7.4/+esm";
    new ApolloSandbox({
      target: "#sandbox",
      initialEndpoint: location.origin + """
    <> quoted endpoint
    <> ""","""
    <> subscriptionOption
    <> """
      handleRequest: (url, options) => fetch(url, { ...options, credentials: "same-origin" }),
      endpointIsEditable: false,
      runTelemetry: false
    });
  </script>
</body>
</html>
"""
  where
  subscriptionOption = subscriptionUrl # maybe ""
    \url -> "\n      initialSubscriptionEndpoint: " <> quoted url <> ","

  quoted text = writeJSON text
