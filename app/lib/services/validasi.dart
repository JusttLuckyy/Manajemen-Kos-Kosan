/// Validasi isian form. Setiap fungsi mengembalikan pesan error,
/// atau null jika isiannya benar.
abstract final class Validasi {
  static String? wajib(String? isi, String namaKolom) =>
      (isi ?? '').trim().isEmpty ? '$namaKolom wajib diisi.' : null;

  static String? nama(String? isi) {
    final kosong = wajib(isi, 'Nama');
    if (kosong != null) return kosong;
    return isi!.trim().length < 3 ? 'Nama minimal 3 huruf.' : null;
  }

  static String? hargaSewa(String? isi) {
    final kosong = wajib(isi, 'Harga sewa');
    if (kosong != null) return kosong;
    final harga = angka(isi);
    return harga == null || harga <= 0
        ? 'Harga sewa harus lebih dari Rp0.'
        : null;
  }

  static String? nomorHp(String? isi) {
    final kosong = wajib(isi, 'Nomor HP');
    if (kosong != null) return kosong;
    return nomorInternasional(isi!) == null
        ? 'Nomor HP tidak valid. Contoh: 0812 3456 7890.'
        : null;
  }

  /// Membaca angka yang ditulis dengan titik ribuan, misalnya "1.000.000".
  static int? angka(String? isi) =>
      int.tryParse((isi ?? '').replaceAll(RegExp(r'[^0-9]'), ''));

  /// Mengubah "0812..." atau "+62 812..." menjadi "62812..." untuk WhatsApp.
  /// Hasilnya null jika bukan nomor HP Indonesia.
  static String? nomorInternasional(String nomor) {
    var digit = nomor.replaceAll(RegExp(r'[\s\-+().]'), '');
    if (digit.startsWith('0')) digit = '62${digit.substring(1)}';
    return RegExp(r'^628\d{7,11}$').hasMatch(digit) ? digit : null;
  }
}
