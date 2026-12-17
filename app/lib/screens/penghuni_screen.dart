import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/penghuni.dart';
import '../models/periode.dart';
import '../providers/kos_provider.dart';
import '../utils/format.dart';
import '../widgets/gantungan_kunci.dart';
import '../widgets/kartu.dart';
import '../widgets/label_status.dart';
import '../widgets/layar.dart';
import '../widgets/tampilan_data.dart';

class PenghuniScreen extends ConsumerWidget {
  const PenghuniScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bulanIni = Periode.dari(ref.watch(hariIniProvider)());
    return TampilanData(
      judul: 'Penghuni',
      builder: (context, data) {
        final aktif = data.penghuniAktif;
        final keluar = data.penghuniKeluar;
        return Layar(
          judul: 'Penghuni',
          menumpang: aktif.isNotEmpty,
          tombolMelayang: FloatingActionButton.extended(
            onPressed: () => context.push('/penghuni/tambah'),
            icon: const Icon(Icons.add),
            label: const Text('Tambah penghuni'),
          ),
          isi: [
            if (aktif.isEmpty)
              const TampilanPesan(
                ikon: Icons.people_outline,
                judul: 'Belum ada penghuni',
                pesan: 'Tambahkan penghuni dan pilih kamar yang kosong.',
              )
            else
              Kartu(
                anak: [
                  for (final p in aktif) _baris(context, data, p, bulanIni),
                ],
              ),
            if (keluar.isNotEmpty) ...[
              const JudulBagian('Sudah keluar'),
              Kartu(
                anak: [
                  for (final p in keluar) _baris(context, data, p, bulanIni),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _baris(
    BuildContext context,
    DataKos data,
    Penghuni p,
    Periode bulanIni,
  ) {
    final kamar = data.cariKamar(p.kamarId);
    final tagihan = data.tagihanPenghuni(p.id);
    final menunggak = tagihan.any((t) => !t.lunas);
    final adaBulanIni = tagihan.any((t) => t.periode == bulanIni);
    return Baris(
      key: ValueKey(p.id),
      depan: kamar == null ? null : GantunganKunci(kamar.nomor),
      judul: p.nama,
      keterangan: nomorHpRapi(p.noHp),
      belakang: menunggak
          ? const LabelStatus(lunas: false)
          : kamar == null
          ? null
          : LabelStatus(lunas: adaBulanIni ? true : null),
      saatDitekan: () => context.push('/penghuni/${p.id}'),
    );
  }
}
