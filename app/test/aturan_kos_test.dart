import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_kos/models/periode.dart';
import 'package:manajemen_kos/services/aturan_kos.dart';

void main() {
  const desember = Periode(2026, 12);
  final jatuhTempo = AturanKos.jatuhTempo(desember);

  int dendaJikaBayar(DateTime tanggal) =>
      AturanKos.hitungDenda(jatuhTempo: jatuhTempo, tanggalBayar: tanggal);

  group('Contoh uji dari soal', () {
    test('meteran 1.200 ke 1.320: listrik Rp180.000, tagihan Rp1.180.000', () {
      final listrik = AturanKos.biayaListrik(awal: 1200, akhir: 1320);

      expect(listrik, 180000);
      expect(
        AturanKos.totalTagihan(sewa: 1000000, biayaListrik: listrik),
        1180000,
      );
    });

    test('bayar tanggal 13: denda Rp30.000', () {
      expect(dendaJikaBayar(DateTime(2026, 12, 13)), 30000);
    });

    test('bayar tanggal 25: denda Rp100.000', () {
      expect(dendaJikaBayar(DateTime(2026, 12, 25)), 100000);
    });

    test('meteran 1.200 ke 1.150: ditolak', () {
      expect(
        () => AturanKos.biayaListrik(awal: 1200, akhir: 1150),
        throwsA(isA<PelanggaranAturan>()),
      );
    });
  });

  group('Biaya listrik', () {
    test('meteran tidak berubah: Rp0', () {
      expect(AturanKos.biayaListrik(awal: 1200, akhir: 1200), 0);
    });

    test('meteran awal negatif ditolak', () {
      expect(
        () => AturanKos.biayaListrik(awal: -1, akhir: 10),
        throwsA(isA<PelanggaranAturan>()),
      );
    });
  });

  group('Denda', () {
    test('bayar sebelum dan tepat tanggal 10: tanpa denda', () {
      expect(dendaJikaBayar(DateTime(2026, 12, 1)), 0);
      expect(dendaJikaBayar(DateTime(2026, 12, 10, 23, 59)), 0);
    });

    test('bayar tanggal 11: denda satu hari', () {
      expect(dendaJikaBayar(DateTime(2026, 12, 11)), 10000);
    });

    test('tepat 10 hari terlambat mencapai batas, setelahnya tidak naik', () {
      expect(dendaJikaBayar(DateTime(2026, 12, 20)), 100000);
      expect(dendaJikaBayar(DateTime(2026, 12, 21)), 100000);
    });

    test('terlambat sampai tahun berikutnya tetap terhitung', () {
      expect(
        AturanKos.hariTerlambat(
          jatuhTempo: jatuhTempo,
          tanggal: DateTime(2027, 1, 2),
        ),
        23,
      );
    });
  });

  group('Jatuh tempo', () {
    test('tanggal 10 di bulan tagihan', () {
      expect(jatuhTempo, DateTime(2026, 12, 10));
    });

    test(
      'penghuni yang masuk setelah tanggal 10 mendapat bulan berikutnya',
      () {
        expect(
          AturanKos.jatuhTempo(desember, tanggalMasuk: DateTime(2026, 12, 17)),
          DateTime(2027, 1, 10),
        );
        expect(
          AturanKos.jatuhTempo(desember, tanggalMasuk: DateTime(2026, 8, 17)),
          DateTime(2026, 12, 10),
        );
      },
    );
  });

  group('Kamar terisi', () {
    test('tidak bisa diberikan ke penghuni lain', () {
      expect(AturanKos.kamarBisaDitempati(idPenghuniSaatIni: 1), isFalse);
      expect(
        AturanKos.kamarBisaDitempati(idPenghuniSaatIni: 1, idCalonPenghuni: 2),
        isFalse,
      );
    });

    test('kamar kosong atau kamar sendiri boleh dipilih', () {
      expect(AturanKos.kamarBisaDitempati(idPenghuniSaatIni: null), isTrue);
      expect(
        AturanKos.kamarBisaDitempati(idPenghuniSaatIni: 1, idCalonPenghuni: 1),
        isTrue,
      );
    });
  });
}
