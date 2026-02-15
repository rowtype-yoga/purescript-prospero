export const graphiqlHtml = `<!DOCTYPE html>
<html>
<head>
  <title>Prospero GraphiQL</title>
  <style>body { margin: 0; height: 100vh; } #graphiql { height: 100vh; }</style>
  <link rel="stylesheet" href="https://unpkg.com/graphiql@3.7.2/graphiql.min.css" />
</head>
<body>
  <div id="graphiql"></div>
  <script crossorigin src="https://unpkg.com/react@18/umd/react.production.min.js"></script>
  <script crossorigin src="https://unpkg.com/react-dom@18/umd/react-dom.production.min.js"></script>
  <script crossorigin src="https://unpkg.com/graphiql@3.7.2/graphiql.min.js"></script>
  <script>
    const root = ReactDOM.createRoot(document.getElementById('graphiql'));
    root.render(
      React.createElement(GraphiQL, {
        fetcher: GraphiQL.createFetcher({ url: '/graphql' }),
        defaultQuery: \`# Welcome to Prospero GraphiQL
#
# Try these queries:
#
#   { hello }
#   { characters { name age } }
#   { character(name: "Alice") { name age } }
#   { __schema { types { name kind } } }

{ characters { name age } }
\`,
      })
    );
  </script>
</body>
</html>`;
