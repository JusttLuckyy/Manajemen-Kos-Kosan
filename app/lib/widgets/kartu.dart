import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'gantungan_kunci.dart';

/// Kartu putih bersudut bulat. Jika berisi beberapa baris, antarbaris diberi
/// garis.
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
          for (final (i, widget) in anak.indexed) ...[
            if (i > 0 && jarak == EdgeInsets.zero) const Divider(),
            widget,
          ],
        ],
      ),
    ),
  );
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
  });

  final String nama;
  final String nilai;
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
              Text(nilai, style: gaya.copyWith(fontWeight: FontWeight.w700)),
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
  });

  final String nomor;
  final String judul;
  final String keterangan;
  final bool kosong;
  final VoidCallback saatDitekan;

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
            GantunganKunci(nomor, kosong: kosong),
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

/// Menyusun [KartuKunci] dua kolom dengan tinggi mengikuti isinya.
class PapanKunci extends StatelessWidget {
  const PapanKunci({super.key, required this.kartu});

  final List<KartuKunci> kartu;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      for (var i = 0; i < kartu.length; i += 2)
        Row(
          spacing: 12,
          children: [
            Expanded(child: kartu[i]),
            Expanded(
              child: i + 1 < kartu.length ? kartu[i + 1] : const SizedBox(),
            ),
          ],
        ),
    ],
  );
}
