import 'package:sqflite/sqflite.dart';

import '../models/data_kos.dart';
import '../models/kamar.dart';
import '../models/meteran.dart';
import '../models/penghuni.dart';
import '../models/tagihan.dart';
import '../utils/format.dart';
import 'aturan_kos.dart';

/// Semua baca dan tulis ke database. Setiap perubahan diperiksa dengan
/// [AturanKos] dulu, lalu ditolak dengan [PelanggaranAturan] jika melanggar.
class KosRepository {
  const KosRepository(this._db);

  final Database _db;

  Future<DataKos> muatSemua() async {
    final kamar = await _db.query('kamar', orderBy: 'nomor');
    final penghuni = await _db.query(
      'penghuni',
      orderBy: 'nama COLLATE NOCASE',
    );
    final meteran = await _db.query('meteran', orderBy: 'periode DESC');
    final tagihan = await _db.query(
      'tagihan',
      orderBy: 'periode DESC, nomor_kamar COLLATE NOCASE',
    );
    return DataKos(
      kamar: kamar.map(Kamar.fromMap).toList(),
      penghuni: penghuni.map(Penghuni.fromMap).toList(),
      meteran: meteran.map(Meteran.fromMap).toList(),
      tagihan: tagihan.map(Tagihan.fromMap).toList(),
    );
  }

  // ---------------------------------------------------------------- Kamar

  Future<int> simpanKamar(Kamar kamar) async {
    final kembar = await _db.query(
      'kamar',
      where: 'nomor = ? AND id <> ?',
      whereArgs: [kamar.nomor, kamar.id ?? 0],
    );
    if (kembar.isNotEmpty) {
      throw PelanggaranAturan('Nomor ${kamar.nomor} sudah dipakai kamar lain.');
    }
    return _simpan(_db, 'kamar', kamar.toMap());
  }

  Future<void> hapusKamar(int id) async {
    final penghuni = await _penghuniDi(_db, id);
    if (penghuni != null) {
      throw PelanggaranAturan(
        'Kamar masih ditempati ${penghuni.nama}, jadi belum bisa dihapus.',
      );
    }
    await _db.delete('kamar', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------------------------------------- Penghuni

  Future<int> simpanPenghuni(Penghuni penghuni) async {
    final kamarId = penghuni.kamarId;
    if (kamarId != null) {
      final saatIni = await _penghuniDi(_db, kamarId);
      if (!AturanKos.kamarBisaDitempati(
        idPenghuniSaatIni: saatIni?.id,
        idCalonPenghuni: penghuni.id,
      )) {
        throw PelanggaranAturan(
          'Kamar sedang ditempati ${saatIni!.nama}. Pilih kamar kosong.',
        );
      }
    }
    return _simpan(_db, 'penghuni', penghuni.toMap());
  }

  /// Mengosongkan kamar. Data penghuni dan tagihannya tetap tersimpan.
  Future<void> keluarkanPenghuni(int id) => _db.update(
    'penghuni',
    {'kamar_id': null},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<void> hapusPenghuni(int id) async {
    final tunggakan = await _db.query(
      'tagihan',
      where: 'penghuni_id = ? AND tanggal_bayar IS NULL',
      whereArgs: [id],
    );
    if (tunggakan.isNotEmpty) {
      throw PelanggaranAturan(
        'Masih ada ${tunggakan.length} tagihan yang belum dibayar, '
        'jadi penghuni belum bisa dihapus.',
      );
    }
    await _db.delete('penghuni', where: 'id = ?', whereArgs: [id]);
  }

  // --------------------------------------------------- Meteran dan tagihan

  /// Mencatat meteran bulan baru. Jika kamar terisi, tagihannya langsung dibuat.
  Future<void> catatMeteran(Meteran meteran) => _db.transaction((txn) async {
    final terakhir = await _meteranTerakhir(txn, meteran.kamarId);
    if (terakhir != null) {
      if (meteran.periode.compareTo(terakhir.periode) <= 0) {
        throw PelanggaranAturan(
          'Meteran ${namaPeriode(terakhir.periode)} sudah dicatat. '
          'Pilih bulan setelahnya.',
        );
      }
      if (meteran.awal != terakhir.akhir) {
        throw const PelanggaranAturan(
          'Meteran awal harus sama dengan meteran akhir bulan sebelumnya.',
        );
      }
    }
    final listrik = AturanKos.biayaListrik(
      awal: meteran.awal,
      akhir: meteran.akhir,
    );
    final id = await _simpan(txn, 'meteran', meteran.toMap());
    await _buatTagihan(txn, meteran, idMeteran: id, biayaListrik: listrik);
  });

  /// Memperbaiki catatan terakhir beserta tagihannya yang belum dibayar.
  Future<void> ubahMeteran(Meteran meteran) => _db.transaction((txn) async {
    await _pastikanBisaDiubah(txn, meteran);
    final listrik = AturanKos.biayaListrik(
      awal: meteran.awal,
      akhir: meteran.akhir,
    );
    await _simpan(txn, 'meteran', meteran.toMap());
    await txn.update(
      'tagihan',
      {
        'meteran_awal': meteran.awal,
        'meteran_akhir': meteran.akhir,
        'biaya_listrik': listrik,
      },
      where: 'meteran_id = ?',
      whereArgs: [meteran.id],
    );
  });

  /// Menghapus catatan terakhir beserta tagihannya yang belum dibayar.
  Future<void> hapusMeteran(Meteran meteran) => _db.transaction((txn) async {
    await _pastikanBisaDiubah(txn, meteran);
    await txn.delete(
      'tagihan',
      where: 'meteran_id = ?',
      whereArgs: [meteran.id],
    );
    await txn.delete('meteran', where: 'id = ?', whereArgs: [meteran.id]);
  });

  Future<void> bayarTagihan(int id, DateTime tanggalBayar) async {
    final baris = await _db.query('tagihan', where: 'id = ?', whereArgs: [id]);
    final tagihan = Tagihan.fromMap(baris.single);
    if (tagihan.lunas) {
      throw const PelanggaranAturan('Tagihan ini sudah lunas.');
    }
    await _db.update(
      'tagihan',
      {
        'tanggal_bayar': tanggalDb(tanggalBayar),
        'denda': tagihan.dendaPada(tanggalBayar),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Untuk pembayaran yang salah catat. Tagihan kembali menjadi belum bayar.
  Future<void> batalkanPembayaran(int id) => _db.update(
    'tagihan',
    {'tanggal_bayar': null, 'denda': 0},
    where: 'id = ?',
    whereArgs: [id],
  );

  // ------------------------------------------------------------- Pembantu

  /// Menambah baris baru jika id masih null, selain itu mengubah baris lama.
  Future<int> _simpan(
    DatabaseExecutor db,
    String tabel,
    Map<String, Object?> isi,
  ) async {
    final id = isi['id'] as int?;
    if (id == null) return db.insert(tabel, isi);
    await db.update(tabel, isi, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  Future<Penghuni?> _penghuniDi(DatabaseExecutor db, int kamarId) async {
    final baris = await db.query(
      'penghuni',
      where: 'kamar_id = ?',
      whereArgs: [kamarId],
    );
    return baris.map(Penghuni.fromMap).firstOrNull;
  }

  Future<Meteran?> _meteranTerakhir(DatabaseExecutor db, int kamarId) async {
    final baris = await db.query(
      'meteran',
      where: 'kamar_id = ?',
      whereArgs: [kamarId],
      orderBy: 'periode DESC',
      limit: 1,
    );
    return baris.map(Meteran.fromMap).firstOrNull;
  }

  /// Hanya catatan terakhir yang boleh diubah, supaya meteran awal bulan
  /// berikutnya tetap cocok. Tagihan yang sudah dibayar juga tidak boleh berubah.
  Future<void> _pastikanBisaDiubah(DatabaseExecutor db, Meteran meteran) async {
    final terakhir = await _meteranTerakhir(db, meteran.kamarId);
    if (terakhir?.id != meteran.id) {
      throw const PelanggaranAturan(
        'Hanya catatan meteran terakhir yang bisa diubah.',
      );
    }
    final lunas = await db.query(
      'tagihan',
      where: 'meteran_id = ? AND tanggal_bayar IS NOT NULL',
      whereArgs: [meteran.id],
    );
    if (lunas.isNotEmpty) {
      throw const PelanggaranAturan(
        'Tagihan bulan ini sudah dibayar, jadi meterannya tidak bisa diubah.',
      );
    }
  }

  Future<void> _buatTagihan(
    DatabaseExecutor db,
    Meteran meteran, {
    required int idMeteran,
    required int biayaListrik,
  }) async {
    final penghuni = await _penghuniDi(db, meteran.kamarId);

    // Kamar kosong, atau penghuninya baru masuk setelah bulan itu: tanpa tagihan.
    if (penghuni == null ||
        !AturanKos.ditagih(
          tanggalMasuk: penghuni.tanggalMasuk,
          periode: meteran.periode,
        )) {
      return;
    }

    final barisKamar = await db.query(
      'kamar',
      where: 'id = ?',
      whereArgs: [meteran.kamarId],
    );
    final kamar = Kamar.fromMap(barisKamar.single);
    final tagihan = Tagihan(
      penghuniId: penghuni.id,
      meteranId: idMeteran,
      namaPenghuni: penghuni.nama,
      nomorKamar: kamar.nomor,
      periode: meteran.periode,
      jatuhTempo: AturanKos.jatuhTempo(
        meteran.periode,
        tanggalMasuk: penghuni.tanggalMasuk,
      ),
      sewa: kamar.hargaSewa,
      meteranAwal: meteran.awal,
      meteranAkhir: meteran.akhir,
      biayaListrik: biayaListrik,
    );
    await db.insert('tagihan', tagihan.toMap());
  }
}
