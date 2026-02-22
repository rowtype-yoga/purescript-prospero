// Inject __typename into any selection set containing fragment spreads (... on Type)
export const injectTypename = (query) => {
  // Find each balanced { ... } block and inject __typename if it contains "... on"
  let result = "";
  let i = 0;
  while (i < query.length) {
    if (query[i] === "{") {
      // Find the matching closing brace
      let depth = 1;
      let j = i + 1;
      while (j < query.length && depth > 0) {
        if (query[j] === "{") depth++;
        else if (query[j] === "}") depth--;
        j++;
      }
      const inner = query.slice(i + 1, j - 1);
      if (/\.\.\.\s+on\s+/.test(inner)) {
        result += "{ __typename " + inner + "}";
      } else {
        result += "{" + injectTypename(inner) + "}";
      }
      i = j;
    } else {
      result += query[i];
      i++;
    }
  }
  return result;
};

export const jsonToGraphQLArgs = (json) => {
  const obj = JSON.parse(json);
  const args = Object.entries(obj)
    .map(([key, value]) => `${key}: ${JSON.stringify(value)}`)
    .join(", ");
  return `(${args})`;
};

export const substituteParamsImpl = (query) => (paramsJson) => {
  const params = JSON.parse(paramsJson);
  return query.replace(/\$([a-zA-Z_][a-zA-Z0-9_]*)/g, (_, name) => {
    const value = params[name];
    if (value === undefined) return "$" + name;
    return JSON.stringify(value);
  });
};
