import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';

/// Nominal rupiah yang berjalan ke nilai barunya setiap kali berubah.
/// Pembaca layar langsung mendapat nilai akhirnya.
class UangBergerak extends StatelessWidget {
  const UangBergerak(this.nilai, {super.key, this.dari, this.gaya});

  final int nilai;

  /// Nilai awal saat pertama tampil. Jika kosong, langsung [nilai].
  final int? dari;
  final TextStyle? gaya;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
    tween: IntTween(begin: dari ?? nilai, end: nilai),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeOutCubic,
    builder: (_, sementara, _) => Text(
      rupiah(sementara),
      semanticsLabel: rupiah(nilai),
      maxLines: 1,
      style: gaya,
    ),
  );
}
