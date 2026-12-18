import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'gerak.dart';

/// Kerangka semua layar: kepala biru melengkung, isi yang bisa digulir, dan
/// tombol utama di bawah. Isinya muncul bergantian saat layar dibuka.
class Layar extends StatefulWidget {
  const Layar({
    super.key,
    required this.judul,
    required this.isi,
    this.aksi = const [],
    this.kepala,
    this.ringkasan,
    this.menumpang = false,
    this.bawah = const [],
    this.tombolMelayang,
  });

  final String judul;
  final List<Widget> isi;
  final List<Widget> aksi;

  /// Isi tambahan di dalam kepala biru, misalnya total tagihan.
  final Widget? kepala;

  /// Versi kecil dari [kepala]. Muncul di samping judul setelah kepalanya
  /// tergulir ke atas.
  final Widget? ringkasan;

  /// Jika true, kartu pertama menumpang di atas tepi bawah kepala.
  final bool menumpang;
  final List<Widget> bawah;
  final Widget? tombolMelayang;

  @override
  State<Layar> createState() => _LayarState();
}

class _LayarState extends State<Layar> {
  static const double _tumpang = 34;

  final _gulir = ScrollController();

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final ikonGelap = warna.teksKecilKepala.computeLuminance() < 0.5;

    return Scaffold(
      floatingActionButton: widget.tombolMelayang,
      bottomNavigationBar: widget.bawah.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: widget.bawah,
              ),
            ),
      body: CustomScrollView(
        controller: _gulir,
        slivers: [
          AnimatedBuilder(
            animation: _gulir,
            builder: (context, _) {
              final jarak = _gulir.hasClients ? max(0.0, _gulir.offset) : 0.0;
              return SliverAppBar(
                pinned: true,
                title: Text(widget.judul),
                actions: [
                  if (widget.ringkasan case final ringkasan?)
                    _Ringkasan(
                      terlihat: ((jarak - 36) / 36).clamp(0, 1),
                      child: ringkasan,
                    ),
                  ...widget.aksi,
                ],
                titleTextStyle: context.teks.titleLarge!.copyWith(
                  color: Colors.white,
                ),
                // Sudutnya membulat sambil kepala menyusut ke balik judul.
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(min(jarak, 20)),
                  ),
                ),
                backgroundColor: warna.kepala,
                foregroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 0,
                systemOverlayStyle: ikonGelap
                    ? SystemUiOverlayStyle.dark
                    : SystemUiOverlayStyle.light,
              );
            },
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _bagianKepala(context),
                Transform.translate(
                  offset: Offset(0, widget.menumpang ? -_tumpang : 0),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      widget.menumpang ? 0 : 20,
                      16,
                      widget.tombolMelayang == null ? 24 : 96,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, bagian) in widget.isi.indexed)
                          Muncul(urutan: i, child: bagian),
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
      widget.kepala == null ? 0 : 8,
      16,
      (widget.kepala == null ? 20 : 22) + (widget.menumpang ? _tumpang : 0),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: widget.kepala ?? const SizedBox(width: double.infinity),
    ),
  );
}

/// Naik masuk ke samping judul mengikuti guliran, [terlihat] dari 0 sampai 1.
class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.terlihat, required this.child});

  final double terlihat;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: terlihat,
    child: Transform.translate(
      offset: Offset(0, 16 * (1 - terlihat)),
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          child: child,
        ),
      ),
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
