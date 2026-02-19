import { WebSocketServer } from "ws";
import http from "http";

export const startWSServerImpl = (onConnection) => (onError, onSuccess) => {
  const server = http.createServer();
  const wss = new WebSocketServer({ server });
  wss.on("connection", (ws) => {
    onConnection(ws)();
  });
  server.listen(0, () => {
    const port = server.address().port;
    onSuccess({
      url: `ws://localhost:${port}`,
      close: () => {
        wss.close();
        server.close();
      },
    });
  });
  return (cancelError, onCancelerError, onCancelerSuccess) => {
    wss.close();
    server.close();
    onCancelerSuccess();
  };
};

export const closeWSServerImpl = (server) => () => {
  server.close();
};

export const wsServerUrlImpl = (server) => server.url;
