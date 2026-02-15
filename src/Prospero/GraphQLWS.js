export const jsonParse = (str) => {
  try { return JSON.parse(str); }
  catch (_) { return null; }
};
