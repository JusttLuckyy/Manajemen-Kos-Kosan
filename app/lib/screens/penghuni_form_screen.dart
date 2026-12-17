import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/penghuni.dart';
import '../providers/kos_provider.dart';
import '../services/aturan_kos.dart';
import '../services/validasi.dart';
import '../widgets/aksi.dart';
import '../widgets/gerak.dart';
import '../widgets/kolom_isian.dart';
import '../widgets/layar.dart';
import '../widgets/tampilan_data.dart';

/// Form tambah penghuni. Jika [id] diisi, menjadi form ubah penghuni.
/// [kamarId] mengisi pilihan kamar lebih dulu.
class PenghuniFormScreen extends ConsumerStatefulWidget {
  const PenghuniFormScreen({super.key, this.id, this.kamarId});

  final int? id;
  final int? kamarId;

  @override
  ConsumerState<PenghuniFormScreen> createState() => _PenghuniFormScreenState();
}

class _PenghuniFormScreenState extends ConsumerState<PenghuniFormScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _noHp = TextEditingController();
  var _menyimpan = false;

  late final DateTime _hariIni = DateUtils.dateOnly(
    ref.read(hariIniProvider)(),
  );
  late DateTime _tanggalMasuk = _hariIni;
  late int? _kamarId = widget.kamarId;

  /// Penghuni yang sudah keluar boleh disimpan tanpa kamar.
  var _sudahKeluar = false;

  String get _judul => widget.id == null ? 'Tambah penghuni' : 'Ubah penghuni';

  @override
  void initState() {
    super.initState();
    final p = ref.read(kosProvider).value?.cariPenghuni(widget.id);
    if (p != null) {
      _nama.text = p.nama;
      _noHp.text = p.noHp;
      _tanggalMasuk = p.tanggalMasuk;
      _kamarId = p.kamarId;
      _sudahKeluar = p.kamarId == null;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _noHp.dispose();
    super.dispose();
  }

  String? _periksaKamar(int? kamarId, DataKos data) {
    if (kamarId == null) return _sudahKeluar ? null : 'Pilih kamar.';
    final penempat = data.penghuniDi(kamarId);
    final bisa = AturanKos.kamarBisaDitempati(
      idPenghuniSaatIni: penempat?.id,
      idCalonPenghuni: widget.id,
    );
    return bisa
        ? null
        : 'Kamar ${data.cariKamar(kamarId)!.nomor} sedang ditempati '
              '${penempat!.nama}. Pilih kamar kosong.';
  }

  Future<void> _simpan() async {
    if (!periksaIsian(_form)) return;
    setState(() => _menyimpan = true);
    final berhasil = await jalankanAksi(
      context,
      () => ref
          .read(kosProvider.notifier)
          .simpanPenghuni(
            Penghuni(
              id: widget.id,
              nama: _nama.text.trim(),
              noHp: _noHp.text.replaceAll(RegExp(r'[^0-9+]'), ''),
              kamarId: _kamarId,
              tanggalMasuk: _tanggalMasuk,
            ),
          ),
      berhasil: 'Penghuni disimpan.',
    );
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (berhasil) context.pop();
  }

  @override
  Widget build(BuildContext context) => TampilanData(
    judul: _judul,
    builder: (context, data) => Form(
      key: _form,
      child: Layar(
        judul: _judul,
        bawah: [
          FilledButton(
            onPressed: _menyimpan ? null : _simpan,
            child: const Text('Simpan penghuni'),
          ),
        ],
        isi: [
          KolomTeks(
            label: 'Nama',
            controller: _nama,
            kapital: TextCapitalization.words,
            validator: Validasi.nama,
          ),
          KolomTeks(
            label: 'Nomor HP',
            controller: _noHp,
            keyboard: TextInputType.phone,
            bantuan: 'Dipakai untuk mengirim tagihan lewat WhatsApp.',
            validator: Validasi.nomorHp,
          ),
          KolomBerlabel(
            label: 'Kamar',
            child: DropdownButtonFormField<int>(
              initialValue: _kamarId,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              hint: Text(
                data.kamar.isEmpty
                    ? 'Belum ada kamar, tambahkan dulu'
                    : 'Pilih kamar kosong',
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (kamarId) => _periksaKamar(kamarId, data),
              items: [
                for (final k in data.kamar)
                  DropdownMenuItem(
                    value: k.id,
                    child: Text(
                      '${k.nomor}, ${data.terisi(k) ? 'terisi' : 'kosong'}',
                    ),
                  ),
              ],
              onChanged: (kamarId) => setState(() => _kamarId = kamarId),
            ),
          ),
          KolomTanggal(
            label: 'Tanggal masuk',
            tanggal: _tanggalMasuk,
            paling: (DateTime(2000), _hariIni),
            saatDipilih: (t) => setState(() => _tanggalMasuk = t),
          ),
        ],
      ),
    ),
  );
}
