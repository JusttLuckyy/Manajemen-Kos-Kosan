import '../models/kamar.dart';
import '../models/meteran.dart';
import '../models/penghuni.dart';
import '../models/periode.dart';
import 'kos_repository.dart';

/// Mengisi aplikasi yang masih kosong dengan data contoh untuk demo.
/// Semua data dibuat lewat [KosRepository], jadi ikut aturan yang sama.
Future<void> isiDataContoh(KosRepository repo, DateTime hariIni) async {
  final bulanIni = Periode.dari(hariIni);
  final bulanMasuk = bulanIni.geser(-4);

  Future<int> kamar(String nomor, int harga) =>
      repo.simpanKamar(Kamar(nomor: nomor, hargaSewa: harga));
  Future<int> penghuni(String nama, String noHp, int? kamarId) =>
      repo.simpanPenghuni(
        Penghuni(
          nama: nama,
          noHp: noHp,
          kamarId: kamarId,
          tanggalMasuk: DateTime(bulanMasuk.tahun, bulanMasuk.bulan, 3),
        ),
      );

  final a1 = await kamar('A1', 1000000);
  final a2 = await kamar('A2', 1000000);
  await kamar('A3', 1000000);
  final b1 = await kamar('B1', 1250000);
  await kamar('B2', 1250000);
  final b3 = await kamar('B3', 1250000);

  await penghuni('Made Wirawan', '081234567001', a1);
  await penghuni('Luh Ayu Pratiwi', '081234567002', a2);
  await penghuni('Kadek Surya', '081234567003', b1);
  await penghuni('Dimas Prakoso', '081234567004', b3);
  await penghuni('Putu Ari Saputra', '081234567005', null);

  // Angka meteran dari dua bulan lalu sampai bulan ini.
  // B3 sengaja belum dicatat bulan ini.
  final angkaMeteran = {
    a1: [980, 1095, 1200, 1320],
    a2: [680, 770, 860, 955],
    b1: [1720, 1880, 2040, 2205],
    b3: [410, 505, 610],
  };
  for (final MapEntry(key: kamarId, value: angka) in angkaMeteran.entries) {
    for (var i = 1; i < angka.length; i++) {
      await repo.catatMeteran(
        Meteran(
          kamarId: kamarId,
          periode: bulanIni.geser(i - 3),
          awal: angka[i - 1],
          akhir: angka[i],
        ),
      );
    }
  }

  // Bulan-bulan lalu lunas. Bulan ini hanya A2 yang sudah bayar.
  for (final tagihan in (await repo.muatSemua()).tagihan) {
    final bulan = tagihan.periode;
    if (bulan == bulanIni && tagihan.nomorKamar != 'A2') continue;
    final terlambat = bulan == bulanIni.geser(-2) && tagihan.nomorKamar == 'A1';
    final bayar = DateTime(bulan.tahun, bulan.bulan, terlambat ? 13 : 8);
    await repo.bayarTagihan(
      tagihan.id!,
      bayar.isAfter(hariIni) ? hariIni : bayar,
    );
  }
}
