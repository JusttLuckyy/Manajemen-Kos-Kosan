import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/data_kos.dart';
import '../models/kamar.dart';
import '../providers/kos_provider.dart';
import '../services/validasi.dart';
import '../utils/format.dart';
import '../widgets/aksi.dart';
import '../widgets/gerak.dart';
import '../widgets/kolom_isian.dart';
import '../widgets/layar.dart';
import '../widgets/tampilan_data.dart';

/// Form tambah kamar. Jika [id] diisi, menjadi form ubah kamar.
class KamarFormScreen extends ConsumerStatefulWidget {
  const KamarFormScreen({super.key, this.id});

  final int? id;

  @override
  ConsumerState<KamarFormScreen> createState() => _KamarFormScreenState();
}

class _KamarFormScreenState extends ConsumerState<KamarFormScreen> {
  final _form = GlobalKey<FormState>();
  final _nomor = TextEditingController();
  final _harga = TextEditingController();
  var _menyimpan = false;

  String get _judul => widget.id == null ? 'Tambah kamar' : 'Ubah kamar';

  @override
  void initState() {
    super.initState();
    final kamar = ref.read(kosProvider).value?.cariKamar(widget.id);
    if (kamar != null) {
      _nomor.text = kamar.nomor;
      _harga.text = angka(kamar.hargaSewa);
    }
  }

  @override
  void dispose() {
    _nomor.dispose();
    _harga.dispose();
    super.dispose();
  }

  String? _periksaNomor(String? isi, DataKos data) {
    final kosong = Validasi.wajib(isi, 'Nomor kamar');
    if (kosong != null) return kosong;
    final nomor = isi!.trim().toUpperCase();
    final kembar = data.kamar.any(
      (k) => k.nomor.toUpperCase() == nomor && k.id != widget.id,
    );
    return kembar ? 'Nomor $nomor sudah dipakai kamar lain.' : null;
  }

  Future<void> _simpan() async {
    if (!periksaIsian(_form)) return;
    setState(() => _menyimpan = true);
    final berhasil = await jalankanAksi(
      context,
      () => ref
          .read(kosProvider.notifier)
          .simpanKamar(
            Kamar(
              id: widget.id,
              nomor: _nomor.text.trim().toUpperCase(),
              hargaSewa: Validasi.angka(_harga.text)!,
            ),
          ),
      berhasil: 'Kamar disimpan.',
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
            child: const Text('Simpan kamar'),
          ),
        ],
        isi: [
          KolomTeks(
            label: 'Nomor kamar',
            controller: _nomor,
            kapital: TextCapitalization.characters,
            validator: (isi) => _periksaNomor(isi, data),
          ),
          KolomTeks(
            label: 'Harga sewa per bulan',
            controller: _harga,
            angkaRibuan: true,
            awalan: 'Rp',
            bantuan: widget.id == null
                ? null
                : 'Tagihan yang sudah dibuat tidak ikut berubah.',
            validator: Validasi.hargaSewa,
          ),
          if (widget.id == null)
            Text(
              'Status kamar mengikuti data penghuni. Kamar baru otomatis '
              'kosong.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    ),
  );
}
