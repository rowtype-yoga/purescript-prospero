export const serveImpl = (opts) => Bun.serve(opts);
export const stopImpl = (server) => server.stop();
export const portImpl = (server) => server.port;
export const upgradeImpl = (req, data, server) => server.upgrade(req, { data });
export const wsDataImpl = (ws) => ws.data;
export const setWsDataImpl = (ws, data) => { ws.data = data; };
