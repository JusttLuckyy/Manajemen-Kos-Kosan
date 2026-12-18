import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:manajemen_kos/models/data_kos.dart';
import 'package:manajemen_kos/models/kamar.dart';
import 'package:manajemen_kos/models/meteran.dart';
import 'package:manajemen_kos/models/penghuni.dart';
import 'package:manajemen_kos/models/periode.dart';
import 'package:manajemen_kos/services/aturan_kos.dart';
import 'package:manajemen_kos/services/data_contoh.dart';
import 'package:manajemen_kos/services/kos_database.dart';
import 'package:manajemen_kos/services/kos_repository.dart';
import 'package:manajemen_kos/services/pesan_tagihan.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Test dengan database SQLite sungguhan di memori, bukan tiruan.
void main() {
  late Database db;
  late KosRepository repo;
  const desember = Periode(2026, 12);

  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('id');
  });
  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: KosDatabase.pengaturan,
    );
    repo = KosRepository(db);
  });
  tearDown(() => db.close());

  Future<int> kamar([String nomor = 'A1']) =>
      repo.simpanKamar(Kamar(nomor: nomor, hargaSewa: 1000000));
  Future<int> penghuni(int? kamarId, {DateTime? masuk}) => repo.simpanPenghuni(
    Penghuni(
      nama: 'Made Wirawan',
      noHp: '081234567001',
      kamarId: kamarId,
      tanggalMasuk: masuk ?? DateTime(2026, 8, 3),
    ),
  );
  Meteran meteran(
    int kamarId, {
    int? id,
    Periode periode = desember,
    int awal = 1200,
    int akhir = 1320,
  }) => Meteran(
    id: id,
    kamarId: kamarId,
    periode: periode,
    awal: awal,
    akhir: akhir,
  );
  final ditolak = throwsA(isA<PelanggaranAturan>());

  test('kamar bisa ditambah, diubah, dan dihapus', () async {
    final id = await kamar();
    await repo.simpanKamar(Kamar(id: id, nomor: 'A1', hargaSewa: 1200000));
    expect((await repo.muatSemua()).kamar.single.hargaSewa, 1200000);

    await repo.hapusKamar(id);
    expect((await repo.muatSemua()).kamar, isEmpty);
  });

  test('nomor kamar kembar ditolak walau beda huruf besar', () async {
    await kamar();
    await expectLater(kamar('a1'), ditolak);
  });

  test('kamar terisi tidak bisa diberikan atau dihapus', () async {
    final a1 = await kamar();
    final id = await penghuni(a1);
    await expectLater(penghuni(a1), ditolak);
    await expectLater(repo.hapusKamar(a1), ditolak);

    await repo.keluarkanPenghuni(id);
    await penghuni(a1);
    expect((await repo.muatSemua()).penghuniAktif, hasLength(1));
  });

  test('mencatat meteran kamar terisi membuat tagihan', () async {
    final a1 = await kamar();
    await penghuni(a1);
    await repo.catatMeteran(meteran(a1));

    final tagihan = (await repo.muatSemua()).tagihan.single;
    expect(tagihan.biayaListrik, 180000);
    expect(tagihan.totalPada(DateTime(2026, 12, 10)), 1180000);
    expect(tagihan.totalPada(DateTime(2026, 12, 13)), 1210000);
  });

  test('kamar kosong dan penghuni yang belum masuk tidak ditagih', () async {
    await repo.catatMeteran(meteran(await kamar()));
    final a2 = await kamar('A2');
    await penghuni(a2, masuk: DateTime(2027, 1, 2));
    await repo.catatMeteran(meteran(a2));
    expect((await repo.muatSemua()).tagihan, isEmpty);
  });

  test('meteran mundur ditolak dan tidak tersimpan', () async {
    final a1 = await kamar();
    await expectLater(repo.catatMeteran(meteran(a1, akhir: 1150)), ditolak);
    expect((await repo.muatSemua()).meteran, isEmpty);
  });

  test('bulan yang sama atau meteran awal tidak nyambung ditolak', () async {
    final a1 = await kamar();
    final januari = desember.geser(1);
    await repo.catatMeteran(meteran(a1));
    await expectLater(
      repo.catatMeteran(meteran(a1, awal: 1320, akhir: 1400)),
      ditolak,
    );
    await expectLater(
      repo.catatMeteran(meteran(a1, periode: januari, awal: 1300)),
      ditolak,
    );
    await repo.catatMeteran(
      meteran(a1, periode: januari, awal: 1320, akhir: 1400),
    );
    expect((await repo.muatSemua()).meteran, hasLength(2));
  });

  test('pembayaran mengunci denda dan meteran', () async {
    final a1 = await kamar();
    final orang = await penghuni(a1);
    await repo.catatMeteran(meteran(a1));
    final data = await repo.muatSemua();
    final idMeteran = data.meteran.single.id;
    final idTagihan = data.tagihan.single.id!;

    await repo.ubahMeteran(meteran(a1, id: idMeteran, akhir: 1300));
    expect((await repo.muatSemua()).tagihan.single.biayaListrik, 150000);
    await expectLater(repo.hapusPenghuni(orang), ditolak);

    await repo.bayarTagihan(idTagihan, DateTime(2026, 12, 25));
    final lunas = (await repo.muatSemua()).tagihan.single;
    expect(lunas.denda, 100000);
    expect(lunas.totalPada(DateTime(2030)), 1250000);
    await expectLater(
      repo.bayarTagihan(idTagihan, DateTime(2026, 12, 26)),
      ditolak,
    );
    await expectLater(
      repo.ubahMeteran(meteran(a1, id: idMeteran, akhir: 1310)),
      ditolak,
    );

    // Riwayat tagihan tetap ada walau penghuninya dihapus.
    await repo.hapusPenghuni(orang);
    expect(
      (await repo.muatSemua()).tagihan.single.namaPenghuni,
      'Made Wirawan',
    );
  });

  test('pembayaran bisa dibatalkan, lalu meteran dihapus', () async {
    final a1 = await kamar();
    await penghuni(a1);
    await repo.catatMeteran(meteran(a1));
    final id = (await repo.muatSemua()).tagihan.single.id!;
    await repo.bayarTagihan(id, DateTime(2026, 12, 13));
    await repo.batalkanPembayaran(id);

    var data = await repo.muatSemua();
    expect(data.belumBayar, hasLength(1));
    await repo.hapusMeteran(data.meteran.single);
    data = await repo.muatSemua();
    expect(data.tagihan, isEmpty);
    expect(data.meteran, isEmpty);
  });

  test('data contoh: belum bayar, kamar kosong, dan uang masuk', () async {
    final hariIni = DateTime(2026, 12, 17);
    await isiDataContoh(repo, hariIni);
    final data = await repo.muatSemua();

    expect(data.kamarKosong.map((k) => k.nomor), ['A3', 'B2']);
    expect(data.belumBayar.map((t) => t.nomorKamar), ['A1', 'B1']);
    expect(data.totalBelumBayar(hariIni), 2817500);
    expect(data.uangMasuk(desember), 1142500);
    // 1.142.500 dari 3.960.000 yang harus masuk.
    expect(data.bagianMasuk(hariIni), closeTo(0.2885, 0.0001));
    expect(const DataKos().bagianMasuk(hariIni), 0);
    expect(data.belumDicatat(desember).single.nomor, 'B3');
  });

  test('data contoh di awal bulan tidak membuat pembayaran besok', () async {
    final hariIni = DateTime(2027, 1, 1);
    await isiDataContoh(repo, hariIni);
    final data = await repo.muatSemua();
    expect(
      data.tagihan.where((t) => t.tanggalBayar?.isAfter(hariIni) ?? false),
      isEmpty,
    );
  });

  test('pesan WhatsApp berisi rincian dan total', () async {
    final a1 = await kamar();
    await penghuni(a1);
    await repo.catatMeteran(meteran(a1));
    final tagihan = (await repo.muatSemua()).tagihan.single;
    final hariIni = DateTime(2026, 12, 13);

    final uri = tautanWhatsApp(tagihan, '0812 3456 7001', hariIni)!;
    expect(uri.path, '/6281234567001');
    expect(uri.queryParameters['text'], contains('Denda 3 hari: Rp30.000'));
    expect(uri.queryParameters['text'], contains('Total: Rp1.210.000'));
    expect(tautanWhatsApp(tagihan, '123', hariIni), isNull);
  });
}
