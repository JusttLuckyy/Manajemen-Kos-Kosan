import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const i = process.argv.indexOf('--project');
const root = path.resolve(i > 0 ? process.argv[i + 1] : '.');
const port = Number(process.env.PORT || 4000);
const here = path.dirname(fileURLToPath(import.meta.url));
const TYPES = { '.html': 'text/html', '.css': 'text/css', '.png': 'image/png', '.pdf': 'application/pdf',
  '.md': 'text/plain', '.log': 'text/plain', '.json': 'application/json' };
const ALLOWED = ['.builder/artifacts', '.builder/logs', 'design', 'promo', 'docs'].map((p) => path.join(root, p));

const inside = (base, target) => target === base || target.startsWith(base + path.sep);
const json = (res, data) => {
  res.writeHead(200, { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store' });
  res.end(JSON.stringify(data));
};
const fail = (res, code) => { res.writeHead(code); res.end(String(code)); };
const read = (p) => { try { return fs.readFileSync(p, 'utf8'); } catch { return ''; } };

const clients = new Set();
let areas = new Set(), timer;
const touch = (area) => {
  areas.add(area);
  clearTimeout(timer);
  timer = setTimeout(() => {
    for (const c of clients) c.write(`event: update\ndata: ${JSON.stringify([...areas])}\n\n`);
    areas = new Set();
  }, 300);
};
for (const dir of ['.builder', 'design', 'promo', 'docs']) {
  const full = path.join(root, dir);
  if (!fs.existsSync(full)) continue;
  fs.watch(full, { recursive: true }, (_, f) => {
    const name = String(f || '').replaceAll('\\', '/');
    if (dir !== '.builder') return touch(dir);
    if (name.startsWith('artifacts/live')) return;
    touch(name.startsWith('logs') ? 'log' : 'status');
  });
}
setInterval(() => { for (const c of clients) c.write(': ping\n\n'); }, 15000);

http.createServer((req, res) => {
  const url = new URL(req.url, 'http://localhost');
  if (url.pathname === '/') {
    res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
    return res.end(read(path.join(here, 'index.html')));
  }
  if (url.pathname === '/api/status') {
    const events = read(path.join(root, '.builder/events.jsonl')).trim().split('\n').slice(-300)
      .flatMap((l) => { try { return [JSON.parse(l)]; } catch { return []; } });
    let status = null;
    try { status = JSON.parse(read(path.join(root, '.builder/status.json'))); } catch { /* belum ada */ }
    return json(res, { status, events });
  }
  if (url.pathname === '/api/log') {
    const base = path.join(root, '.builder/logs');
    const wanted = url.searchParams.get('path');
    if (!wanted) return json(res, fs.existsSync(base) ? fs.readdirSync(base).map((f) => `.builder/logs/${f}`) : []);
    const p = path.resolve(root, wanted);
    if (!inside(base, p)) return fail(res, 403);
    res.writeHead(200, { 'content-type': 'text/plain; charset=utf-8', 'cache-control': 'no-store' });
    return res.end(read(p).split('\n').slice(-Number(url.searchParams.get('lines') || 300)).join('\n'));
  }
  if (url.pathname === '/api/git') {
    return execFile('git', ['log', '-n', '30', '--date=iso', '--pretty=format:%h|%ad|%s', '--name-status'],
      { cwd: root, windowsHide: true }, (err, out) => json(res, err ? [] : out.split('\n').reduce((list, line) => {
        const m = line.match(/^([0-9a-f]{7,})\|([^|]*)\|(.*)$/);
        if (m) list.push({ hash: m[1], date: m[2], subject: m[3], files: 0 });
        else if (line.trim() && list.length) list.at(-1).files++;
        return list;
      }, [])));
  }
  if (url.pathname === '/events') {
    res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-cache', connection: 'keep-alive' });
    res.write(': ok\n\n');
    clients.add(res);
    return req.on('close', () => clients.delete(res));
  }
  if (url.pathname.startsWith('/files/')) {
    let p;
    try { p = path.resolve(root, decodeURIComponent(url.pathname.slice(7))); } catch { return fail(res, 400); }
    if (!ALLOWED.some((b) => inside(b, p))) return fail(res, 403);
    return fs.readFile(p, (err, data) => {
      if (err) return fail(res, 404);
      const type = TYPES[path.extname(p)] || 'application/octet-stream';
      res.writeHead(200, { 'content-type': type.startsWith('image') ? type : `${type}; charset=utf-8`, 'cache-control': 'no-store' });
      res.end(data);
    });
  }
  fail(res, 404);
}).listen(port, '127.0.0.1', () => console.log(`Dashboard http://localhost:${port}`));
