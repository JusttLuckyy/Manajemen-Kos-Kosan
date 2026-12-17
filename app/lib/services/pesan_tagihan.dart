import '../models/tagihan.dart';
import '../utils/format.dart';
import 'validasi.dart';

/// Isi pesan WhatsApp untuk satu tagihan.
String pesanTagihan(Tagihan t, DateTime hariIni) {
  final denda = t.dendaPada(hariIni);
  return [
    'Halo ${t.namaPenghuni}, berikut tagihan kos kamar ${t.nomorKamar} '
        'untuk ${namaPeriode(t.periode)}:',
    '',
    'Sewa: ${rupiah(t.sewa)}',
    'Listrik (${angka(t.pemakaian)} kWh): ${rupiah(t.biayaListrik)}',
    if (denda > 0) 'Denda ${t.hariTerlambat(hariIni)} hari: ${rupiah(denda)}',
    'Total: ${rupiah(t.totalPada(hariIni))}',
    '',
    if (t.lunas)
      'Sudah lunas pada ${tanggalPanjang(t.tanggalBayar!)}. Terima kasih.'
    else
      'Jatuh tempo ${tanggalPanjang(t.jatuhTempo)}. Terima kasih.',
  ].join('\n');
}

/// Alamat WhatsApp berisi pesan tagihan, atau null jika nomornya tidak valid.
Uri? tautanWhatsApp(Tagihan t, String noHp, DateTime hariIni) {
  final nomor = Validasi.nomorInternasional(noHp);
  if (nomor == null) return null;
  final teks = Uri.encodeComponent(pesanTagihan(t, hariIni));
  return Uri.parse('https://wa.me/$nomor?text=$teks');
}
