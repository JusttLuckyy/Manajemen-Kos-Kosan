import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'gantungan_kunci.dart';
import 'gerak.dart';
import 'perpindahan.dart';
import 'uang_bergerak.dart';

/// Kartu putih bersudut bulat. Jika berisi beberapa baris, antarbaris diberi
/// garis. Baris yang punya key muncul bergantian dan bergeser saat urutannya
/// berubah.
class Kartu extends StatelessWidget {
  const Kartu({super.key, required this.anak, this.jarak = EdgeInsets.zero});

  final List<Widget> anak;
  final EdgeInsets jarak;

  @override
  Widget build(BuildContext context) => Material(
    color: context.skema.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.skema.outlineVariant),
    ),
    child: Padding(
      padding: jarak,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, widget) in anak.indexed)
            if (widget.key == null)
              ..._denganGaris(i, widget)
            else
              Bergeser(
                key: widget.key,
                baris: i,
                child: Muncul(
                  urutan: i,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _denganGaris(i, widget),
                  ),
                ),
              ),
        ],
      ),
    ),
  );

  List<Widget> _denganGaris(int i, Widget widget) => [
    if (i > 0 && jarak == EdgeInsets.zero) const Divider(),
    widget,
  ];
}

/// Satu baris di dalam [Kartu].
class Baris extends StatelessWidget {
  const Baris({
    super.key,
    this.depan,
    required this.judul,
    required this.keterangan,
    this.keteranganBahaya = false,
    this.belakang,
    this.saatDitekan,
    this.alamatDetail,
  });

  final Widget? depan;
  final String judul;
  final String keterangan;
  final bool keteranganBahaya;

  /// Jika kosong dan barisnya bisa ditekan, diganti panah.
  final Widget? belakang;
  final VoidCallback? saatDitekan;

  /// Layar detail yang dibuka dengan barisnya membesar. Dipakai sebagai ganti
  /// [saatDitekan].
  final String? alamatDetail;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: alamatDetail == null
        ? saatDitekan
        : () => bukaDetail(context, alamatDetail!),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          ?depan,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  judul,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  keterangan,
                  style: context.teks.bodySmall!.copyWith(
                    color: keteranganBahaya ? context.skema.error : null,
                  ),
                ),
              ],
            ),
          ),
          if (belakang != null)
            belakang!
          else if (saatDitekan != null || alamatDetail != null)
            const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
}

/// Rincian "nama ... nilai", dipakai di tagihan.
class BarisRincian extends StatelessWidget {
  const BarisRincian(
    this.nama,
    this.nilai, {
    super.key,
    this.keterangan,
    this.bahaya = false,
    this.total = false,
  }) : uang = null,
       uangAwal = null;

  /// Nilainya rupiah yang bergerak saat berubah. [uangAwal] mengikuti
  /// [UangBergerak.dari].
  const BarisRincian.uang(
    this.nama,
    int this.uang, {
    super.key,
    this.uangAwal,
    this.keterangan,
    this.bahaya = false,
    this.total = false,
  }) : nilai = '';

  final String nama;
  final String nilai;
  final int? uang;
  final int? uangAwal;
  final String? keterangan;
  final bool bahaya;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final gaya = TextStyle(
      color: bahaya ? context.skema.error : null,
      fontSize: total ? 18 : null,
      fontWeight: total ? FontWeight.w700 : null,
    );
    final gayaNilai = gaya.copyWith(fontWeight: FontWeight.w700);
    return Column(
      children: [
        if (total) const Padding(padding: EdgeInsets.all(6), child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama, style: gaya),
                    if (keterangan != null)
                      Text(keterangan!, style: context.teks.bodySmall),
                  ],
                ),
              ),
              if (uang case final uang?)
                UangBergerak(uang, dari: uangAwal, gaya: gayaNilai)
              else
                Text(nilai, style: gayaNilai),
            ],
          ),
        ),
      ],
    );
  }
}

/// Isi satu kartu kamar di [PapanKunci].
class KartuKunci {
  const KartuKunci({
    required this.nomor,
    required this.judul,
    required this.keterangan,
    required this.kosong,
    required this.alamat,
    this.tandaKunci,
  });

  final String nomor;
  final String judul;
  final String keterangan;
  final bool kosong;

  /// Layar detail yang dibuka saat kartunya ditekan.
  final String alamat;

  /// Lihat [KunciTerbang.tanda].
  final String? tandaKunci;
}

class _GambarKartu extends StatelessWidget {
  const _GambarKartu(this.kartu, {required this.daftar});

  final KartuKunci kartu;
  final bool daftar;

  @override
  Widget build(BuildContext context) => Material(
    color: kartu.kosong ? context.warna.latarKosong : context.skema.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: kartu.kosong
          ? BorderSide.none
          : BorderSide(color: context.skema.outlineVariant),
    ),
    child: InkWell(
      onTap: () => bukaDetail(context, kartu.alamat),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 14,
            child: KunciTerbang(
              tanda: kartu.tandaKunci,
              kunci: GantunganKunci(kartu.nomor, kosong: kartu.kosong),
            ),
          ),
          // Di papan tulisannya di bawah kunci, di daftar di sampingnya. Geser
          // ke samping dan ke atas bergantian supaya tidak menimpa kuncinya.
          AnimatedPositioned(
            duration: PapanKunci.lama,
            curve: daftar ? const Interval(0.35, 1) : const Interval(0, 0.65),
            left: 14,
            right: 14,
            top: daftar ? 14 : 64,
            child: AnimatedPadding(
              duration: PapanKunci.lama,
              curve: daftar ? const Interval(0, 0.35) : const Interval(0.65, 1),
              padding: EdgeInsets.only(left: daftar ? 78 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    kartu.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      height: PapanKunci._tinggiBaris,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    kartu.keterangan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.teks.bodySmall!.copyWith(
                      height: PapanKunci._tinggiBaris,
                      color: kartu.kosong ? context.warna.teksKosong : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Menyusun [KartuKunci] dua kolom, atau satu kolom jika [daftar]. Kartu
/// bergeser ke tempat barunya saat susunannya berubah atau daftarnya disaring.
class PapanKunci extends StatelessWidget {
  const PapanKunci({super.key, required this.kartu, this.daftar = false});

  static const lama = Duration(milliseconds: 380);
  static const lengkung = Curves.easeInOutCubic;
  static const _tinggiBaris = 1.35;
  static const _jarak = 12.0;

  final List<KartuKunci> kartu;
  final bool daftar;

  @override
  Widget build(BuildContext context) {
    // Tinggi kartu mengikuti ukuran huruf yang dipilih di pengaturan HP.
    final huruf = MediaQuery.textScalerOf(context);
    final tulisan =
        (huruf.scale(context.teks.bodyMedium!.fontSize!) +
                huruf.scale(context.teks.bodySmall!.fontSize!)) *
            _tinggiBaris +
        2;
    final tinggi = (daftar ? 28 : 78) + tulisan.ceilToDouble();
    final kolom = daftar ? 1 : 2;
    final baris = (kartu.length / kolom).ceil();

    return LayoutBuilder(
      builder: (context, batas) {
        final lebar = (batas.maxWidth - _jarak * (kolom - 1)) / kolom;
        return AnimatedContainer(
          duration: lama,
          curve: lengkung,
          height: baris * (tinggi + _jarak) - _jarak,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, k) in kartu.indexed)
                AnimatedPositioned(
                  key: ValueKey(k.nomor),
                  duration: lama,
                  curve: lengkung,
                  left: i % kolom * (lebar + _jarak),
                  top: i ~/ kolom * (tinggi + _jarak),
                  width: lebar,
                  height: tinggi,
                  child: Muncul(
                    urutan: i,
                    child: _GambarKartu(k, daftar: daftar),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
