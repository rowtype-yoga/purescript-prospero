export const jsonToGraphQLArgs = (json) => {
  const obj = JSON.parse(json);
  const args = Object.entries(obj)
    .map(([key, value]) => `${key}: ${JSON.stringify(value)}`)
    .join(", ");
  return `(${args})`;
};

export const substituteParams = (query) => (params) => {
  return query.replace(/\$([a-zA-Z_][a-zA-Z0-9_]*)/g, (_, name) => {
    const value = params[name];
    if (value === undefined) return "$" + name;
    return JSON.stringify(value);
  });
};
