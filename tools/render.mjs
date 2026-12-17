// Mengubah HTML menjadi PNG lewat Chrome headless (versi Windows dari render.sh).
// Pakai: node tools/render.mjs <sumber.html> <hasil.png> [lebar] [tinggi]
import { execFileSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';
import fs from 'node:fs';
import path from 'node:path';

const chrome = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const [src, out, w = '390', h = '844'] = process.argv.slice(2);
fs.mkdirSync(path.dirname(out), { recursive: true });
execFileSync(chrome, ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=2',
  `--window-size=${w},${h}`, `--screenshot=${path.resolve(out)}`, pathToFileURL(path.resolve(src)).href], { stdio: 'ignore' });
if (!fs.existsSync(out)) throw new Error('render gagal: ' + src);
