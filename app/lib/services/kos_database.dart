import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Membuka file database dan membuat tabelnya saat pertama kali dipakai.
abstract final class KosDatabase {
  static Future<Database> buka() async => databaseFactory.openDatabase(
    join(await getDatabasesPath(), 'kos.db'),
    options: pengaturan,
  );

  static final OpenDatabaseOptions pengaturan = OpenDatabaseOptions(
    version: 1,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, _) async {
      for (final perintah in _tabel) {
        await db.execute(perintah);
      }
    },
  );

  static const List<String> _tabel = [
    '''
    CREATE TABLE kamar (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nomor TEXT NOT NULL UNIQUE COLLATE NOCASE,
      harga_sewa INTEGER NOT NULL CHECK (harga_sewa > 0)
    )''',
    // UNIQUE pada kamar_id menjaga satu kamar hanya untuk satu penghuni.
    // Nilai NULL boleh banyak, untuk penghuni yang sudah keluar.
    '''
    CREATE TABLE penghuni (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      no_hp TEXT NOT NULL,
      kamar_id INTEGER UNIQUE REFERENCES kamar(id),
      tanggal_masuk TEXT NOT NULL
    )''',
    '''
    CREATE TABLE meteran (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      kamar_id INTEGER NOT NULL REFERENCES kamar(id) ON DELETE CASCADE,
      periode TEXT NOT NULL,
      meteran_awal INTEGER NOT NULL,
      meteran_akhir INTEGER NOT NULL CHECK (meteran_akhir >= meteran_awal),
      UNIQUE (kamar_id, periode)
    )''',
    '''
    CREATE TABLE tagihan (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      penghuni_id INTEGER REFERENCES penghuni(id) ON DELETE SET NULL,
      meteran_id INTEGER UNIQUE REFERENCES meteran(id) ON DELETE SET NULL,
      nama_penghuni TEXT NOT NULL,
      nomor_kamar TEXT NOT NULL,
      periode TEXT NOT NULL,
      jatuh_tempo TEXT NOT NULL,
      sewa INTEGER NOT NULL,
      meteran_awal INTEGER NOT NULL,
      meteran_akhir INTEGER NOT NULL,
      biaya_listrik INTEGER NOT NULL,
      tanggal_bayar TEXT,
      denda INTEGER NOT NULL DEFAULT 0
    )''',
  ];
}
