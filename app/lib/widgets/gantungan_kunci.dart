import 'dart:ui';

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
  Widget build(BuildContext context) =>
      _Gambar(nomor, kosong: kosong, besar: besar ? 1 : 0);
}

/// Gantungan kunci yang terbang dari kartu di daftar ke kepala layar detail.
/// [tanda] harus sama di kedua layar.
class KunciTerbang extends StatelessWidget {
  const KunciTerbang({super.key, required this.tanda, required this.kunci});

  final String? tanda;
  final GantunganKunci kunci;

  @override
  Widget build(BuildContext context) => tanda == null
      ? kunci
      : Hero(
          tag: tanda!,
          flightShuttleBuilder: (_, gerak, _, _, _) => Material(
            type: MaterialType.transparency,
            child: AnimatedBuilder(
              animation: gerak,
              builder: (_, _) => _Gambar(
                kunci.nomor,
                kosong: kunci.kosong,
                besar: gerak.value,
              ),
            ),
          ),
          child: kunci,
        );
}

/// [besar] 0 berarti ukuran daftar, 1 berarti ukuran kepala layar. Nilai di
/// antaranya dipakai selama kunci terbang.
class _Gambar extends StatelessWidget {
  const _Gambar(this.nomor, {required this.kosong, required this.besar});

  final String nomor;
  final bool kosong;
  final double besar;

  double _ukuran(double kecil, double besar) =>
      lerpDouble(kecil, besar, this.besar)!;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final latar = kosong ? warna.kosong : warna.kunci;
    final tulisan = kosong ? const Color(0xFF332400) : Colors.white;
    final tinggi = _ukuran(40, 68);
    final lubang = _ukuran(9, 14);

    return Container(
      width: _ukuran(64, 112),
      height: tinggi,
      padding: EdgeInsets.only(left: _ukuran(6, 12), right: _ukuran(8, 14)),
      decoration: BoxDecoration(
        color: Color.lerp(latar, Colors.white, besar),
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(_ukuran(8, 12)),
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
                  color: Color.lerp(tulisan, const Color(0xFF0A2A52), besar),
                  fontSize: _ukuran(16, 28),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: _ukuran(4, 8)),
          Container(
            width: lubang,
            height: lubang,
            decoration: BoxDecoration(
              color: Color.lerp(Colors.white, warna.kepala, besar),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
