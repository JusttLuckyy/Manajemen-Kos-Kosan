import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';

/// Nomor kamar berbentuk gantungan kunci. Kuning berarti kamar kosong.
class GantunganKunci extends StatelessWidget {
  const GantunganKunci(
    this.nomor, {
    super.key,
    this.kosong = false,
    this.besar = false,
  });

  final String nomor;
  final bool kosong;

  /// Versi besar berwarna putih, dipakai di kepala layar detail kamar.
  final bool besar;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final (latar, tulisan, lubang) = switch ((besar, kosong)) {
      (true, _) => (Colors.white, const Color(0xFF0A2A52), warna.kepala),
      (_, true) => (warna.kosong, const Color(0xFF332400), Colors.white),
      _ => (warna.kunci, Colors.white, Colors.white),
    };
    final tinggi = besar ? 68.0 : 40.0;
    final ukuranLubang = besar ? 14.0 : 9.0;

    return Container(
      width: besar ? 112 : 64,
      height: tinggi,
      padding: EdgeInsets.only(left: besar ? 12 : 6, right: besar ? 14 : 8),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(besar ? 12 : 8),
          right: Radius.circular(tinggi / 2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                nomor,
                style: TextStyle(
                  color: tulisan,
                  fontSize: besar ? 28 : 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: besar ? 8 : 4),
          Container(
            width: ukuranLubang,
            height: ukuranLubang,
            decoration: BoxDecoration(color: lubang, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}
