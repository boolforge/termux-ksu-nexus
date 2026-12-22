#!/data/data/com.termux/files/usr/bin/node
import http from 'node:http';
import https from 'node:https';

const HOST = '127.0.0.1';
const PORT = 8317;
const UPSTREAM = 'api.openai.com';
const server = http.createServer((req, res) => {
  if (req.method === 'GET' && req.url === '/health') {
    res.writeHead(200, {'content-type':'application/json'});
    res.end('{"ok":true,"service":"mb-responses-proxy"}');
    return;
  }
  if (!['POST','GET'].includes(req.method) || !/^\/v1\/(responses|models)(\?|$)/.test(req.url || '')) {
    res.writeHead(404, {'content-type':'application/json'});
    res.end('{"error":"unsupported endpoint"}');
    return;
  }
  const headers = {...req.headers, host: UPSTREAM, connection: 'close'};
  delete headers['content-length'];
  const upstream = https.request({hostname:UPSTREAM,port:443,path:req.url,method:req.method,headers}, (up) => {
    res.writeHead(up.statusCode || 502, up.headers);
    up.pipe(res);
  });
  upstream.setTimeout(120000, () => upstream.destroy(new Error('upstream timeout')));
  upstream.on('error', (err) => {
    if (!res.headersSent) res.writeHead(502, {'content-type':'application/json'});
    res.end(JSON.stringify({error:'upstream unavailable',message:err.message}));
  });
  req.pipe(upstream);
});
server.listen(PORT, HOST, () => process.stderr.write(`mb-responses-proxy listening on http://${HOST}:${PORT}\n`));
server.on('clientError', (_err, socket) => socket.end('HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n'));
