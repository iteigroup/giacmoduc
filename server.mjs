import { createServer } from 'node:http';
import { appendFile, readFile } from 'node:fs/promises';

const meet = new URL(process.env.MEET_URL || 'https://meet.google.com/dgo-khpv-yuj');
if (meet.origin !== 'https://meet.google.com' || meet.username || meet.password)
  throw new Error('MEET_URL không hợp lệ');

const html = await readFile(new URL('index.html', import.meta.url));
const banner = await readFile(new URL('students.png', import.meta.url));
const log = process.env.CLICK_LOG || new URL('meet-clicks.jsonl', import.meta.url);

createServer(async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'POST' && req.url === '/meet') {
    if (req.headers['sec-fetch-site'] === 'cross-site') return res.writeHead(403).end();
    const entry = JSON.stringify({event:'meet_redirect', time:new Date().toISOString()});
    console.log(entry);
    try {
      await appendFile(log, entry + '\n', {mode: 0o600});
    } catch (error) {
      console.error('Không ghi được nhật ký', error.code);
    }
    return res.writeHead(303, {Location: meet.href}).end();
  }
  if (req.method === 'GET' && req.url.split('?')[0] === '/')
    return res.writeHead(200, {'Content-Type':'text/html; charset=utf-8'}).end(html);
  if (req.method === 'GET' && req.url === '/students.png')
    return res.writeHead(200, {'Content-Type':'image/png'}).end(banner);
  res.writeHead(404).end();
}).listen(Number(process.env.PORT || 3000));
