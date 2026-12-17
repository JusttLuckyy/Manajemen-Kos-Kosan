import '../services/aturan_kos.dart';
import '../utils/format.dart';
import 'periode.dart';

/// Tagihan bulanan. Nama, nomor kamar, dan harga disalin saat tagihan dibuat,
/// supaya tagihan lama tidak berubah ketika data kamar atau penghuni diubah.
class Tagihan {
  const Tagihan({
    this.id,
    required this.penghuniId,
    required this.meteranId,
    required this.namaPenghuni,
    required this.nomorKamar,
    required this.periode,
    required this.jatuhTempo,
    required this.sewa,
    required this.meteranAwal,
    required this.meteranAkhir,
    required this.biayaListrik,
    this.tanggalBayar,
    this.denda = 0,
  });

  factory Tagihan.fromMap(Map<String, Object?> map) {
    final tanggalBayar = map['tanggal_bayar'] as String?;
    return Tagihan(
      id: map['id'] as int?,
      penghuniId: map['penghuni_id'] as int?,
      meteranId: map['meteran_id'] as int?,
      namaPenghuni: map['nama_penghuni'] as String,
      nomorKamar: map['nomor_kamar'] as String,
      periode: Periode.parse(map['periode'] as String),
      jatuhTempo: DateTime.parse(map['jatuh_tempo'] as String),
      sewa: map['sewa'] as int,
      meteranAwal: map['meteran_awal'] as int,
      meteranAkhir: map['meteran_akhir'] as int,
      biayaListrik: map['biaya_listrik'] as int,
      tanggalBayar: tanggalBayar == null ? null : DateTime.parse(tanggalBayar),
      denda: map['denda'] as int,
    );
  }

  final int? id;
  final int? penghuniId;
  final int? meteranId;
  final String namaPenghuni;
  final String nomorKamar;
  final Periode periode;
  final DateTime jatuhTempo;
  final int sewa;
  final int meteranAwal;
  final int meteranAkhir;
  final int biayaListrik;

  /// Null selama belum dibayar.
  final DateTime? tanggalBayar;

  /// Denda yang dikunci saat pembayaran dicatat.
  final int denda;

  bool get lunas => tanggalBayar != null;
  int get pemakaian => meteranAkhir - meteranAwal;

  int hariTerlambat(DateTime tanggal) => AturanKos.hariTerlambat(
    jatuhTempo: jatuhTempo,
    tanggal: tanggalBayar ?? tanggal,
  );

  /// Denda tagihan lunas sudah tetap. Denda tagihan yang belum dibayar
  /// mengikuti tanggal yang diberikan.
  int dendaPada(DateTime tanggal) => lunas
      ? denda
      : AturanKos.hitungDenda(jatuhTempo: jatuhTempo, tanggalBayar: tanggal);

  int totalPada(DateTime tanggal) => AturanKos.totalTagihan(
    sewa: sewa,
    biayaListrik: biayaListrik,
    denda: dendaPada(tanggal),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'penghuni_id': penghuniId,
    'meteran_id': meteranId,
    'nama_penghuni': namaPenghuni,
    'nomor_kamar': nomorKamar,
    'periode': '$periode',
    'jatuh_tempo': tanggalDb(jatuhTempo),
    'sewa': sewa,
    'meteran_awal': meteranAwal,
    'meteran_akhir': meteranAkhir,
    'biaya_listrik': biayaListrik,
    'tanggal_bayar': tanggalBayar == null ? null : tanggalDb(tanggalBayar!),
    'denda': denda,
  };
}
