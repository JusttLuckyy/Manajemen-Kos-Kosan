import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'gerak.dart';

/// Kerangka semua layar: kepala biru melengkung, isi yang bisa digulir, dan
/// tombol utama di bawah. Isinya muncul bergantian saat layar dibuka.
class Layar extends StatelessWidget {
  const Layar({
    super.key,
    required this.judul,
    required this.isi,
    this.aksi = const [],
    this.kepala,
    this.menumpang = false,
    this.bawah = const [],
    this.tombolMelayang,
  });

  final String judul;
  final List<Widget> isi;
  final List<Widget> aksi;

  /// Isi tambahan di dalam kepala biru, misalnya total tagihan.
  final Widget? kepala;

  /// Jika true, kartu pertama menumpang di atas tepi bawah kepala.
  final bool menumpang;
  final List<Widget> bawah;
  final Widget? tombolMelayang;

  static const double _tumpang = 34;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final ikonGelap = warna.teksKecilKepala.computeLuminance() < 0.5;

    return Scaffold(
      floatingActionButton: tombolMelayang,
      bottomNavigationBar: bawah.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: bawah,
              ),
            ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(judul),
            actions: aksi,
            titleTextStyle: context.teks.titleLarge!.copyWith(
              color: Colors.white,
            ),
            backgroundColor: warna.kepala,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            systemOverlayStyle: ikonGelap
                ? SystemUiOverlayStyle.dark
                : SystemUiOverlayStyle.light,
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _bagianKepala(context),
                Transform.translate(
                  offset: Offset(0, menumpang ? -_tumpang : 0),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      menumpang ? 0 : 20,
                      16,
                      tombolMelayang == null ? 24 : 96,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, widget) in isi.indexed)
                          Muncul(urutan: i, child: widget),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bagianKepala(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.warna.kepala,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    padding: EdgeInsets.fromLTRB(
      16,
      kepala == null ? 0 : 8,
      16,
      (kepala == null ? 20 : 22) + (menumpang ? _tumpang : 0),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: kepala ?? const SizedBox(width: double.infinity),
    ),
  );
}

/// Judul bagian di dalam layar.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key, this.atas = 22});

  final String teks;
  final double atas;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: atas, bottom: 10),
    child: Semantics(
      header: true,
      child: Text(teks, style: context.teks.titleMedium),
    ),
  );
}
