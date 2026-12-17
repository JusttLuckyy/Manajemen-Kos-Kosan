import 'package:intl/intl.dart';

import '../models/periode.dart';

final _ribuan = NumberFormat('#,##0', 'id');

/// 1320 menjadi "1.320".
String angka(int nilai) => _ribuan.format(nilai);

/// 1180000 menjadi "Rp1.180.000".
String rupiah(int nilai) => 'Rp${angka(nilai)}';

/// "17 Desember 2026".
String tanggalPanjang(DateTime tanggal) =>
    DateFormat('d MMMM y', 'id').format(tanggal);

/// "17 Des".
String tanggalPendek(DateTime tanggal) =>
    DateFormat('d MMM', 'id').format(tanggal);

/// "Des 2026".
String namaPeriodePendek(Periode periode) =>
    DateFormat('MMM y', 'id').format(periode.hariPertama);

/// "Desember 2026".
String namaPeriode(Periode periode) =>
    DateFormat('MMMM y', 'id').format(periode.hariPertama);

/// "081234567001" menjadi "0812 3456 7001".
String nomorHpRapi(String nomor) => nomor.replaceAllMapped(
  RegExp(r'^(\d{4})(\d{4})(\d+)$'),
  (m) => '${m[1]} ${m[2]} ${m[3]}',
);

/// Format tanggal di database: "2026-12-17".
String tanggalDb(DateTime tanggal) => DateFormat('yyyy-MM-dd').format(tanggal);
