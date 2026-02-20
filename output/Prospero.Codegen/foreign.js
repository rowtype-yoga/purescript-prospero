import { buildSchema, introspectionFromSchema } from "graphql";
import * as Maybe from "../Data.Maybe/index.js";

const toMaybe = (v) => v == null ? Maybe.Nothing.value : Maybe.Just.create(v);

const convertTypeRef = (ref) => {
  if (!ref) return null;
  return {
    name: toMaybe(ref.name),
    kind: ref.kind,
    ofType: toMaybe(ref.ofType ? convertTypeRef(ref.ofType) : null),
  };
};

const convertField = (f) => ({
  name: f.name,
  type: convertTypeRef(f.type),
  args: (f.args || []).map(convertInputValue),
  description: toMaybe(f.description),
  isDeprecated: f.isDeprecated || false,
  deprecationReason: toMaybe(f.deprecationReason),
});

const convertInputValue = (iv) => ({
  name: iv.name,
  type: convertTypeRef(iv.type),
  description: toMaybe(iv.description),
  defaultValue: toMaybe(iv.defaultValue),
});

const convertType = (t) => ({
  name: toMaybe(t.name),
  kind: t.kind,
  fields: toMaybe(t.fields ? t.fields.map(convertField) : null),
  description: toMaybe(t.description),
  enumValues: toMaybe(t.enumValues ? t.enumValues.map((v) => ({
    name: v.name,
    description: toMaybe(v.description),
    isDeprecated: v.isDeprecated || false,
    deprecationReason: toMaybe(v.deprecationReason),
  })) : null),
  possibleTypes: toMaybe(t.possibleTypes ? t.possibleTypes.map((pt) => ({ name: pt.name })) : null),
  inputFields: toMaybe(t.inputFields ? t.inputFields.map(convertInputValue) : null),
});

export const introspectSDLImpl = (sdl) => {
  const schema = buildSchema(sdl);
  const result = introspectionFromSchema(schema);
  const s = result.__schema;
  return {
    types: s.types.map(convertType),
    queryType: toMaybe(s.queryType),
    mutationType: toMaybe(s.mutationType),
    subscriptionType: toMaybe(s.subscriptionType),
  };
};
