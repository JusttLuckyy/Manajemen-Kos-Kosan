import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../utils/format.dart';
import '../widgets/kartu.dart';
import '../widgets/layar.dart';
import '../widgets/pilihan_saring.dart';
import '../widgets/tampilan_data.dart';

enum _Saring { semua, kosong, terisi }

class KamarScreen extends StatefulWidget {
  const KamarScreen({super.key});

  @override
  State<KamarScreen> createState() => _KamarScreenState();
}

class _KamarScreenState extends State<KamarScreen> {
  var _saring = _Saring.semua;

  /// True menampilkan daftar satu kolom, false papan dua kolom.
  var _daftar = false;

  @override
  Widget build(BuildContext context) =>
      TampilanData(judul: 'Kamar', builder: _isi);

  Widget _isi(BuildContext context, DataKos data) {
    final kamar = switch (_saring) {
      _Saring.semua => data.kamar,
      _Saring.kosong => data.kamarKosong,
      _Saring.terisi => data.kamarTerisi,
    };
    return Layar(
      judul: 'Kamar',
      aksi: [
        if (data.kamar.isNotEmpty)
          IconButton(
            tooltip: _daftar ? 'Tampilkan papan' : 'Tampilkan daftar',
            onPressed: () => setState(() => _daftar = !_daftar),
            icon: AnimatedSwitcher(
              duration: PapanKunci.lama,
              child: Icon(
                _daftar ? Icons.grid_view_outlined : Icons.view_list_outlined,
                key: ValueKey(_daftar),
              ),
            ),
          ),
      ],
      tombolMelayang: FloatingActionButton.extended(
        onPressed: () => context.push('/kamar/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah kamar'),
      ),
      isi: [
        if (data.kamar.isEmpty)
          const TampilanPesan(
            ikon: Icons.key_outlined,
            judul: 'Belum ada kamar',
            pesan: 'Tekan Tambah kamar untuk mulai mengisi.',
          )
        else ...[
          PilihanSaring(
            pilihan: {
              _Saring.semua: 'Semua ${data.kamar.length}',
              _Saring.kosong: 'Kosong ${data.kamarKosong.length}',
              _Saring.terisi: 'Terisi ${data.kamarTerisi.length}',
            },
            terpilih: _saring,
            saatDipilih: (pilihan) => setState(() => _saring = pilihan),
          ),
          const SizedBox(height: 12),
          if (kamar.isEmpty)
            TampilanPesan(
              ikon: Icons.key_outlined,
              judul: _saring == _Saring.kosong
                  ? 'Tidak ada kamar kosong'
                  : 'Tidak ada kamar terisi',
              pesan: 'Pilih Semua untuk melihat seluruh kamar.',
            )
          else
            PapanKunci(
              daftar: _daftar,
              kartu: [
                for (final k in kamar)
                  KartuKunci(
                    nomor: k.nomor,
                    judul: data.penghuniDi(k.id)?.nama ?? 'Kosong',
                    keterangan: '${rupiah(k.hargaSewa)} per bulan',
                    kosong: !data.terisi(k),
                    tandaKunci: 'kamar-${k.id}',
                    alamat: '/kamar/${k.id}?kunci=kamar-${k.id}',
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
