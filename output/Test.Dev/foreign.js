import * as Maybe from "../Data.Maybe/index.js";

export const filterArray = (pred) => (arr) => arr.filter((x) => pred(x));
export const includes = (item) => (arr) => arr.includes(item);
export const containsStr = (needle) => (haystack) => haystack.includes(needle);
export const toLower = (s) => s.toLowerCase();
export const arrayIdx = (arr) => (i) =>
  i >= 0 && i < arr.length ? new Maybe.Just(arr[i]) : Maybe.Nothing.value;
