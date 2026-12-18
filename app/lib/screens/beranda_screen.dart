import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/periode.dart';
import '../providers/kos_provider.dart';
import '../utils/format.dart';
import '../utils/tema.dart';
import '../widgets/aksi.dart';
import '../widgets/baris_tagihan.dart';
import '../widgets/gantungan_kunci.dart';
import '../widgets/kartu.dart';
import '../widgets/layar.dart';
import '../widgets/pemasukan.dart';
import '../widgets/tampilan_data.dart';
import '../widgets/uang_bergerak.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  static const _judul = 'Kos hari ini';

  @override
  Widget build(BuildContext context, WidgetRef ref) => TampilanData(
    judul: _judul,
    builder: (context, data) => data.kamar.isEmpty
        ? _kosong(context, ref)
        : _isi(context, data, ref.watch(hariIniProvider)()),
  );

  Widget _kosong(BuildContext context, WidgetRef ref) => Layar(
    judul: _judul,
    isi: [
      TampilanPesan(
        ikon: Icons.key_outlined,
        judul: 'Belum ada kamar',
        pesan: 'Tambahkan kamar pertama, lalu masukkan penghuninya.',
        tombol: Column(
          spacing: 10,
          children: [
            FilledButton(
              onPressed: () => context.push('/kamar/tambah'),
              child: const Text('Tambah kamar'),
            ),
            TextButton(
              onPressed: () => jalankanAksi(
                context,
                ref.read(kosProvider.notifier).isiContoh,
                berhasil: 'Data contoh sudah diisi.',
              ),
              child: const Text('Isi dengan data contoh'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _isi(BuildContext context, DataKos data, DateTime hariIni) {
    final bulanIni = Periode.dari(hariIni);
    final belumBayar = data.belumBayar;
    final jumlahOrang = belumBayar.map((t) => t.penghuniId).toSet().length;
    final jumlahTelat = belumBayar
        .where((t) => t.hariTerlambat(hariIni) > 0)
        .map((t) => t.penghuniId)
        .toSet()
        .length;
    final kosong = data.kamarKosong;
    final belumDicatat = data.belumDicatat(bulanIni);
    final gayaKecil = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: context.warna.teksKecilKepala,
    );

    return Layar(
      judul: _judul,
      menumpang: true,
      ringkasan: Text(rupiah(data.totalBelumBayar(hariIni))),
      kepala: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text('Belum dibayar, termasuk denda', style: gayaKecil),
          FittedBox(
            child: UangBergerak(
              data.totalBelumBayar(hariIni),
              dari: 0,
              gaya: context.teks.displaySmall!.copyWith(color: Colors.white),
            ),
          ),
          Text('$jumlahOrang penghuni belum bayar.', style: gayaKecil),
        ],
      ),
      isi: [
        KartuPemasukan(
          masuk: data.uangMasuk(bulanIni),
          belum: data.totalBelumBayar(hariIni),
          bagian: data.bagianMasuk(hariIni),
        ),
        const SizedBox(height: 12),
        BarisAngka({
          'Kamar terisi': data.kamarTerisi.length,
          'Kamar kosong': kosong.length,
          'Telat bayar': jumlahTelat,
        }),
        const SizedBox(height: 22),
        if (belumBayar.isEmpty)
          const Text('Semua tagihan sudah lunas.')
        else ...[
          const JudulBagian('Belum bayar', atas: 0),
          Kartu(
            anak: [
              for (final t in belumBayar)
                BarisTagihan(
                  t,
                  key: ValueKey(t.id),
                  hariIni: hariIni,
                  denganPeriode: true,
                ),
            ],
          ),
        ],
        const JudulBagian('Kamar kosong'),
        if (kosong.isEmpty)
          const Text('Semua kamar sedang terisi.')
        else
          PapanKunci(
            kartu: [
              for (final k in kosong)
                KartuKunci(
                  nomor: k.nomor,
                  judul: rupiah(k.hargaSewa),
                  keterangan: 'per bulan',
                  kosong: true,
                  tandaKunci: 'beranda-${k.id}',
                  alamat: '/kamar/${k.id}?kunci=beranda-${k.id}',
                ),
            ],
          ),
        if (belumDicatat.isNotEmpty) ...[
          const JudulBagian('Meteran belum dicatat'),
          Kartu(
            anak: [
              for (final k in belumDicatat)
                Baris(
                  key: ValueKey(k.id),
                  depan: GantunganKunci(k.nomor),
                  judul: data.penghuniDi(k.id)!.nama,
                  keterangan: namaPeriode(bulanIni),
                  belakang: Text(
                    'Catat',
                    style: TextStyle(
                      color: context.warna.tautan,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  saatDitekan: () => context.push('/kamar/${k.id}/meteran'),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
