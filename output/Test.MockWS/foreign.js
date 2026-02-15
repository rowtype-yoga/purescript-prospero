export const mkMockWS = () => {
  const handlers = {};
  const sent = [];
  return {
    on: (event, handler) => { handlers[event] = handler; },
    send: (msg) => { sent.push(msg); },
    _handlers: handlers,
    _sent: sent,
  };
};

export const mockSent = (ws) => () => ws._sent;

export const mockReceive = (ws) => (msg) => () => {
  if (ws._handlers.message) ws._handlers.message(msg);
};

export const mockClose = (ws) => () => {
  if (ws._handlers.close) ws._handlers.close();
};
