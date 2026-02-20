export const mkFakeWS = () => {
  const sent = [];
  return {
    send: (msg) => { sent.push(msg); },
    close: () => {},
    _sent: sent,
  };
};

export const fakeSent = (ws) => () => ws._sent;
