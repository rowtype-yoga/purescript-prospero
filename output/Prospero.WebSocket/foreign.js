export const sendImpl = (ws) => (msg) => () => {
  ws.send(msg);
};

export const closeImpl = (ws) => () => {
  ws.close();
};

export const fromCallbacks = (send) => (close) => ({
  send: (msg) => send(msg)(),
  close: () => close(),
});
