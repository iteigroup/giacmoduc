import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';

const html = await readFile(new URL('index.html', import.meta.url));
const banner = await readFile(new URL('students.png', import.meta.url));
const poster = await readFile(new URL("korea39.png", import.meta.url));

createServer((req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'GET' && req.url.split('?')[0] === '/')
    return res.writeHead(200, {'Content-Type':'text/html; charset=utf-8'}).end(html);
  if (req.method === "GET" && req.url.split("?")[0] === "/korea39.png")
    return res.writeHead(200, {"Content-Type":"image/png"}).end(poster);
  if (req.method === 'GET' && req.url.split('?')[0] === '/students.png')
    return res.writeHead(200, {'Content-Type':'image/png'}).end(banner);
  res.writeHead(404).end();
}).listen(Number(process.env.PORT || 3000));
