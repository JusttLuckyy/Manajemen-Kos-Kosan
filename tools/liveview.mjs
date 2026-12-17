// Mengambil screenshot emulator tiap 3 detik untuk panel live view (versi Windows dari liveview.sh).
import { execFile } from 'node:child_process';
import fs from 'node:fs';

const adb = process.env.ADB || 'C:/Android/Sdk/platform-tools/adb.exe';
const out = '.builder/artifacts/live';
fs.mkdirSync(out, { recursive: true });
const tick = () => execFile(adb, ['-s', 'emulator-5554', 'exec-out', 'screencap', '-p'],
  { encoding: 'buffer', maxBuffer: 32 * 1024 * 1024, timeout: 10000, windowsHide: true }, (err, png) => {
    if (!err && png.length > 1000) {
      fs.writeFileSync(`${out}/android.tmp.png`, png);
      try { fs.renameSync(`${out}/android.tmp.png`, `${out}/android.png`); } catch { /* sedang dibaca dashboard */ }
    }
    setTimeout(tick, 3000);
  });
tick();
