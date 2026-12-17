// Menjalankan satu flow Maestro lalu menyalin screenshot-nya.
// Pakai: node tools/maestro.mjs <flow.yaml> <folder-hasil> <file-log>
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const [flow, hasil, log] = process.argv.slice(2);
const sementara = fs.mkdtempSync(path.join(os.tmpdir(), 'maestro-'));
const bin = process.env.MAESTRO || 'C:\\src\\maestro\\bin\\maestro.bat';
const r = spawnSync(`"${bin}" --device emulator-5554 test --test-output-dir "${sementara}" "${path.resolve(flow)}"`,
  { shell: true, encoding: 'utf8', windowsHide: true });
const teks = (r.stdout + r.stderr).split(/\r?\n/).filter((l) => l.trim() && !/^[?│╭╰─┌└]/.test(l.trim())).join('\n');
fs.mkdirSync(path.dirname(log), { recursive: true });
fs.writeFileSync(log, teks);
fs.mkdirSync(hasil, { recursive: true });
for (const f of fs.readdirSync(sementara, { recursive: true }))
  if (/takeScreenshot.*\.png$|screenshots.*\.png$/.test(f)) fs.copyFileSync(path.join(sementara, f), path.join(hasil, path.basename(f)));
console.log(teks.split('\n').slice(-Number(process.env.BARIS || 12)).join('\n'));
process.exit(r.status ?? 1);
