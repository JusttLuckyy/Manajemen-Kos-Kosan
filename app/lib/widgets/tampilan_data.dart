import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../providers/kos_provider.dart';
import '../utils/tema.dart';
import 'layar.dart';

/// Memilih tampilan sesuai keadaan data: memuat, error, atau siap dipakai.
class TampilanData extends ConsumerWidget {
  const TampilanData({super.key, required this.judul, required this.builder});

  final String judul;
  final Widget Function(BuildContext context, DataKos data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keadaan = ref.watch(kosProvider);
    final data = keadaan.value;
    if (data != null) return builder(context, data);

    return Layar(
      // Key berbeda supaya isi yang selesai dimuat ikut muncul bergantian.
      key: const ValueKey('belum ada data'),
      judul: judul,
      isi: [
        if (keadaan.isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 120),
            child: Center(
              child: CircularProgressIndicator(semanticsLabel: 'Memuat data'),
            ),
          )
        else
          TampilanPesan(
            ikon: Icons.error_outline,
            judul: 'Data tidak bisa dibuka',
            pesan: 'Coba lagi. Jika masih gagal, tutup lalu buka aplikasi.',
            tombol: FilledButton(
              onPressed: () => ref.invalidate(repositoryProvider),
              child: const Text('Coba lagi'),
            ),
          ),
      ],
    );
  }
}

/// Pesan di tengah layar, untuk data kosong dan error.
class TampilanPesan extends StatelessWidget {
  const TampilanPesan({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.tombol,
  });

  final IconData ikon;
  final String judul;
  final String pesan;
  final Widget? tombol;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 16),
    child: Column(
      children: [
        Icon(ikon, size: 56, color: context.warna.tautan),
        const SizedBox(height: 16),
        Text(
          judul,
          style: context.teks.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          pesan,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.skema.onSurfaceVariant),
        ),
        if (tombol != null) ...[const SizedBox(height: 24), tombol!],
      ],
    ),
  );
}
