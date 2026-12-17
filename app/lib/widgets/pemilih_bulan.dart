import 'package:material_ui/material_ui.dart';

import '../models/periode.dart';
import '../utils/format.dart';
import 'kartu.dart';

/// Panah kiri dan kanan untuk berpindah bulan. Tanpa [minimal] atau [maksimal]
/// berarti tidak dibatasi.
class PemilihBulan extends StatelessWidget {
  const PemilihBulan({
    super.key,
    required this.periode,
    required this.saatBerubah,
    this.minimal,
    this.maksimal,
  });

  final Periode periode;
  final ValueChanged<Periode> saatBerubah;
  final Periode? minimal;
  final Periode? maksimal;

  @override
  Widget build(BuildContext context) {
    final bisaMundur = minimal == null || periode.compareTo(minimal!) > 0;
    final bisaMaju = maksimal == null || periode.compareTo(maksimal!) < 0;
    return Kartu(
      anak: [
        Row(
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: bisaMundur
                  ? () => saatBerubah(periode.geser(-1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                namaPeriode(periode),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: bisaMaju ? () => saatBerubah(periode.geser(1)) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}
