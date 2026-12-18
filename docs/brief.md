# Brief: Manajemen Kos-kosan

- **Pembuat:** Gde Aryaputra Udayana, 2401010052, Sistem Informasi PAGI 2
- **Pengguna:** pemilik kos yang mengurus sendiri kamar dan tagihannya.
- **Masalah:** catatan kamar, meteran, dan pembayaran tercecer, sehingga denda dan tunggakan mudah salah hitung.
- **Platform:** Android. **Login:** tidak ada. **Data:** lokal di perangkat.

## Fitur inti
1. Data kamar (nomor, harga sewa, status terisi atau kosong).
2. Data penghuni dan kamar yang ditempati.
3. Pencatatan meteran listrik per kamar setiap bulan.
4. Tagihan bulanan (sewa + listrik) dan pembayarannya.
5. Daftar penghuni yang belum bayar dan daftar kamar kosong.
6. Bonus: kirim tagihan ke WhatsApp.

## Gaya visual
Nomor kamar tampil sebagai gantungan kunci, angka meteran tampil seperti meteran listrik. Gaya "Papan Kunci": biru #008DFF dipadukan biru tua, kamar kosong kuning, daftar kamar berupa papan kunci.

## Penyesuaian dari template builder
- Supabase diganti `sqflite`, karena UAS mewajibkan data tersimpan di perangkat.
- Tahap promosi dilewati, karena tidak diminta UAS.
