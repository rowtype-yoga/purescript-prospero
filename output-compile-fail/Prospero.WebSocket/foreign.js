import { WebSocketServer } from "ws";

export const createWsServerImpl = (options) => () => {
  return new WebSocketServer(options);
};

export const onConnectionImpl = (wss) => (handler) => () => {
  wss.on("connection", (ws) => {
    handler(ws)();
  });
};

export const onMessageImpl = (ws) => (handler) => () => {
  ws.on("message", (data) => {
    handler(data.toString())();
  });
};

export const onCloseImpl = (ws) => (handler) => () => {
  ws.on("close", () => {
    handler();
  });
};

export const sendImpl = (ws) => (msg) => () => {
  ws.send(msg);
};
