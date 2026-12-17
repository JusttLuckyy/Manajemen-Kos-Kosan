import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../utils/tema.dart';

/// Angka kWh yang tampil seperti meteran listrik, minimal lima digit.
/// Setiap digit berputar dulu sebelum berhenti di angkanya.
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
          for (final (i, digit) in '$nilai'.padLeft(5, '0').split('').indexed)
            _RodaDigit(int.parse(digit), urutan: i),
          Text(' kWh', style: context.teks.bodySmall),
        ],
      ),
    ),
  );
}

/// Satu kotak digit. Berputar satu kali penuh lalu berhenti di [digit].
class _RodaDigit extends StatelessWidget {
  const _RodaDigit(this.digit, {required this.urutan});

  final int digit;

  /// Digit di kanan berhenti lebih lambat, seperti meteran asli.
  final int urutan;

  static const _tinggi = 40.0;

  /// Menunggu perpindahan layar selesai supaya putarannya terlihat utuh.
  static const _tunggu = 300;

  @override
  Widget build(BuildContext context) {
    final putar = 550 + 70 * urutan.clamp(0, 5);
    return Container(
      width: 30,
      height: _tinggi,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.warna.kunci,
        borderRadius: BorderRadius.circular(4),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 10.0 + digit),
        duration: Duration(milliseconds: _tunggu + putar),
        curve: Interval(
          _tunggu / (_tunggu + putar),
          1,
          curve: Curves.easeOutCubic,
        ),
        builder: (_, putaran, _) {
          final atas = putaran.floor();
          // Angka sekarang naik keluar kotak, angka berikutnya masuk dari bawah.
          return Stack(
            fit: StackFit.expand,
            children: [
              for (final n in [atas, atas + 1])
                Transform.translate(
                  offset: Offset(0, (n - putaran) * _tinggi),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${n % 10}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
