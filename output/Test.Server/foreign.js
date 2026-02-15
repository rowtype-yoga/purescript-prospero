// HTTP POST with fetch - returns Effect (Promise String)
export const httpPostImpl = (url) => (body) => () =>
  fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: body,
  }).then((res) => res.text());

// Assert string contains substring - returns Effect (Promise Unit)
export const assertContainsImpl = (needle) => (haystack) => () =>
  new Promise((resolve, reject) => {
    if (haystack.includes(needle)) {
      resolve();
    } else {
      reject(
        new Error(
          "Expected string to contain '" + needle + "' but got: " + haystack,
        ),
      );
    }
  });

// JS null value
export const jsNull = null;

// Foreign helpers for ResponseValue conversion
export const jsTypeOf = (x) => typeof x;
export const jsIsArray = (x) => Array.isArray(x);
export const jsIsNull = (x) => x === null || x === undefined;
export const jsIsInteger = (x) => Number.isInteger(x);
export const jsKeys = (x) => Object.keys(x).sort();
export const jsIndex = (key) => (obj) => obj[key];
export const jsToString = (x) => x;
export const jsToNumber = (x) => x;
export const jsToInt = (x) => x;
export const jsToBoolean = (x) => x;
export const jsToArray = (x) => x;

// Build a plain JS object from an array of key-value pairs
export const jsFromEntries = (pairs) => {
  const obj = {};
  for (const pair of pairs) {
    obj[pair.key] = pair.value;
  }
  return obj;
};
