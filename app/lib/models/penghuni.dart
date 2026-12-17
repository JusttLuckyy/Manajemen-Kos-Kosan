import '../utils/format.dart';

/// Penghuni kos. [kamarId] bernilai null jika sudah keluar dari kos.
class Penghuni {
  const Penghuni({
    this.id,
    required this.nama,
    required this.noHp,
    required this.kamarId,
    required this.tanggalMasuk,
  });

  factory Penghuni.fromMap(Map<String, Object?> map) => Penghuni(
    id: map['id'] as int?,
    nama: map['nama'] as String,
    noHp: map['no_hp'] as String,
    kamarId: map['kamar_id'] as int?,
    tanggalMasuk: DateTime.parse(map['tanggal_masuk'] as String),
  );

  final int? id;
  final String nama;
  final String noHp;
  final int? kamarId;
  final DateTime tanggalMasuk;

  Map<String, Object?> toMap() => {
    'id': id,
    'nama': nama,
    'no_hp': noHp,
    'kamar_id': kamarId,
    'tanggal_masuk': tanggalDb(tanggalMasuk),
  };
}
