import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/tagihan.dart';
import '../utils/format.dart';
import 'gantungan_kunci.dart';
import 'kartu.dart';
import 'label_status.dart';

/// Baris tagihan yang sama untuk Beranda, Tagihan, dan Detail penghuni.
class BarisTagihan extends StatelessWidget {
  const BarisTagihan(
    this.tagihan, {
    super.key,
    required this.hariIni,
    this.denganKamar = true,
    this.denganPeriode = false,
  });

  final Tagihan tagihan;
  final DateTime hariIni;

  /// False menampilkan nama bulan, untuk riwayat satu penghuni.
  final bool denganKamar;

  /// Menambahkan nama bulan, untuk daftar yang berisi beberapa bulan.
  final bool denganPeriode;

  @override
  Widget build(BuildContext context) {
    final t = tagihan;
    final hari = t.hariTerlambat(hariIni);
    final keterangan = switch (t) {
      _ when t.lunas => 'Dibayar ${tanggalPendek(t.tanggalBayar!)}',
      _ when hari > 0 => 'Terlambat $hari hari',
      _ => 'Jatuh tempo ${tanggalPendek(t.jatuhTempo)}',
    };
    return Baris(
      depan: denganKamar ? GantunganKunci(t.nomorKamar) : null,
      judul: denganKamar ? t.namaPenghuni : namaPeriode(t.periode),
      keterangan: denganPeriode
          ? '${namaPeriodePendek(t.periode)}\n$keterangan'
          : keterangan,
      keteranganBahaya: !t.lunas && hari > 0,
      belakang: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          Text(
            rupiah(t.totalPada(hariIni)),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          LabelStatus(lunas: t.lunas),
        ],
      ),
      saatDitekan: () => context.push('/tagihan/${t.id}'),
    );
  }
}
