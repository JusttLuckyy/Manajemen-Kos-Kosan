import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';

/// Label kecil berwarna untuk status tagihan.
class LabelStatus extends StatelessWidget {
  /// [lunas] null berarti belum ada tagihan.
  const LabelStatus({super.key, required this.lunas});

  final bool? lunas;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final (teks, latar, tulisan) = switch (lunas) {
      true => ('Lunas', warna.latarLunas, warna.lunas),
      false => ('Belum bayar', warna.latarBahaya, context.skema.error),
      null => (
        'Belum ada tagihan',
        context.skema.primaryContainer,
        warna.tautan,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: tulisan,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
