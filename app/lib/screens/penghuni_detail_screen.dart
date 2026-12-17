import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../utils/format.dart';
import '../utils/tema.dart';
import '../widgets/aksi.dart';
import '../widgets/baris_tagihan.dart';
import '../widgets/gantungan_kunci.dart';
import '../widgets/kartu.dart';
import '../widgets/layar.dart';
import '../widgets/tampilan_data.dart';

class PenghuniDetailScreen extends ConsumerWidget {
  const PenghuniDetailScreen({super.key, required this.id});

  final int id;

  static const _judul = 'Detail penghuni';

  @override
  Widget build(BuildContext context, WidgetRef ref) => TampilanData(
    judul: _judul,
    builder: (context, data) {
      final penghuni = data.cariPenghuni(id);
      return penghuni == null
          ? const Layar(judul: _judul, isi: [])
          : _isi(context, ref, data, penghuni);
    },
  );

  Widget _isi(BuildContext context, WidgetRef ref, DataKos data, Penghuni p) {
    final kamar = data.cariKamar(p.kamarId);
    final tagihan = data.tagihanPenghuni(id);
    final hariIni = ref.watch(hariIniProvider)();

    return Layar(
      judul: _judul,
      menumpang: true,
      aksi: [
        IconButton(
          tooltip: 'Ubah penghuni',
          onPressed: () => context.push('/penghuni/$id/ubah'),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Hapus penghuni',
          onPressed: () => _hapus(context, ref, p),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      kepala: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.nama,
            style: context.teks.headlineSmall!.copyWith(color: Colors.white),
          ),
          Text(
            nomorHpRapi(p.noHp),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.warna.teksKecilKepala,
            ),
          ),
        ],
      ),
      bawah: [
        if (kamar != null)
          OutlinedButton(
            onPressed: () => _keluar(context, ref, data, p),
            child: const Text('Keluar dari kos'),
          ),
      ],
      isi: [
        Kartu(
          anak: [
            if (kamar == null)
              Baris(
                depan: const Icon(Icons.logout),
                judul: 'Sudah keluar dari kos',
                keterangan: 'Ubah data untuk memilih kamar lagi',
                saatDitekan: () => context.push('/penghuni/$id/ubah'),
              )
            else
              Baris(
                depan: GantunganKunci(kamar.nomor),
                judul: 'Kamar ${kamar.nomor}',
                keterangan: 'Masuk ${tanggalPanjang(p.tanggalMasuk)}',
                saatDitekan: () => context.push('/kamar/${kamar.id}'),
              ),
          ],
        ),
        if (tagihan.isEmpty)
          const TampilanPesan(
            ikon: Icons.receipt_long_outlined,
            judul: 'Belum ada tagihan',
            pesan: 'Tagihan dibuat saat meteran kamarnya dicatat.',
          )
        else ...[
          const JudulBagian('Riwayat tagihan'),
          Kartu(
            anak: [
              for (final t in tagihan)
                BarisTagihan(t, hariIni: hariIni, denganKamar: false),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _keluar(
    BuildContext context,
    WidgetRef ref,
    DataKos data,
    Penghuni p,
  ) async {
    final tunggakan = data.tagihanPenghuni(id).where((t) => !t.lunas).length;
    final setuju = await konfirmasi(
      context,
      judul: '${p.nama} keluar dari kos?',
      pesan: [
        'Kamarnya menjadi kosong. Data dan riwayat tagihan tetap tersimpan.',
        if (tunggakan > 0) 'Masih ada $tunggakan tagihan yang belum dibayar.',
      ].join(' '),
      tombol: 'Keluar',
    );
    if (!setuju || !context.mounted) return;
    await jalankanAksi(
      context,
      () => ref.read(kosProvider.notifier).keluarkanPenghuni(id),
      berhasil: '${p.nama} sudah keluar dari kos.',
    );
  }

  Future<void> _hapus(BuildContext context, WidgetRef ref, Penghuni p) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus ${p.nama}?',
      pesan: 'Data penghuni dihapus. Riwayat tagihannya tetap tersimpan.',
      tombol: 'Hapus',
    );
    if (!setuju || !context.mounted) return;
    final berhasil = await jalankanAksi(
      context,
      () => ref.read(kosProvider.notifier).hapusPenghuni(id),
      berhasil: '${p.nama} dihapus.',
    );
    if (berhasil && context.mounted) context.pop();
  }
}
