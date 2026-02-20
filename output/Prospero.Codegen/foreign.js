import { buildSchema, introspectionFromSchema } from "graphql";

export const introspectSDLImpl = (sdl) => {
  const schema = buildSchema(sdl);
  const result = introspectionFromSchema(schema);
  return result.__schema;
};
