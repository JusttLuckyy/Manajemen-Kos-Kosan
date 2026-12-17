import 'package:material_ui/material_ui.dart';

import '../services/aturan_kos.dart';

void tampilkanPesan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));
}

/// Menjalankan perubahan data lalu memberi tahu hasilnya.
/// Mengembalikan true jika berhasil.
Future<bool> jalankanAksi(
  BuildContext context,
  Future<void> Function() aksi, {
  required String berhasil,
}) async {
  String pesan;
  var sukses = false;
  try {
    await aksi();
    pesan = berhasil;
    sukses = true;
  } on PelanggaranAturan catch (e) {
    pesan = e.pesan;
  } on Exception {
    pesan = 'Data tidak tersimpan. Coba lagi.';
  }
  if (context.mounted) tampilkanPesan(context, pesan);
  return sukses;
}

/// Bertanya sebelum aksi yang menghapus atau mengubah data penting.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String pesan,
  required String tombol,
}) async {
  final setuju = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(tombol),
        ),
      ],
    ),
  );
  return setuju ?? false;
}
