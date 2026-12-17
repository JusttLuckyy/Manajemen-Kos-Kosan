// Menjalankan alur Maestro di .maestro/flows dan mencatat hasilnya ke dashboard.
// Pakai: node tools/tes-e2e.mjs [alur...]
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';

const node = (...a) => spawnSync('node', a, { encoding: 'utf8', env: { ...process.env, BARIS: '14' } });
const catat = (...a) => node('tools/builder-status.mjs', ...a);
const hasil = '.builder/artifacts/test/android';
const alur = process.argv.length > 2 ? process.argv.slice(2)
  : fs.readdirSync('.maestro/flows').map((f) => f.replace('.yaml', ''));
let gagal = 0;
for (const a of alur) {
  const log = `.builder/logs/test-android-${a}.log`;
  catat('test', a, 'android', 'running');
  catat('log', log);
  const r = node('tools/maestro.mjs', `.maestro/flows/${a}.yaml`, `${hasil}/${a}`, log);
  const lulus = r.status === 0;
  const folder = `${hasil}/${a}`;
  const gambar = fs.readdirSync(folder);
  const pilih = (!lulus && gambar.find((g) => g.startsWith('step-'))) || `${a}.png`;
  catat('test', a, 'android', lulus ? 'pass' : 'fail', gambar.includes(pilih) ? `${folder}/${pilih}` : '', log);
  console.log(`${lulus ? 'LULUS' : 'GAGAL'}  ${a}`);
  if (!lulus) { gagal++; console.log(r.stdout); }
}
process.exit(gagal ? 1 : 0);
