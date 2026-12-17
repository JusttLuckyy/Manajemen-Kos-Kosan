/// Satu bulan tagihan, misalnya Desember 2026. Disimpan sebagai teks "2026-12".
class Periode implements Comparable<Periode> {
  const Periode(this.tahun, this.bulan);

  factory Periode.dari(DateTime tanggal) =>
      Periode(tanggal.year, tanggal.month);

  factory Periode.parse(String teks) {
    final bagian = teks.split('-');
    return Periode(int.parse(bagian[0]), int.parse(bagian[1]));
  }

  final int tahun;
  final int bulan;

  DateTime get hariPertama => DateTime(tahun, bulan);
  DateTime get hariTerakhir => DateTime(tahun, bulan + 1, 0);

  /// Geser sekian bulan, boleh negatif. Pergantian tahun diurus oleh DateTime.
  Periode geser(int jumlahBulan) =>
      Periode.dari(DateTime(tahun, bulan + jumlahBulan));

  @override
  int compareTo(Periode lain) =>
      (tahun * 12 + bulan).compareTo(lain.tahun * 12 + lain.bulan);

  @override
  bool operator ==(Object other) =>
      other is Periode && other.tahun == tahun && other.bulan == bulan;

  @override
  int get hashCode => Object.hash(tahun, bulan);

  @override
  String toString() => '$tahun-${bulan.toString().padLeft(2, '0')}';
}
