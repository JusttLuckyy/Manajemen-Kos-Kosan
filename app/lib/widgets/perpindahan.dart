import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/tema.dart';
import 'logo_splash.dart';

// Cara layar berganti. Dipakai oleh daftar alamat di app.dart.

const _lengkung = Curves.easeInOutCubicEmphasized;

/// Membuka layar detail dari widget yang ditekan. Letak widgetnya ikut dikirim
/// supaya [halamanMembesar] tahu dari mana mulai membesar.
void bukaDetail(BuildContext context, String alamat) {
  final kotak = context.findRenderObject()! as RenderBox;
  context.push(alamat, extra: kotak.localToGlobal(Offset.zero) & kotak.size);
}

/// Kartu yang ditekan membesar sampai menjadi layar penuh.
Page<void> halamanMembesar(GoRouterState s, Widget layar) {
  final asal = s.extra;
  if (asal is! Rect) return MaterialPage(key: s.pageKey, child: layar);
  return CustomTransitionPage(
    key: s.pageKey,
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (context, gerak, _, child) {
      final penuh = Offset.zero & MediaQuery.sizeOf(context);
      return AnimatedBuilder(
        animation: gerak,
        child: child,
        builder: (context, child) {
          final v = _lengkung.transform(gerak.value);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: Rect.lerp(asal, penuh, v)!,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16 * (1 - v)),
                  // Isi layar tetap seukuran layar penuh, hanya terpotong.
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: penuh.width,
                    maxWidth: penuh.width,
                    minHeight: penuh.height,
                    maxHeight: penuh.height,
                    child: Opacity(
                      opacity: const Interval(0, 0.3).transform(v),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
    child: layar,
  );
}

/// Form naik dari bawah, layar di belakangnya meredup.
Page<void> halamanNaik(GoRouterState s, Widget layar) => CustomTransitionPage(
  key: s.pageKey,
  transitionDuration: const Duration(milliseconds: 420),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  barrierColor: Colors.black45,
  transitionsBuilder: (_, gerak, _, child) => AnimatedBuilder(
    animation: gerak,
    child: child,
    builder: (_, child) {
      final v = _lengkung.transform(gerak.value);
      return FractionalTranslation(
        translation: Offset(0, 1 - v),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28 * (1 - v)),
          ),
          child: child,
        ),
      );
    },
  ),
  child: layar,
);

/// Dari splash ke Beranda: layar biru menyusut ke atas menjadi kepala Beranda
/// sambil logonya memudar.
Page<void> halamanDariSplash(GoRouterState s, Widget layar) =>
    CustomTransitionPage(
      key: s.pageKey,
      transitionDuration: const Duration(milliseconds: 800),
      transitionsBuilder: (context, gerak, _, child) => AnimatedBuilder(
        animation: gerak,
        child: child,
        builder: (context, child) {
          final v = gerak.value;
          return Stack(
            fit: StackFit.expand,
            children: [
              // Animasi di Beranda baru dimulai setelah mulai terlihat.
              TickerMode(enabled: v > 0.45, child: child!),
              if (v < 1) _Tirai(v),
            ],
          );
        },
      ),
      child: layar,
    );

class _Tirai extends StatelessWidget {
  const _Tirai(this.gerak);

  final double gerak;

  @override
  Widget build(BuildContext context) {
    final layar = MediaQuery.sizeOf(context);
    final batasAtas = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final naik = const Interval(
      0.1,
      0.85,
      curve: Curves.easeInOutCubic,
    ).transform(gerak);
    final logo = const Interval(
      0,
      0.45,
      curve: Curves.easeOut,
    ).transform(gerak);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.topCenter,
          child: Opacity(
            opacity: 1 - const Interval(0.7, 1).transform(gerak),
            child: Container(
              height: lerpDouble(layar.height, batasAtas, naik),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Color.lerp(warnaSplash, context.warna.kepala, naik),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28 * naik),
                ),
              ),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: layar.height,
                minHeight: layar.height,
                child: Transform.translate(
                  offset: Offset(0, -90 * logo),
                  child: Opacity(opacity: 1 - logo, child: const LogoSplash()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wadah empat tab utama. Tab baru bergeser masuk dari sisi yang sesuai
/// urutannya, dan setiap tab tetap menyimpan keadaannya.
class GeserTab extends StatefulWidget {
  const GeserTab({super.key, required this.aktif, required this.children});

  final int aktif;
  final List<Widget> children;

  @override
  State<GeserTab> createState() => _GeserTabState();
}

class _GeserTabState extends State<GeserTab>
    with SingleTickerProviderStateMixin {
  late final _waktu = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: 1,
  );
  late int _sebelumnya = widget.aktif;

  @override
  void didUpdateWidget(GeserTab lama) {
    super.didUpdateWidget(lama);
    if (lama.aktif == widget.aktif) return;
    _sebelumnya = lama.aktif;
    _waktu.forward(from: 0);
  }

  @override
  void dispose() {
    _waktu.dispose();
    super.dispose();
  }

  /// Letak tab dalam kelipatan lebar layar, null jika tidak terlihat.
  double? _letak(int i) {
    final v = _lengkung.transform(_waktu.value);
    final arah = widget.aktif > _sebelumnya ? 1 : -1;
    if (i == widget.aktif) return arah * (1 - v);
    if (i == _sebelumnya && v < 1) return -arah * v;
    return null;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _waktu,
    builder: (_, _) => Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, tab) in widget.children.indexed)
          Offstage(
            offstage: _letak(i) == null,
            child: TickerMode(
              enabled: i == widget.aktif,
              child: FractionalTranslation(
                translation: Offset(_letak(i) ?? 0, 0),
                child: tab,
              ),
            ),
          ),
      ],
    ),
  );
}
