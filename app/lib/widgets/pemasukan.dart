import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../utils/tema.dart';
import 'gerak.dart';
import 'kartu.dart';
import 'uang_bergerak.dart';

/// Uang yang sudah masuk bulan ini, dengan bar yang terisi sesuai [bagian].
class KartuPemasukan extends StatelessWidget {
  const KartuPemasukan({
    super.key,
    required this.masuk,
    required this.belum,
    required this.bagian,
  });

  final int masuk;
  final int belum;

  /// Dari 0 sampai 1, lihat `DataKos.bagianMasuk`.
  final double bagian;

  @override
  Widget build(BuildContext context) => Kartu(
    jarak: const EdgeInsets.all(16),
    anak: [
      Text('Sudah masuk bulan ini', style: context.teks.bodySmall),
      const SizedBox(height: 2),
      UangBergerak(masuk, dari: 0, gaya: context.teks.titleLarge),
      const SizedBox(height: 10),
      ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: bagian),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, isi, _) => LinearProgressIndicator(
            value: isi,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: context.skema.primary,
            backgroundColor: context.skema.primaryContainer,
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        '${(bagian * 100).round()}% dari ${rupiah(masuk + belum)}',
        style: context.teks.bodySmall,
      ),
    ],
  );
}

/// Beberapa angka berjajar dengan lebar sama, misalnya jumlah kamar kosong.
class BarisAngka extends StatelessWidget {
  const BarisAngka(this.angka, {super.key});

  final Map<String, int> angka;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final (i, MapEntry(key: nama, value: jumlah))
            in angka.entries.indexed)
          Expanded(
            child: Muncul(
              urutan: i,
              child: Kartu(
                jarak: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                anak: [
                  MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$jumlah', style: context.teks.titleLarge),
                        Text(nama, style: context.teks.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
