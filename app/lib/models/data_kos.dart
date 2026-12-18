import 'kamar.dart';
import 'meteran.dart';
import 'penghuni.dart';
import 'periode.dart';
import 'tagihan.dart';

/// Seluruh isi database dalam bentuk objek, plus pertanyaan yang sering
/// dipakai layar, misalnya kamar mana yang kosong.
class DataKos {
  const DataKos({
    this.kamar = const [],
    this.penghuni = const [],
    this.meteran = const [],
    this.tagihan = const [],
  });

  /// Urut nomor kamar.
  final List<Kamar> kamar;

  /// Urut nama.
  final List<Penghuni> penghuni;

  /// Urut periode, terbaru lebih dulu.
  final List<Meteran> meteran;

  /// Urut periode terbaru, lalu nomor kamar.
  final List<Tagihan> tagihan;

  Kamar? cariKamar(int? id) => kamar.where((k) => k.id == id).firstOrNull;
  Penghuni? cariPenghuni(int? id) =>
      penghuni.where((p) => p.id == id).firstOrNull;
  Meteran? cariMeteran(int? id) => meteran.where((m) => m.id == id).firstOrNull;
  Tagihan? cariTagihan(int? id) => tagihan.where((t) => t.id == id).firstOrNull;

  Penghuni? penghuniDi(int? kamarId) => kamarId == null
      ? null
      : penghuni.where((p) => p.kamarId == kamarId).firstOrNull;

  bool terisi(Kamar k) => penghuniDi(k.id) != null;
  List<Kamar> get kamarKosong => kamar.where((k) => !terisi(k)).toList();
  List<Kamar> get kamarTerisi => kamar.where(terisi).toList();

  /// Penghuni yang masih tinggal di kos, urut nomor kamar.
  List<Penghuni> get penghuniAktif =>
      kamar.map((k) => penghuniDi(k.id)).nonNulls.toList();
  List<Penghuni> get penghuniKeluar =>
      penghuni.where((p) => p.kamarId == null).toList();

  List<Meteran> meteranKamar(int? kamarId) =>
      meteran.where((m) => m.kamarId == kamarId).toList();
  Meteran? meteranTerakhir(int? kamarId) => meteranKamar(kamarId).firstOrNull;

  /// Kamar terisi yang meterannya belum dicatat untuk [periode].
  List<Kamar> belumDicatat(Periode periode) => kamarTerisi
      .where((k) => !meteranKamar(k.id).any((m) => m.periode == periode))
      .toList();

  List<Tagihan> get belumBayar => tagihan.where((t) => !t.lunas).toList();
  List<Tagihan> tagihanPeriode(Periode periode) =>
      tagihan.where((t) => t.periode == periode).toList();
  List<Tagihan> tagihanPenghuni(int? penghuniId) =>
      tagihan.where((t) => t.penghuniId == penghuniId).toList();

  int totalBelumBayar(DateTime hariIni) =>
      belumBayar.fold(0, (jumlah, t) => jumlah + t.totalPada(hariIni));

  /// Bagian uang yang sudah masuk bulan ini dibanding semua yang harus masuk,
  /// dari 0 sampai 1.
  double bagianMasuk(DateTime hariIni) {
    final masuk = uangMasuk(Periode.dari(hariIni));
    final semua = masuk + totalBelumBayar(hariIni);
    return semua == 0 ? 0 : masuk / semua;
  }

  /// Uang yang benar-benar diterima selama [periode], dilihat dari tanggal bayar.
  int uangMasuk(Periode periode) => tagihan
      .where((t) => t.lunas && Periode.dari(t.tanggalBayar!) == periode)
      .fold(0, (jumlah, t) => jumlah + t.totalPada(t.tanggalBayar!));
}
