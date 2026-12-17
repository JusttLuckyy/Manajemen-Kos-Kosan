import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'gantungan_kunci.dart';
import 'gerak.dart';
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
  });

  final Widget? depan;
  final String judul;
  final String keterangan;
  final bool keteranganBahaya;

  /// Jika kosong dan barisnya bisa ditekan, diganti panah.
  final Widget? belakang;
  final VoidCallback? saatDitekan;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: saatDitekan,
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
          else if (saatDitekan != null)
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

/// Kartu satu kamar di papan kunci.
class KartuKunci extends StatelessWidget {
  const KartuKunci({
    super.key,
    required this.nomor,
    required this.judul,
    required this.keterangan,
    required this.kosong,
    required this.saatDitekan,
    this.tandaKunci,
  });

  final String nomor;
  final String judul;
  final String keterangan;
  final bool kosong;
  final VoidCallback saatDitekan;

  /// Lihat [KunciTerbang.tanda].
  final String? tandaKunci;

  @override
  Widget build(BuildContext context) => Material(
    color: kosong ? context.warna.latarKosong : context.skema.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: kosong
          ? BorderSide.none
          : BorderSide(color: context.skema.outlineVariant),
    ),
    child: InkWell(
      onTap: saatDitekan,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KunciTerbang(
              tanda: tandaKunci,
              kunci: GantunganKunci(nomor, kosong: kosong),
            ),
            const SizedBox(height: 10),
            Text(
              judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              keterangan,
              style: context.teks.bodySmall!.copyWith(
                color: kosong ? context.warna.teksKosong : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Menyusun [KartuKunci] dua kolom. Saat daftarnya disaring, kartu yang tersisa
/// bergeser ke tempat barunya.
class PapanKunci extends StatelessWidget {
  const PapanKunci({super.key, required this.kartu});

  final List<KartuKunci> kartu;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, batas) => Wrap(
      children: [
        for (final (i, k) in kartu.indexed)
          Bergeser(
            key: ValueKey(k.nomor),
            kolom: i % 2,
            baris: i ~/ 2,
            // Jarak antarkartu ikut dihitung sebagai ukuran kartu.
            child: AnimatedPadding(
              duration: Bergeser.lama,
              curve: Bergeser.lengkung,
              padding: EdgeInsets.only(
                left: i.isEven ? 0 : 6,
                right: i.isEven ? 6 : 0,
                bottom: 12,
              ),
              child: SizedBox(
                width: batas.maxWidth / 2 - 6,
                child: Muncul(urutan: i, child: k),
              ),
            ),
          ),
      ],
    ),
  );
}
