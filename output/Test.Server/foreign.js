export const httpPostImpl = (url) => (body) => () =>
  fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: body,
  }).then((res) => res.text());

export const httpGetImpl = (url) => () => fetch(url).then((res) => res.text());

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
