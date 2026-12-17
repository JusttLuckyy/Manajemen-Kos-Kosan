import 'dart:math';

import '../models/periode.dart';

/// Dilempar saat sebuah aksi melanggar aturan kos.
/// [pesan] ditulis untuk pengguna, jadi bisa langsung ditampilkan.
class PelanggaranAturan implements Exception {
  const PelanggaranAturan(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}

/// Semua aturan bisnis kos. Kelas Dart biasa tanpa widget dan tanpa database,
/// jadi mudah diuji. Untuk mengganti tarif atau batas waktu, cukup ubah
/// konstanta di bawah ini.
abstract final class AturanKos {
  static const int tarifListrikPerKwh = 1500;
  static const int tanggalJatuhTempo = 10;
  static const int dendaPerHari = 10000;
  static const int dendaMaksimal = 100000;

  /// Biaya listrik = (meteran akhir - meteran awal) x tarif per kWh.
  static int biayaListrik({required int awal, required int akhir}) {
    if (awal < 0) {
      throw const PelanggaranAturan('Meteran awal tidak boleh negatif.');
    }
    if (akhir < awal) {
      throw const PelanggaranAturan(
        'Meteran akhir tidak boleh lebih kecil dari meteran awal.',
      );
    }
    return (akhir - awal) * tarifListrikPerKwh;
  }

  /// Total tagihan = sewa + listrik + denda.
  static int totalTagihan({
    required int sewa,
    required int biayaListrik,
    int denda = 0,
  }) => sewa + biayaListrik + denda;

  /// Jatuh tempo adalah tanggal 10 pada bulan tagihan. Penghuni yang baru masuk
  /// setelah tanggal 10 di bulan itu mendapat jatuh tempo tanggal 10 berikutnya,
  /// supaya tidak langsung kena denda.
  static DateTime jatuhTempo(Periode periode, {DateTime? tanggalMasuk}) {
    final tempo = DateTime(periode.tahun, periode.bulan, tanggalJatuhTempo);
    final baruMasuk = tanggalMasuk != null && tanggalMasuk.isAfter(tempo);
    return baruMasuk
        ? DateTime(periode.tahun, periode.bulan + 1, tanggalJatuhTempo)
        : tempo;
  }

  /// Penghuni ditagih untuk bulan tempat ia sudah masuk kos.
  static bool ditagih({
    required DateTime tanggalMasuk,
    required Periode periode,
  }) => !tanggalMasuk.isAfter(periode.hariTerakhir);

  /// Jumlah hari lewat jatuh tempo. Hasilnya 0 jika belum terlambat.
  static int hariTerlambat({
    required DateTime jatuhTempo,
    required DateTime tanggal,
  }) {
    // Memakai UTC supaya jam dan pergantian zona waktu tidak memengaruhi hari.
    final tempo = DateTime.utc(
      jatuhTempo.year,
      jatuhTempo.month,
      jatuhTempo.day,
    );
    final hari = DateTime.utc(tanggal.year, tanggal.month, tanggal.day);
    return max(0, hari.difference(tempo).inDays);
  }

  /// Denda = hari terlambat x denda per hari, dibatasi denda maksimal.
  static int hitungDenda({
    required DateTime jatuhTempo,
    required DateTime tanggalBayar,
  }) {
    final hari = hariTerlambat(jatuhTempo: jatuhTempo, tanggal: tanggalBayar);
    return min(hari * dendaPerHari, dendaMaksimal);
  }

  /// Kamar hanya boleh ditempati satu penghuni. [idPenghuniSaatIni] adalah
  /// penghuni yang sedang ada di kamar, null jika kosong. Penghuni boleh
  /// memilih kamarnya sendiri saat datanya diubah.
  static bool kamarBisaDitempati({
    required int? idPenghuniSaatIni,
    int? idCalonPenghuni,
  }) => idPenghuniSaatIni == null || idPenghuniSaatIni == idCalonPenghuni;
}
