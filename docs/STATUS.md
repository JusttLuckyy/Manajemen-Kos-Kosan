# Status

| Tahap | Status |
|---|---|
| Brief | Selesai |
| PRD dan desain | Selesai (gaya Papan Kunci, warna #008DFF) |
| Bangun aplikasi | Selesai, tampilan disetujui |
| Promosi | Dilewati (tidak diminta UAS) |
| E2E test | Selesai, 4 alur lulus di APK debug dan release |
| Perbaikan | Selesai, 1 bug (ISS-1) diperbaiki |
| README, screenshot, APK release | Selesai, APK di `rilis/` (tidak masuk Git) |
| GitHub | https://github.com/JusttLuckyy/Manajemen-Kos-Kosan |
| Video demo | Belum |

`flutter analyze` bersih dan 45 unit test lolos.

## Tes di emulator (Android 16)
| Alur | Hasil |
|---|---|
| kelola-kamar | Lulus |
| penghuni-masuk | Lulus |
| catat-meteran | Lulus |
| bayar-tagihan | Lulus |

Jalankan ulang dengan `node tools/tes-e2e.mjs`. Alur bayar-tagihan butuh tanggal perangkat 13 atau lebih.

Belum dites: HP asli, dan pengiriman ke aplikasi WhatsApp sungguhan (di emulator tautan wa.me terbuka lewat Chrome).

## Lingkungan (Windows)
- Flutter 3.50.3: `C:\src\flutter`
- JDK 17: `C:\src\jdk-17` (JAVA_HOME lama tidak diubah)
- Android SDK: `C:\Android\Sdk`, emulator `uas_kos`
- Maestro 2.14.0: `C:\src\maestro`, dijalankan lewat `tools/maestro.mjs`
- Dashboard: `pm2 start dashboard/server.mjs --name builder-manajemen-kos -- --project .`
- Emulator baru: matikan tutorial stylus dengan `adb shell settings put secure stylus_handwriting_enabled 0`, karena menelan ketikan saat tes.

## Keputusan
- Riverpod, go_router, dan sqflite (bukan Supabase).
- Kode Flutter ada di folder `app/`, memakai paket `material_ui` sesuai Flutter 3.50.
- Penghuni yang masuk setelah tanggal 10 mendapat jatuh tempo tanggal 10 bulan berikutnya.
