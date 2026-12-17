import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/kos_provider.dart';
import '../utils/tema.dart';

/// Logo saat aplikasi dibuka. Pindah ke Beranda begitu database selesai dibuka,
/// termasuk jika gagal, karena pesan error ditampilkan di Beranda.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// Waktu tampil minimal supaya logo tidak hanya berkedip.
  static const _minimal = Duration(milliseconds: 900);

  @override
  void initState() {
    super.initState();
    _bukaBeranda();
  }

  Future<void> _bukaBeranda() async {
    final tunggu = Future<void>.delayed(_minimal);
    try {
      await ref.read(kosProvider.future);
    } on Exception {
      // Beranda menampilkan pesan error dan tombol coba lagi.
    }
    await tunggu;
    if (mounted) context.go('/beranda');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF008DFF),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/logo.png',
            width: 280,
            excludeFromSemantics: true,
          ),
          Text(
            'Manajemen Kos',
            style: context.teks.headlineSmall!.copyWith(
              color: Colors.white,
              fontSize: 30,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kamar, listrik, dan tagihan',
            style: TextStyle(
              color: Color(0xFF04203F),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
