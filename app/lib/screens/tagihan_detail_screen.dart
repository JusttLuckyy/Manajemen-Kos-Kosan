import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/data_kos.dart';
import '../models/tagihan.dart';
import '../providers/kos_provider.dart';
import '../services/pesan_tagihan.dart';
import '../utils/format.dart';
import '../widgets/aksi.dart';
import '../widgets/gantungan_kunci.dart';
import '../widgets/kartu.dart';
import '../widgets/kolom_isian.dart';
import '../widgets/label_status.dart';
import '../widgets/layar.dart';
import '../widgets/tampilan_data.dart';

class TagihanDetailScreen extends ConsumerStatefulWidget {
  const TagihanDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<TagihanDetailScreen> createState() =>
      _TagihanDetailScreenState();
}

class _TagihanDetailScreenState extends ConsumerState<TagihanDetailScreen> {
  static const _judul = 'Detail tagihan';

  late final DateTime _hariIni = DateUtils.dateOnly(
    ref.read(hariIniProvider)(),
  );
  late DateTime _tanggalBayar = _hariIni;
  var _menyimpan = false;

  /// Denda yang muncul setelah tanggal diganti dihitung naik dari nol.
  var _tanggalDiganti = false;

  Future<void> _bayar(Tagihan t) async {
    setState(() => _menyimpan = true);
    await jalankanAksi(
      context,
      () => ref.read(kosProvider.notifier).bayarTagihan(t.id!, _tanggalBayar),
      berhasil: 'Pembayaran ${t.namaPenghuni} dicatat.',
    );
    if (mounted) setState(() => _menyimpan = false);
  }

  Future<void> _batalkan(Tagihan t) async {
    final setuju = await konfirmasi(
      context,
      judul: 'Batalkan pembayaran?',
      pesan: 'Tagihan kembali menjadi belum bayar dan dendanya dihitung ulang.',
      tombol: 'Batalkan pembayaran',
    );
    if (!setuju || !mounted) return;
    await jalankanAksi(
      context,
      () => ref.read(kosProvider.notifier).batalkanPembayaran(t.id!),
      berhasil: 'Pembayaran dibatalkan.',
    );
  }

  Future<void> _kirimWhatsApp(Tagihan t, String noHp) async {
    final tautan = tautanWhatsApp(t, noHp, _hariIni);
    var terbuka = false;
    if (tautan != null) {
      try {
        terbuka = await launchUrl(tautan, mode: LaunchMode.externalApplication);
      } on Exception {
        terbuka = false;
      }
    }
    if (!terbuka && mounted) {
      tampilkanPesan(
        context,
        'WhatsApp tidak bisa dibuka. Periksa nomor HP penghuni.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => TampilanData(
    judul: _judul,
    builder: (context, data) {
      final tagihan = data.cariTagihan(widget.id);
      return tagihan == null
          ? const Layar(judul: _judul, isi: [])
          : _isi(data, tagihan);
    },
  );

  Widget _isi(DataKos data, Tagihan t) {
    final denda = t.dendaPada(_tanggalBayar);
    final total = t.totalPada(_tanggalBayar);
    final hari = t.hariTerlambat(_tanggalBayar);
    final noHp = data.cariPenghuni(t.penghuniId)?.noHp;
    final awalPeriode = t.periode.hariPertama;

    return Layar(
      judul: _judul,
      menumpang: true,
      bawah: [
        if (!t.lunas)
          FilledButton(
            onPressed: _menyimpan ? null : () => _bayar(t),
            child: FittedBox(child: Text('Catat pembayaran ${rupiah(total)}')),
          ),
        // Tidak tampil jika data penghuninya sudah dihapus.
        if (noHp != null)
          OutlinedButton.icon(
            onPressed: () => _kirimWhatsApp(t, noHp),
            icon: const Icon(Icons.chat_outlined),
            label: const Text('Kirim ke WhatsApp'),
          ),
        if (t.lunas)
          TextButton(
            onPressed: () => _batalkan(t),
            child: const Text('Batalkan pembayaran'),
          ),
      ],
      isi: [
        Kartu(
          anak: [
            Baris(
              depan: GantunganKunci(t.nomorKamar),
              judul: t.namaPenghuni,
              keterangan: namaPeriode(t.periode),
              belakang: LabelStatus(lunas: t.lunas),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Kartu(
          jarak: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          anak: [
            BarisRincian('Sewa kamar', rupiah(t.sewa)),
            BarisRincian(
              'Listrik',
              rupiah(t.biayaListrik),
              keterangan:
                  '${angka(t.meteranAwal)} ke ${angka(t.meteranAkhir)}, '
                  '${angka(t.pemakaian)} kWh',
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              alignment: Alignment.topCenter,
              child: denda > 0
                  ? BarisRincian.uang(
                      'Denda',
                      denda,
                      uangAwal: _tanggalDiganti ? 0 : null,
                      keterangan:
                          'Terlambat $hari hari dari '
                          '${tanggalPanjang(t.jatuhTempo)}',
                      bahaya: true,
                    )
                  : t.lunas
                  ? const SizedBox(width: double.infinity)
                  : BarisRincian('Jatuh tempo', tanggalPanjang(t.jatuhTempo)),
            ),
            BarisRincian.uang('Total', total, total: true),
          ],
        ),
        const SizedBox(height: 18),
        if (t.lunas)
          Text('Dibayar ${tanggalPanjang(t.tanggalBayar!)}.')
        else
          KolomTanggal(
            label: 'Tanggal bayar',
            tanggal: _tanggalBayar,
            paling: (
              awalPeriode.isAfter(_hariIni) ? _hariIni : awalPeriode,
              _hariIni,
            ),
            bantuan: 'Denda mengikuti tanggal ini.',
            saatDipilih: (tanggal) => setState(() {
              _tanggalBayar = tanggal;
              _tanggalDiganti = true;
            }),
          ),
      ],
    );
  }
}
