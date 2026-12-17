/// Kamar kos. Status terisi atau kosong tidak disimpan di sini, karena selalu
/// dihitung dari data penghuni (lihat DataKos.penghuniDi).
class Kamar {
  const Kamar({this.id, required this.nomor, required this.hargaSewa});

  factory Kamar.fromMap(Map<String, Object?> map) => Kamar(
    id: map['id'] as int?,
    nomor: map['nomor'] as String,
    hargaSewa: map['harga_sewa'] as int,
  );

  final int? id;
  final String nomor;
  final int hargaSewa;

  Map<String, Object?> toMap() => {
    'id': id,
    'nomor': nomor,
    'harga_sewa': hargaSewa,
  };
}
