import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/periode.dart';
import '../providers/kos_provider.dart';
import '../utils/format.dart';
import '../widgets/baris_tagihan.dart';
import '../widgets/kartu.dart';
import '../widgets/layar.dart';
import '../widgets/pemilih_bulan.dart';
import '../widgets/pilihan_saring.dart';
import '../widgets/tampilan_data.dart';

enum _Saring { semua, belumBayar, lunas }

class TagihanScreen extends ConsumerStatefulWidget {
  const TagihanScreen({super.key});

  @override
  ConsumerState<TagihanScreen> createState() => _TagihanScreenState();
}

class _TagihanScreenState extends ConsumerState<TagihanScreen> {
  late final Periode _bulanIni = Periode.dari(ref.read(hariIniProvider)());
  late Periode _periode = _bulanIni;
  var _saring = _Saring.semua;

  @override
  Widget build(BuildContext context) =>
      TampilanData(judul: 'Tagihan', builder: _isi);

  Widget _isi(BuildContext context, DataKos data) {
    final semua = data.tagihanPeriode(_periode);
    final belumBayar = semua.where((t) => !t.lunas).toList();
    final lunas = semua.where((t) => t.lunas).toList();
    final tampil = switch (_saring) {
      _Saring.semua => semua,
      _Saring.belumBayar => belumBayar,
      _Saring.lunas => lunas,
    };

    return Layar(
      judul: 'Tagihan',
      menumpang: true,
      isi: [
        PemilihBulan(
          periode: _periode,
          maksimal: _bulanIni,
          saatBerubah: (p) => setState(() => _periode = p),
        ),
        const SizedBox(height: 10),
        PilihanSaring(
          pilihan: {
            _Saring.semua: 'Semua ${semua.length}',
            _Saring.belumBayar: 'Belum bayar ${belumBayar.length}',
            _Saring.lunas: 'Lunas ${lunas.length}',
          },
          terpilih: _saring,
          saatDipilih: (pilihan) => setState(() => _saring = pilihan),
        ),
        const SizedBox(height: 10),
        if (semua.isEmpty)
          TampilanPesan(
            ikon: Icons.receipt_long_outlined,
            judul: 'Belum ada tagihan',
            pesan:
                'Tagihan ${namaPeriode(_periode)} dibuat saat meteran kamar '
                'dicatat.',
          )
        else if (tampil.isEmpty)
          TampilanPesan(
            ikon: Icons.receipt_long_outlined,
            judul: _saring == _Saring.lunas
                ? 'Belum ada yang lunas'
                : 'Semua sudah lunas',
            pesan: 'Pilih Semua untuk melihat tagihan bulan ini.',
          )
        else
          Kartu(
            anak: [
              for (final t in tampil)
                BarisTagihan(
                  t,
                  key: ValueKey(t.id),
                  hariIni: ref.watch(hariIniProvider)(),
                ),
            ],
          ),
      ],
    );
  }
}
