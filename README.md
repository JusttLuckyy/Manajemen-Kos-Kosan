<div align="center">

<img src="app/assets/icon.png" width="110" alt="Ikon aplikasi Manajemen Kos">

# 🔑 Manajemen Kos-kosan

**Catat kamar, penghuni, listrik, dan tagihan kos langsung dari HP. Tanpa internet! 📴**

![Flutter](https://img.shields.io/badge/Flutter-3.50-008DFF?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0A2A52?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-008DFF)
![SQLite](https://img.shields.io/badge/Database-SQLite-0A2A52?logo=sqlite&logoColor=white)
![Android](https://img.shields.io/badge/Android-7.0+-FFC42E?logo=android&logoColor=black)
![Unit test](https://img.shields.io/badge/unit_test-45_lolos-2E9E5B)

[📸 Screenshot](#-screenshot) • [✨ Fitur](#-fitur) • [📏 Aturan](#-aturan-kos) • [🚀 Jalankan](#-cara-menjalankan) • [🧪 Tes](#-tes) • [📂 Struktur](#-struktur-kode)

</div>

---

## 🎓 Identitas

| | |
|---|---|
| 👤 **Nama** | Gde Aryaputra Udayana |
| 🆔 **NIM** | 2401010052 |
| 🏫 **Kelas** | Sistem Informasi PAGI 2 |
| 📚 **Mata kuliah** | Pemrograman Mobile (UAS) |
| 📱 **Judul aplikasi** | Manajemen Kos-kosan |

## 📸 Screenshot

| 🏠 Beranda | 🚪 Kamar | 🧾 Tagihan | 💰 Detail tagihan |
|:---:|:---:|:---:|:---:|
| ![Beranda](docs/screenshots/beranda.png) | ![Kamar](docs/screenshots/kamar.png) | ![Tagihan](docs/screenshots/tagihan.png) | ![Detail tagihan](docs/screenshots/tagihan-detail.png) |

<details>
<summary>👀 <b>Klik untuk melihat 4 layar lainnya</b></summary>
<br>

| 🔎 Detail kamar | ⚡ Catat meteran | 👥 Penghuni | 🚫 Kamar terisi ditolak |
|:---:|:---:|:---:|:---:|
| ![Detail kamar](docs/screenshots/kamar-detail.png) | ![Catat meteran](docs/screenshots/meteran-form.png) | ![Penghuni](docs/screenshots/penghuni.png) | ![Tambah penghuni](docs/screenshots/penghuni-form.png) |

</details>

## ✨ Fitur

- 🚪 **Kamar**: nomor, harga sewa per bulan, status terisi atau kosong
- 👥 **Penghuni**: data penghuni dan kamar yang ditempati
- ⚡ **Meteran listrik**: dicatat tiap bulan untuk setiap kamar
- 🧾 **Tagihan otomatis**: sewa + listrik, dibuat saat meteran disimpan
- 💰 **Pembayaran**: denda dihitung dari tanggal bayar
- 🔔 **Beranda**: penghuni yang belum bayar, kamar kosong, dan bar uang yang sudah masuk bulan ini
- 💬 **Bonus**: kirim tagihan ke WhatsApp
- 🌙 **Mode gelap**: mengikuti pengaturan HP
- 🗂 **Dua tampilan kamar**: papan dua kolom atau daftar satu kolom
- 🎬 **Animasi**: splash menyusut menjadi Beranda, tab bergeser, kartu membesar jadi detail, digit meteran berputar

### 🔄 Alur pemakaian

```mermaid
flowchart TD
    A["🚪 Tambah kamar"] --> B["👤 Masukkan penghuni"]
    B --> C["⚡ Catat meteran"]
    C --> D["🧾 Tagihan dibuat"]
    D --> F["💰 Catat pembayaran"]
    D --> E["💬 Kirim ke WhatsApp"]
    F --> G["✅ Lunas"]
```

## 📏 Aturan kos

| Aturan | Nilai |
|---|---|
| ⚡ Biaya listrik | (meteran akhir - meteran awal) x **Rp1.500** |
| 🔢 Meteran akhir | tidak boleh lebih kecil dari meteran awal |
| 📅 Jatuh tempo | setiap tanggal **10** |
| ⏰ Denda | **Rp10.000** per hari terlambat, paling banyak **Rp100.000** |
| 🔒 Kamar terisi | tidak bisa diberikan ke penghuni lain |

<details>
<summary>🧮 <b>Klik untuk melihat contoh hitungan</b></summary>
<br>

Sewa Rp1.000.000, meteran 1.200 ke 1.320:

| Kejadian | Hasil |
|---|---|
| ⚡ Listrik | 120 kWh x Rp1.500 = **Rp180.000** |
| 🧾 Tagihan | Rp1.000.000 + Rp180.000 = **Rp1.180.000** |
| 📅 Dibayar tanggal 13 | terlambat 3 hari, denda **Rp30.000** |
| 📅 Dibayar tanggal 25 | terlambat 15 hari, denda **Rp100.000** (batas maksimal) |
| ❌ Meteran 1.200 ke 1.150 | **ditolak** |

</details>

> [!NOTE]
> Penghuni yang baru masuk setelah tanggal 10 mendapat jatuh tempo tanggal 10 bulan berikutnya, supaya tidak langsung kena denda.

> [!TIP]
> Semua angka aturan ada di satu tempat: [`aturan_kos.dart`](app/lib/services/aturan_kos.dart). Mau ganti tarif? Cukup ubah di sana. 😉

## 🚀 Cara menjalankan

**Yang dibutuhkan:** Flutter stable dengan Dart 3.14.3 atau lebih baru, dan HP atau emulator Android 7.0 ke atas.

```bash
git clone https://github.com/JusttLuckyy/Manajemen-Kos-Kosan.git
cd Manajemen-Kos-Kosan/app
flutter pub get
flutter run
```

> [!TIP]
> Aplikasi masih kosong? Tekan **Isi dengan data contoh** di Beranda untuk langsung mencoba semua fitur. 🎉

<details>
<summary>📦 <b>Membuat APK release</b></summary>
<br>

```bash
cd app
flutter build apk --release
```

Hasilnya ada di `app/build/app/outputs/flutter-apk/app-release.apk`.

</details>

## 🧪 Tes

```bash
cd app
flutter analyze
flutter test
```

| Yang dites | Berkas |
|---|---|
| 📏 Aturan kos, termasuk contoh dari soal | [`aturan_kos_test.dart`](app/test/aturan_kos_test.dart) |
| ✍ Validasi form | [`validasi_test.dart`](app/test/validasi_test.dart) |
| 💾 Penyimpanan ke SQLite | [`kos_repository_test.dart`](app/test/kos_repository_test.dart) |
| 📱 Tampilan kosong, memuat, dan error | [`tampilan_test.dart`](app/test/tampilan_test.dart) |
| 🎬 Animasi berhenti di nilai yang benar | [`gerak_test.dart`](app/test/gerak_test.dart) |
| 🧭 Perpindahan antarlayar | [`perpindahan_test.dart`](app/test/perpindahan_test.dart) |
| 🤖 Alur lengkap di emulator (Maestro) | [`.maestro/flows`](.maestro/flows) |

## 📂 Struktur kode

```text
app/lib/
├── 📦 models/      Kamar, Penghuni, Meteran, Tagihan (fromMap dan toMap)
├── 🧠 services/    Aturan kos, validasi form, database SQLite
├── 🔄 providers/   State aplikasi dengan Riverpod
├── 📱 screens/     Layar aplikasi
├── 🧩 widgets/     Komponen yang dipakai bersama
└── 🎨 utils/       Tema, format rupiah dan tanggal
```

<details>
<summary>🧰 <b>Paket yang dipakai</b></summary>
<br>

| Paket | Kegunaan |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Navigasi antar layar |
| `sqflite` | Database lokal |
| `intl` | Format rupiah dan tanggal |
| `url_launcher` | Membuka WhatsApp |

</details>

---

<div align="center">

Dibuat dengan 💙 dan Flutter untuk UAS Pemrograman Mobile

[⬆ Kembali ke atas](#-manajemen-kos-kosan)

</div>
