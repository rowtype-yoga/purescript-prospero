export const connectImpl = (url) => (onOpen) => (onMessage) => (onClose) => (onError) => () => {
  const ws = new WebSocket(url, ["graphql-transport-ws"]);
  ws.addEventListener("open", () => onOpen(ws)());
  ws.addEventListener("message", (event) => onMessage(typeof event.data === "string" ? event.data : event.data.toString())());
  ws.addEventListener("close", () => onClose());
  ws.addEventListener("error", (err) => onError(err.message || "WebSocket error")());
  return ws;
};

export const sendImpl = (ws) => (msg) => () => {
  ws.send(msg);
};

export const closeImpl = (ws) => () => {
  ws.close();
};
