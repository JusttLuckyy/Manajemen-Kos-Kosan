import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

// Gerakan yang dipakai di banyak layar. Jika animasi dimatikan di pengaturan
// HP, Flutter mempercepat semuanya sampai hampir tidak terlihat.

/// Memudar masuk sambil naik sedikit, sekali saat pertama tampil.
/// [urutan] membuat beberapa widget muncul bergantian.
class Muncul extends StatefulWidget {
  const Muncul({super.key, this.urutan = 0, required this.child});

  final int urutan;
  final Widget child;

  @override
  State<Muncul> createState() => _MunculState();
}

class _MunculState extends State<Muncul> with SingleTickerProviderStateMixin {
  static const _lama = 320;

  /// Urutan dibatasi supaya daftar panjang tidak lama ditunggu.
  late final int _jeda = min(widget.urutan, 6) * 50;
  late final _waktu = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _jeda + _lama),
  )..forward();
  late final _gerak = CurvedAnimation(
    parent: _waktu,
    curve: Interval(_jeda / (_jeda + _lama), 1, curve: Curves.easeOutCubic),
  );

  @override
  void dispose() {
    _gerak.dispose();
    _waktu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _gerak,
    child: AnimatedBuilder(
      animation: _gerak,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, 18 * (1 - _gerak.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Bergeser dari tempat lama ke tempat baru saat susunan daftar berubah.
/// Semua widget dalam satu susunan harus berukuran sama, karena jaraknya
/// dihitung dalam kelipatan ukuran widget.
class Bergeser extends StatefulWidget {
  const Bergeser({
    super.key,
    this.kolom = 0,
    required this.baris,
    required this.child,
  });

  static const lama = Duration(milliseconds: 350);
  static const lengkung = Curves.easeInOutCubic;

  final int kolom;
  final int baris;
  final Widget child;

  @override
  State<Bergeser> createState() => _BergeserState();
}

class _BergeserState extends State<Bergeser>
    with SingleTickerProviderStateMixin {
  late final _waktu = AnimationController(
    vsync: this,
    duration: Bergeser.lama,
    value: 1,
  );

  /// Jarak dari tempat baru ke titik mulai gerakan.
  var _asal = Offset.zero;

  Offset get _jarak => _asal * (1 - Bergeser.lengkung.transform(_waktu.value));

  @override
  void didUpdateWidget(Bergeser lama) {
    super.didUpdateWidget(lama);
    final pindah = Offset(
      (lama.kolom - widget.kolom).toDouble(),
      (lama.baris - widget.baris).toDouble(),
    );
    if (pindah == Offset.zero) return;
    _asal = _jarak + pindah;
    _waktu.forward(from: 0);
  }

  @override
  void dispose() {
    _waktu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _waktu,
    builder: (_, child) =>
        FractionalTranslation(translation: _jarak, child: child),
    child: widget.child,
  );
}

/// Bergoyang ke kiri dan kanan saat isiannya ditolak oleh [periksaIsian].
class Bergoyang extends StatefulWidget {
  const Bergoyang({super.key, required this.child});

  final Widget child;

  @override
  State<Bergoyang> createState() => _BergoyangState();
}

class _BergoyangState extends State<Bergoyang>
    with SingleTickerProviderStateMixin {
  late final _waktu = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  void goyang() => _waktu.forward(from: 0);

  @override
  void dispose() {
    _waktu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _waktu,
    builder: (_, child) => Transform.translate(
      // Tiga kali bolak-balik, makin lama makin pelan.
      offset: Offset(sin(_waktu.value * 6 * pi) * 9 * (1 - _waktu.value), 0),
      child: child,
    ),
    child: widget.child,
  );
}

/// Memeriksa semua isian form. Yang salah bergoyang dan HP bergetar.
/// Mengembalikan true jika semuanya benar.
bool periksaIsian(GlobalKey<FormState> form) {
  final ditolak = form.currentState!.validateGranularly();
  for (final kolom in ditolak) {
    kolom.context.findAncestorStateOfType<_BergoyangState>()?.goyang();
  }
  if (ditolak.isNotEmpty) HapticFeedback.heavyImpact();
  return ditolak.isEmpty;
}
