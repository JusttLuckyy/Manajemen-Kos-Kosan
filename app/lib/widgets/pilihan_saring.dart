import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';

/// Deretan pilihan untuk menyaring daftar, misalnya Semua, Kosong, Terisi.
class PilihanSaring<T> extends StatelessWidget {
  const PilihanSaring({
    super.key,
    required this.pilihan,
    required this.terpilih,
    required this.saatDipilih,
  });

  final Map<T, String> pilihan;
  final T terpilih;
  final ValueChanged<T> saatDipilih;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final MapEntry(key: nilai, value: teks) in pilihan.entries)
        ChoiceChip(
          label: Text(teks),
          selected: nilai == terpilih,
          showCheckmark: false,
          selectedColor: context.warna.kunci,
          backgroundColor: context.skema.surface,
          side: BorderSide(color: context.skema.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          labelStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: nilai == terpilih ? Colors.white : context.skema.onSurface,
          ),
          onSelected: (_) => saatDipilih(nilai),
        ),
    ],
  );
}
