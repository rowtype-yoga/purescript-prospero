export const startWSServerImpl = (onConnection) => (onError, onSuccess) => {
  const handlers = new WeakMap();

  const server = Bun.serve({
    port: 0,
    fetch(req, server) {
      const upgraded = server.upgrade(req);
      if (upgraded) return undefined;
      return new Response("Not found", { status: 404 });
    },
    websocket: {
      open(ws) {
        const cbs = onConnection(ws)();
        handlers.set(ws, cbs);
      },
      message(ws, message) {
        const cbs = handlers.get(ws);
        if (cbs) cbs.onMessage(typeof message === "string" ? message : message.toString())();
      },
      close(ws) {
        const cbs = handlers.get(ws);
        if (cbs) cbs.onClose();
        handlers.delete(ws);
      },
    },
  });

  onSuccess({
    url: `ws://localhost:${server.port}`,
    close: () => { server.stop(); },
  });

  return (cancelError, onCancelerError, onCancelerSuccess) => {
    server.stop();
    onCancelerSuccess();
  };
};

export const closeWSServerImpl = (server) => () => {
  server.close();
};

export const wsServerUrlImpl = (server) => server.url;
