# Manajemen Kos-kosan

UAS Pemrograman Mobile, kelas SI PAGI2 (Kelas B)

| | |
|---|---|
| Nama | Gde Aryaputra Udayana |
| NIM | 2401010052 |
| Judul aplikasi | Manajemen Kos-kosan |

Aplikasi Android untuk pemilik kos: mencatat kamar, penghuni, meteran listrik, tagihan bulanan, dan pembayaran. Data disimpan di HP, jadi bisa dipakai tanpa internet.

## Screenshot

| Beranda | Kamar | Detail kamar | Catat meteran |
|---|---|---|---|
| ![Beranda](docs/screenshots/beranda.png) | ![Kamar](docs/screenshots/kamar.png) | ![Detail kamar](docs/screenshots/kamar-detail.png) | ![Catat meteran](docs/screenshots/meteran-form.png) |

| Penghuni | Tambah penghuni | Tagihan | Detail tagihan |
|---|---|---|---|
| ![Penghuni](docs/screenshots/penghuni.png) | ![Tambah penghuni](docs/screenshots/penghuni-form.png) | ![Tagihan](docs/screenshots/tagihan.png) | ![Detail tagihan](docs/screenshots/tagihan-detail.png) |

## Fitur

- Data kamar: nomor, harga sewa per bulan, status terisi atau kosong
- Data penghuni dan kamar yang ditempati
- Catat meteran listrik bulanan tiap kamar
- Tagihan bulanan (sewa + listrik) dan pencatatan pembayaran
- Daftar penghuni yang belum bayar dan daftar kamar kosong
- Bonus: kirim tagihan ke WhatsApp

## Aturan

| Aturan | Nilai |
|---|---|
| Biaya listrik | (meteran akhir - meteran awal) x Rp1.500 |
| Meteran akhir | tidak boleh lebih kecil dari meteran awal |
| Jatuh tempo | tanggal 10 |
| Denda | Rp10.000 per hari terlambat, paling banyak Rp100.000 |
| Kamar terisi | tidak bisa diberikan ke penghuni lain |

Penghuni yang baru masuk setelah tanggal 10 mendapat jatuh tempo tanggal 10 bulan berikutnya.

Semua angka di atas ada di [`aturan_kos.dart`](app/lib/services/aturan_kos.dart).

## Cara menjalankan

Butuh Flutter stable dengan Dart 3.14.3 atau lebih baru (dibuat dengan Flutter 3.50.3), dan HP atau emulator Android 7.0 ke atas.

```bash
cd app
flutter pub get
flutter run
```

Saat aplikasi masih kosong, tekan **Isi dengan data contoh** di Beranda untuk mencoba semua fitur.

## Tes

```bash
cd app
flutter analyze
flutter test
```

Khusus aturan kos: `flutter test test/aturan_kos_test.dart`. Alur lengkap di emulator dites dengan Maestro, berkasnya ada di `.maestro/flows/`.

## APK release

```bash
cd app
flutter build apk --release
```

Hasilnya di `app/build/app/outputs/flutter-apk/app-release.apk`.

## Struktur kode

| Folder di `app/lib/` | Isi |
|---|---|
| `models/` | Kamar, Penghuni, Meteran, Tagihan (dengan `fromMap` dan `toMap`) |
| `services/` | Aturan kos, validasi form, database SQLite |
| `providers/` | State aplikasi dengan Riverpod |
| `screens/` | Layar aplikasi |
| `widgets/` | Komponen yang dipakai bersama |
| `utils/` | Tema, format rupiah dan tanggal |

Paket utama: `flutter_riverpod`, `go_router`, `sqflite`, `intl`, `url_launcher`.
