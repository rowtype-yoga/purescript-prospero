import { defineConfig } from "vite";

export default defineConfig({
  root: "./dev",
  esbuild: {
    jsxFactory: "React.createElement",
    jsxFragment: "React.Fragment",
  },
  server: {
    port: 3000,
    proxy: {
      "/graphql": "http://localhost:4000",
    },
  },
});
