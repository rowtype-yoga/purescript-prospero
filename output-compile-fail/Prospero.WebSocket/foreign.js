export const sendImpl = (ws) => (msg) => () => {
  ws.send(msg);
};

export const closeImpl = (ws) => () => {
  ws.close();
};
