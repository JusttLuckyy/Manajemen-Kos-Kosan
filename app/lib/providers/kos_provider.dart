import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/data_kos.dart';
import '../models/kamar.dart';
import '../models/meteran.dart';
import '../models/penghuni.dart';
import '../services/data_contoh.dart';
import '../services/kos_database.dart';
import '../services/kos_repository.dart';

/// Sumber tanggal hari ini. Dibuat provider supaya bisa diganti saat test.
final hariIniProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final repositoryProvider = FutureProvider<KosRepository>((ref) async {
  final db = await KosDatabase.buka();
  ref.onDispose(db.close);
  return KosRepository(db);
}, retry: (_, _) => null);

/// State utama aplikasi: sedang memuat, error, atau berisi [DataKos].
final kosProvider = AsyncNotifierProvider<KosNotifier, DataKos>(
  KosNotifier.new,
  retry: (_, _) => null,
);

class KosNotifier extends AsyncNotifier<DataKos> {
  @override
  Future<DataKos> build() async {
    final repo = await ref.watch(repositoryProvider.future);
    return repo.muatSemua();
  }

  Future<void> simpanKamar(Kamar kamar) =>
      _jalankan((repo) => repo.simpanKamar(kamar));
  Future<void> hapusKamar(int id) => _jalankan((repo) => repo.hapusKamar(id));

  Future<void> simpanPenghuni(Penghuni penghuni) =>
      _jalankan((repo) => repo.simpanPenghuni(penghuni));
  Future<void> keluarkanPenghuni(int id) =>
      _jalankan((repo) => repo.keluarkanPenghuni(id));
  Future<void> hapusPenghuni(int id) =>
      _jalankan((repo) => repo.hapusPenghuni(id));

  /// Catatan tanpa id adalah catatan baru, selain itu perbaikan.
  Future<void> simpanMeteran(Meteran meteran) => _jalankan(
    (repo) => meteran.id == null
        ? repo.catatMeteran(meteran)
        : repo.ubahMeteran(meteran),
  );
  Future<void> hapusMeteran(Meteran meteran) =>
      _jalankan((repo) => repo.hapusMeteran(meteran));

  Future<void> bayarTagihan(int id, DateTime tanggal) =>
      _jalankan((repo) => repo.bayarTagihan(id, tanggal));
  Future<void> batalkanPembayaran(int id) =>
      _jalankan((repo) => repo.batalkanPembayaran(id));

  Future<void> isiContoh() =>
      _jalankan((repo) => isiDataContoh(repo, ref.read(hariIniProvider)()));

  /// Menjalankan satu perubahan, lalu memuat ulang data supaya semua layar ikut
  /// berubah. Jika aturan dilanggar, error diteruskan ke layar yang memanggil
  /// dan data di layar tidak berubah.
  Future<void> _jalankan(Future<void> Function(KosRepository repo) aksi) async {
    final repo = await ref.read(repositoryProvider.future);
    await aksi(repo);
    state = AsyncData(await repo.muatSemua());
  }
}
