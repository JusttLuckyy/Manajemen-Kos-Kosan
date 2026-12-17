import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../utils/tema.dart';

/// Angka kWh yang tampil seperti meteran listrik, minimal lima digit.
class AngkaMeteran extends StatelessWidget {
  const AngkaMeteran(this.nilai, {super.key});

  final int nilai;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${angka(nilai)} kWh',
    excludeSemantics: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          for (final digit in '$nilai'.padLeft(5, '0').split(''))
            Container(
              width: 30,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.warna.kunci,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                digit,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Text(' kWh', style: context.teks.bodySmall),
        ],
      ),
    ),
  );
}
