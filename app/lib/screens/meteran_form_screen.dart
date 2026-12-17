import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/meteran.dart';
import '../models/periode.dart';
import '../providers/kos_provider.dart';
import '../services/aturan_kos.dart';
import '../services/validasi.dart';
import '../utils/format.dart';
import '../utils/tema.dart';
import '../widgets/aksi.dart';
import '../widgets/angka_meteran.dart';
import '../widgets/gantungan_kunci.dart';
import '../widgets/kartu.dart';
import '../widgets/gerak.dart';
import '../widgets/kolom_isian.dart';
import '../widgets/layar.dart';
import '../widgets/pemilih_bulan.dart';
import '../widgets/tampilan_data.dart';

/// Form catat meteran bulanan. [ubahTerakhir] untuk memperbaiki catatan
/// terakhir.
class MeteranFormScreen extends ConsumerStatefulWidget {
  const MeteranFormScreen({
    super.key,
    required this.kamarId,
    this.ubahTerakhir = false,
  });

  final int kamarId;
  final bool ubahTerakhir;

  @override
  ConsumerState<MeteranFormScreen> createState() => _MeteranFormScreenState();
}

class _MeteranFormScreenState extends ConsumerState<MeteranFormScreen> {
  final _form = GlobalKey<FormState>();
  final _awal = TextEditingController();
  final _akhir = TextEditingController();
  var _menyimpan = false;

  late final Periode _bulanIni = Periode.dari(ref.read(hariIniProvider)());
  late Periode _periode;

  /// Catatan yang sedang diperbaiki, null jika membuat catatan baru.
  Meteran? _lama;

  /// Catatan bulan sebelumnya. Meteran akhirnya menjadi meteran awal.
  Meteran? _sebelumnya;

  String get _judul => _lama == null ? 'Catat meteran' : 'Ubah meteran';

  @override
  void initState() {
    super.initState();
    final riwayat =
        ref.read(kosProvider).value?.meteranKamar(widget.kamarId) ?? [];
    if (widget.ubahTerakhir && riwayat.isNotEmpty) {
      _lama = riwayat.first;
      _sebelumnya = riwayat.elementAtOrNull(1);
      _awal.text = angka(_lama!.awal);
      _akhir.text = angka(_lama!.akhir);
      _periode = _lama!.periode;
    } else {
      _sebelumnya = riwayat.firstOrNull;
      _periode = _sebelumnya?.periode.geser(1) ?? _bulanIni;
    }
  }

  @override
  void dispose() {
    _awal.dispose();
    _akhir.dispose();
    super.dispose();
  }

  int? get _angkaAwal => _sebelumnya?.akhir ?? Validasi.angka(_awal.text);

  String? _periksaAkhir(String? isi) {
    final kosong = Validasi.wajib(isi, 'Meteran akhir');
    if (kosong != null) return kosong;
    final awal = _angkaAwal;
    if (awal == null) return null;
    try {
      AturanKos.biayaListrik(awal: awal, akhir: Validasi.angka(isi)!);
      return null;
    } on PelanggaranAturan catch (e) {
      return e.pesan;
    }
  }

  Future<void> _simpan() async {
    if (!periksaIsian(_form)) return;
    setState(() => _menyimpan = true);
    final berhasil = await jalankanAksi(
      context,
      () => ref
          .read(kosProvider.notifier)
          .simpanMeteran(
            Meteran(
              id: _lama?.id,
              kamarId: widget.kamarId,
              periode: _periode,
              awal: _angkaAwal!,
              akhir: Validasi.angka(_akhir.text)!,
            ),
          ),
      berhasil: 'Meteran ${namaPeriode(_periode)} disimpan.',
    );
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (berhasil) context.pop();
  }

  @override
  Widget build(BuildContext context) =>
      TampilanData(judul: _judul, builder: _isi);

  Widget _isi(BuildContext context, DataKos data) {
    final kamar = data.cariKamar(widget.kamarId);
    if (kamar == null) return Layar(judul: _judul, isi: const []);
    final penghuni = data.penghuniDi(kamar.id);

    final ditagih =
        penghuni != null &&
        AturanKos.ditagih(
          tanggalMasuk: penghuni.tanggalMasuk,
          periode: _periode,
        );

    return Form(
      key: _form,
      child: Layar(
        judul: _judul,
        bawah: [
          FilledButton(
            onPressed: _menyimpan ? null : _simpan,
            child: Text(
              ditagih && _lama == null
                  ? 'Simpan dan buat tagihan'
                  : 'Simpan meteran',
            ),
          ),
        ],
        isi: [
          Row(
            spacing: 12,
            children: [
              GantunganKunci(kamar.nomor, kosong: penghuni == null),
              Expanded(
                child: Text(
                  penghuni?.nama ?? 'Kamar kosong',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PemilihBulan(
            periode: _periode,
            minimal: _lama?.periode ?? _sebelumnya?.periode.geser(1),
            maksimal: _lama?.periode ?? _bulanIni,
            saatBerubah: (p) => setState(() => _periode = p),
          ),
          const SizedBox(height: 18),
          if (_sebelumnya case final sebelumnya?)
            KolomBerlabel(
              label: 'Meteran awal',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  AngkaMeteran(sebelumnya.akhir),
                  Text(
                    'Dari meteran akhir ${namaPeriode(sebelumnya.periode)}',
                    style: context.teks.bodySmall,
                  ),
                ],
              ),
            )
          else
            KolomTeks(
              label: 'Meteran awal',
              controller: _awal,
              angkaRibuan: true,
              akhiran: 'kWh',
              bantuan: 'Angka di meteran saat pertama kali dicatat.',
              validator: (isi) => Validasi.wajib(isi, 'Meteran awal'),
              saatBerubah: (_) => setState(() {}),
            ),
          KolomTeks(
            label: 'Meteran akhir',
            controller: _akhir,
            angkaRibuan: true,
            akhiran: 'kWh',
            validator: _periksaAkhir,
            saatBerubah: (_) => setState(() {}),
          ),
          ?_rincian(sewa: ditagih ? kamar.hargaSewa : null),
        ],
      ),
    );
  }

  /// Hasil hitungan langsung. Tidak tampil selama angkanya belum benar.
  Widget? _rincian({required int? sewa}) {
    final awal = _angkaAwal;
    final akhir = Validasi.angka(_akhir.text);
    if (awal == null || akhir == null || akhir < awal) return null;
    final listrik = AturanKos.biayaListrik(awal: awal, akhir: akhir);
    final kwh = angka(akhir - awal);
    return Kartu(
      jarak: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      anak: [
        BarisRincian('Pemakaian', '$kwh kWh'),
        BarisRincian(
          'Listrik, $kwh x ${rupiah(AturanKos.tarifListrikPerKwh)}',
          rupiah(listrik),
        ),
        if (sewa != null) ...[
          BarisRincian('Sewa', rupiah(sewa)),
          BarisRincian(
            'Tagihan',
            rupiah(AturanKos.totalTagihan(sewa: sewa, biayaListrik: listrik)),
            total: true,
          ),
        ],
      ],
    );
  }
}
