# PRD: Manajemen Kos-kosan

## Ringkasan
Aplikasi Android untuk pemilik kos. Pemilik mencatat meteran sekali sebulan, lalu aplikasi membuat tagihan, menghitung denda, dan menunjukkan siapa yang belum bayar.

## Target pengguna
Pemilik atau penjaga kos yang mengelola kamar sendiri dari HP, tanpa perlu internet.

## User stories
1. Saya ingin melihat siapa yang belum bayar begitu aplikasi dibuka.
2. Saya ingin tahu kamar mana yang kosong dan berapa sewanya.
3. Saya ingin mencatat meteran dan langsung mendapat tagihannya.
4. Saya ingin denda terhitung otomatis saat mencatat pembayaran.
5. Saya ingin mengirim rincian tagihan ke WhatsApp penghuni.

## Aturan bisnis
| Aturan | Nilai |
|---|---|
| Biaya listrik | (meteran akhir - meteran awal) x Rp1.500 |
| Meteran akhir | tidak boleh lebih kecil dari meteran awal |
| Jatuh tempo | tanggal 10 |
| Denda | Rp10.000 per hari terlambat, paling banyak Rp100.000 |
| Kamar terisi | tidak bisa diberikan ke penghuni lain |

## Daftar layar
| Id | Nama | Tujuan |
|---|---|---|
| splash | Splash screen | Logo saat aplikasi dibuka dan database disiapkan, lalu otomatis ke Beranda |
| beranda | Beranda | Ringkasan, penghuni belum bayar, kamar kosong |
| kamar | Daftar kamar | Semua kamar, filter terisi atau kosong |
| kamar-detail | Detail kamar | Penghuni, riwayat meteran, catat meteran, ubah, hapus |
| kamar-form | Form kamar | Tambah dan ubah kamar |
| meteran-form | Catat meteran | Meteran akhir, biaya listrik dihitung langsung |
| penghuni | Daftar penghuni | Semua penghuni dan kamarnya |
| penghuni-detail | Detail penghuni | Kontak, riwayat tagihan, ubah, keluar kos, hapus |
| penghuni-form | Form penghuni | Tambah dan ubah penghuni |
| tagihan | Daftar tagihan | Tagihan per bulan, filter belum bayar atau lunas |
| tagihan-detail | Detail tagihan | Rincian, denda, catat pembayaran, kirim WhatsApp |

Setiap daftar punya tampilan kosong, memuat, dan error.

Beranda yang masih kosong punya tombol "Isi dengan data contoh" untuk demo.

## Alur pengguna utama
1. **Kelola kamar:** tambah kamar, ubah harga, hapus kamar kosong.
2. **Penghuni masuk:** tambah penghuni ke kamar kosong. Memilih kamar terisi ditolak.
3. **Catat meteran:** isi meteran 1.150 dari awal 1.200 ditolak, isi 1.320 diterima, tagihan terbentuk.
4. **Bayar tagihan:** pilih tanggal bayar, denda terhitung, tagihan menjadi lunas.

## Model data (sqflite)
| Tabel | Kolom |
|---|---|
| kamar | id, nomor (unik), harga_sewa |
| penghuni | id, nama, no_hp, kamar_id (unik, boleh kosong), tanggal_masuk |
| meteran | id, kamar_id, periode, meteran_awal, meteran_akhir (unik per kamar dan periode) |
| tagihan | id, penghuni_id, meteran_id, nama_penghuni, nomor_kamar, periode, sewa, meteran_awal, meteran_akhir, biaya_listrik, tanggal_bayar, denda |

Status kamar dihitung dari ada atau tidaknya penghuni, jadi tidak bisa berbeda dengan data penghuni. Tagihan menyimpan salinan nama, kamar, dan harga, supaya tagihan lama tidak berubah saat harga sewa diganti.

## Non-goals
Login, sinkronisasi online, banyak pemilik, dan pembayaran lewat aplikasi.

## Asumsi
- Tagihan periode Desember jatuh tempo 10 Desember. Soal hanya menyebut "setiap tanggal 10".
- Penghuni yang baru masuk setelah tanggal 10 mendapat jatuh tempo tanggal 10 bulan berikutnya, supaya tidak langsung kena denda.
- Tagihan terbentuk saat meteran kamar yang terisi dicatat.
- Meteran awal diambil dari meteran akhir bulan sebelumnya. Pencatatan pertama diisi manual.
- Hanya catatan meteran terakhir yang bisa diubah atau dihapus, dan hanya jika tagihannya belum dibayar.
- Kamar terisi dan penghuni yang masih punya tunggakan tidak bisa dihapus.
