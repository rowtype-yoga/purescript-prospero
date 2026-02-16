export const jsonToGraphQLArgs = (json) => {
  const obj = JSON.parse(json);
  const args = Object.entries(obj)
    .map(([key, value]) => `${key}: ${JSON.stringify(value)}`)
    .join(", ");
  return `(${args})`;
};
