import 'periode.dart';

/// Catatan meteran listrik satu kamar untuk satu bulan.
class Meteran {
  const Meteran({
    this.id,
    required this.kamarId,
    required this.periode,
    required this.awal,
    required this.akhir,
  });

  factory Meteran.fromMap(Map<String, Object?> map) => Meteran(
    id: map['id'] as int?,
    kamarId: map['kamar_id'] as int,
    periode: Periode.parse(map['periode'] as String),
    awal: map['meteran_awal'] as int,
    akhir: map['meteran_akhir'] as int,
  );

  final int? id;
  final int kamarId;
  final Periode periode;
  final int awal;
  final int akhir;

  int get pemakaian => akhir - awal;

  Map<String, Object?> toMap() => {
    'id': id,
    'kamar_id': kamarId,
    'periode': '$periode',
    'meteran_awal': awal,
    'meteran_akhir': akhir,
  };
}
