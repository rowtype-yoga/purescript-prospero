import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    include: ["output/Test.CompileFail/index.js"],
    globals: true,
    environment: "jsdom",
    testTimeout: 120000,
    hookTimeout: 120000,
  },
});
