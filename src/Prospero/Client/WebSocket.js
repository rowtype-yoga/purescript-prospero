import WebSocket from "ws";

export const connectImpl = (url) => (onOpen) => (onMessage) => (onClose) => (onError) => () => {
  const ws = new WebSocket(url, ["graphql-transport-ws"]);
  ws.on("open", () => onOpen());
  ws.on("message", (data) => onMessage(data.toString())());
  ws.on("close", () => onClose());
  ws.on("error", (err) => onError(err.message)());
  return ws;
};

export const sendImpl = (ws) => (msg) => () => {
  ws.send(msg);
};

export const closeImpl = (ws) => () => {
  ws.close();
};
