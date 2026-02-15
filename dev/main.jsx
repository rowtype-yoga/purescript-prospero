import { createRoot } from "react-dom/client";
import { GraphiQL } from "graphiql";
import "graphiql/style.css";

const fetcher = async (graphQLParams) => {
  const response = await fetch("/graphql", {
    method: "POST",
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
    },
    body: JSON.stringify(graphQLParams),
  });
  return response.json();
};

createRoot(document.getElementById("graphiql")).render(
  <GraphiQL
    fetcher={fetcher}
    defaultQuery={`# Welcome to Prospero GraphiQL
#
# Try these queries:

{ users { name email age role status score favoriteEpisode } }
`}
  />,
);
