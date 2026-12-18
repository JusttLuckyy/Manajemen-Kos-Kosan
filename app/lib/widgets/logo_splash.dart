import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'gerak.dart';

/// Sama dengan warna splash bawaan Android, supaya sambungannya tidak terlihat.
const warnaSplash = Color(0xFF008DFF);

/// Logo dan nama aplikasi di tengah layar.
class LogoSplash extends StatelessWidget {
  const LogoSplash({super.key, this.baruDibuka = false});

  /// Logonya tumbuh dari logo splash bawaan Android, lalu tulisannya muncul.
  final bool baruDibuka;

  @override
  Widget build(BuildContext context) {
    final tulisan = [
      Text(
        'Manajemen Kos',
        style: context.teks.headlineSmall!.copyWith(
          color: Colors.white,
          fontSize: 30,
        ),
      ),
      Text(
        'Kamar, listrik, dan tagihan',
        style: context.teks.bodyMedium!.copyWith(
          color: const Color(0xFF04203F),
          fontWeight: FontWeight.w500,
        ),
      ),
    ];
    final logo = Image.asset(
      'assets/logo.png',
      width: 280,
      excludeFromSemantics: true,
    );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (baruDibuka)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              // Diam dulu selama splash bawaan Android memudar.
              curve: const Interval(0.3, 1, curve: Curves.easeInOutCubic),
              child: logo,
              // Ukuran dan letak awalnya sama dengan logo splash bawaan.
              builder: (_, v, child) => Transform.translate(
                offset: Offset(0, 31 * (1 - v)),
                child: Transform.scale(scale: 0.66 + 0.34 * v, child: child),
              ),
            )
          else
            logo,
          for (final (i, t) in tulisan.indexed) ...[
            if (i > 0) const SizedBox(height: 4),
            if (baruDibuka) Muncul(urutan: i + 5, child: t) else t,
          ],
        ],
      ),
    );
  }
}
