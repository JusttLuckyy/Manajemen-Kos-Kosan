import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/kamar.dart';
import '../models/meteran.dart';
import '../models/periode.dart';
import '../providers/kos_provider.dart';
import '../services/aturan_kos.dart';
import '../utils/format.dart';
import '../utils/tema.dart';
import '../widgets/aksi.dart';
import '../widgets/angka_meteran.dart';
import '../widgets/gantungan_kunci.dart';
import '../widgets/kartu.dart';
import '../widgets/layar.dart';
import '../widgets/tampilan_data.dart';

class KamarDetailScreen extends ConsumerWidget {
  const KamarDetailScreen({super.key, required this.id, this.tandaKunci});

  final int id;

  /// Tanda kunci di layar asal, supaya kuncinya terbang ke sini.
  final String? tandaKunci;

  static const _judul = 'Detail kamar';

  @override
  Widget build(BuildContext context, WidgetRef ref) => TampilanData(
    judul: _judul,
    builder: (context, data) {
      final kamar = data.cariKamar(id);
      return kamar == null
          ? const Layar(judul: _judul, isi: [])
          : _isi(context, ref, data, kamar);
    },
  );

  Widget _isi(BuildContext context, WidgetRef ref, DataKos data, Kamar kamar) {
    final penghuni = data.penghuniDi(id);
    final riwayat = data.meteranKamar(id);
    final bulanIni = Periode.dari(ref.watch(hariIniProvider)());
    final sudahDicatat = riwayat.firstOrNull?.periode == bulanIni;

    return Layar(
      judul: _judul,
      menumpang: true,
      aksi: [
        IconButton(
          tooltip: 'Ubah kamar',
          onPressed: () => context.push('/kamar/$id/ubah'),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Hapus kamar',
          onPressed: () => _hapus(context, ref, kamar),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
      kepala: Row(
        spacing: 16,
        children: [
          KunciTerbang(
            tanda: tandaKunci,
            kunci: GantunganKunci(
              kamar.nomor,
              kosong: penghuni == null,
              besar: true,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rupiah(kamar.hargaSewa),
                  style: context.teks.titleLarge!.copyWith(color: Colors.white),
                ),
                Text(
                  'per bulan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.warna.teksKecilKepala,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bawah: [
        FilledButton.icon(
          onPressed: sudahDicatat
              ? null
              : () => context.push('/kamar/$id/meteran'),
          icon: const Icon(Icons.bolt),
          label: Text(
            sudahDicatat ? 'Meteran bulan ini sudah dicatat' : 'Catat meteran',
            style: sudahDicatat ? const TextStyle(fontSize: 16) : null,
          ),
        ),
      ],
      isi: [
        Kartu(
          anak: [
            if (penghuni == null)
              Baris(
                depan: const Icon(Icons.person_add_alt),
                judul: 'Kamar kosong',
                keterangan: 'Tambah penghuni untuk kamar ini',
                saatDitekan: () => context.push('/penghuni/tambah?kamar=$id'),
              )
            else
              Baris(
                depan: const Icon(Icons.person_outline),
                judul: penghuni.nama,
                keterangan: 'Masuk ${tanggalPanjang(penghuni.tanggalMasuk)}',
                saatDitekan: () => context.push('/penghuni/${penghuni.id}'),
              ),
          ],
        ),
        if (riwayat.isEmpty)
          const TampilanPesan(
            ikon: Icons.bolt_outlined,
            judul: 'Belum ada catatan meteran',
            pesan: 'Catat meteran setiap bulan untuk menghitung listrik.',
          )
        else ...[
          const JudulBagian('Meteran terakhir'),
          Kartu(
            jarak: const EdgeInsets.all(16),
            anak: [
              AngkaMeteran(riwayat.first.akhir),
              const SizedBox(height: 10),
              Text(
                'Dicatat untuk ${namaPeriode(riwayat.first.periode)}',
                style: context.teks.bodySmall,
              ),
            ],
          ),
          const JudulBagian('Riwayat meteran'),
          Kartu(
            anak: [
              for (final (i, m) in riwayat.indexed)
                Baris(
                  judul: namaPeriode(m.periode),
                  keterangan: '${angka(m.awal)} ke ${angka(m.akhir)}',
                  belakang: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${angka(m.pemakaian)} kWh',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            rupiah(
                              AturanKos.biayaListrik(
                                awal: m.awal,
                                akhir: m.akhir,
                              ),
                            ),
                            style: context.teks.bodySmall,
                          ),
                        ],
                      ),
                      if (i == 0) _menuMeteran(context, ref, m),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// Hanya catatan terakhir yang punya menu, sesuai aturan di repository.
  Widget _menuMeteran(BuildContext context, WidgetRef ref, Meteran meteran) =>
      PopupMenuButton<VoidCallback>(
        tooltip: 'Menu catatan terakhir',
        onSelected: (aksi) => aksi(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: () => context.push('/kamar/$id/meteran?ubah'),
            child: const Text('Ubah catatan'),
          ),
          PopupMenuItem(
            value: () => _hapusMeteran(context, ref, meteran),
            child: const Text('Hapus catatan'),
          ),
        ],
      );

  Future<void> _hapusMeteran(
    BuildContext context,
    WidgetRef ref,
    Meteran meteran,
  ) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus catatan meteran?',
      pesan:
          'Catatan ${namaPeriode(meteran.periode)} dan tagihannya akan '
          'dihapus.',
      tombol: 'Hapus',
    );
    if (!setuju || !context.mounted) return;
    await jalankanAksi(
      context,
      () => ref.read(kosProvider.notifier).hapusMeteran(meteran),
      berhasil: 'Catatan meteran dihapus.',
    );
  }

  Future<void> _hapus(BuildContext context, WidgetRef ref, Kamar kamar) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Hapus kamar ${kamar.nomor}?',
      pesan:
          'Catatan meteran kamar ini ikut terhapus. Riwayat tagihan tetap '
          'tersimpan.',
      tombol: 'Hapus',
    );
    if (!setuju || !context.mounted) return;
    final berhasil = await jalankanAksi(
      context,
      () => ref.read(kosProvider.notifier).hapusKamar(id),
      berhasil: 'Kamar ${kamar.nomor} dihapus.',
    );
    if (berhasil && context.mounted) context.pop();
  }
}
