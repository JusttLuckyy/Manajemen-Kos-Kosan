import 'package:material_ui/material_ui.dart';

/// Warna khusus aplikasi yang tidak ada di ColorScheme.
/// Nilainya sama dengan design/tokens.css.
class WarnaKos extends ThemeExtension<WarnaKos> {
  const WarnaKos({
    required this.kepala,
    required this.teksKecilKepala,
    required this.kunci,
    required this.kosong,
    required this.latarKosong,
    required this.teksKosong,
    required this.tautan,
    required this.lunas,
    required this.latarLunas,
    required this.latarBahaya,
  });

  final Color kepala;

  /// Putih kurang terbaca untuk teks kecil di atas #008DFF, jadi memakai
  /// biru tua.
  final Color teksKecilKepala;
  final Color kunci;
  final Color kosong;
  final Color latarKosong;
  final Color teksKosong;
  final Color tautan;
  final Color lunas;
  final Color latarLunas;
  final Color latarBahaya;

  static const terang = WarnaKos(
    kepala: Color(0xFF008DFF),
    teksKecilKepala: Color(0xFF04203F),
    kunci: Color(0xFF0A2A52),
    kosong: Color(0xFFFFC72E),
    latarKosong: Color(0xFFFFF1C7),
    teksKosong: Color(0xFF6B5210),
    tautan: Color(0xFF0062B8),
    lunas: Color(0xFF12694A),
    latarLunas: Color(0xFFD9F3E6),
    latarBahaya: Color(0xFFFDE5E5),
  );

  static const gelap = WarnaKos(
    kepala: Color(0xFF0062B8),
    teksKecilKepala: Color(0xFFDCEEFF),
    kunci: Color(0xFF1C5C9C),
    kosong: Color(0xFFFFC72E),
    latarKosong: Color(0xFF453610),
    teksKosong: Color(0xFFEBD28A),
    tautan: Color(0xFF7CC3FF),
    lunas: Color(0xFF86DBB6),
    latarLunas: Color(0xFF153F2E),
    latarBahaya: Color(0xFF4D1B1E),
  );

  @override
  WarnaKos copyWith() => this;

  @override
  WarnaKos lerp(WarnaKos? lain, double t) => t < 0.5 ? this : lain ?? this;
}

/// Jalan pintas supaya widget cukup menulis `context.warna` dan `context.teks`.
extension TemaContext on BuildContext {
  WarnaKos get warna => Theme.of(this).extension<WarnaKos>()!;
  ColorScheme get skema => Theme.of(this).colorScheme;
  TextTheme get teks => Theme.of(this).textTheme;
}

ThemeData temaTerang() => _tema(
  WarnaKos.terang,
  const ColorScheme.light(
    primary: Color(0xFF008DFF),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD6ECFF),
    onPrimaryContainer: Color(0xFF0062B8),
    secondary: Color(0xFF0A2A52),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFD6ECFF),
    onSecondaryContainer: Color(0xFF0A2A52),
    surface: Colors.white,
    onSurface: Color(0xFF0A1F38),
    onSurfaceVariant: Color(0xFF50647A),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Colors.white,
    surfaceContainerHighest: Color(0xFFE8F1FA),
    outline: Color(0xFF7F93A8),
    outlineVariant: Color(0xFFD9E6F2),
    error: Color(0xFFC0262D),
  ),
  const Color(0xFFF3F9FF),
);

ThemeData temaGelap() => _tema(
  WarnaKos.gelap,
  const ColorScheme.dark(
    primary: Color(0xFF008DFF),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF12395F),
    onPrimaryContainer: Color(0xFF7CC3FF),
    secondary: Color(0xFF1C5C9C),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF12395F),
    onSecondaryContainer: Color(0xFFDCEEFF),
    surface: Color(0xFF10233A),
    onSurface: Color(0xFFE6F0FA),
    onSurfaceVariant: Color(0xFFA3B7CB),
    surfaceContainerLowest: Color(0xFF081524),
    surfaceContainerLow: Color(0xFF10233A),
    surfaceContainer: Color(0xFF10233A),
    surfaceContainerHigh: Color(0xFF152C47),
    surfaceContainerHighest: Color(0xFF1B3554),
    outline: Color(0xFF6E87A1),
    outlineVariant: Color(0xFF213A56),
    error: Color(0xFFFFB3B0),
  ),
  const Color(0xFF081524),
);

ThemeData _tema(WarnaKos warna, ColorScheme skema, Color latar) {
  const teksTombol = TextStyle(fontSize: 19, fontWeight: FontWeight.w700);
  final sudutTombol = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  OutlineInputBorder garis(Color c, [double lebar = 1.5]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: c, width: lebar),
  );

  final dasar = ThemeData(colorScheme: skema, scaffoldBackgroundColor: latar);
  return dasar.copyWith(
    extensions: [warna],
    // Isi layar baru tetap bergerak selama perpindahan layar. Bawaan Flutter
    // membekukannya menjadi gambar dulu.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(
          allowSnapshotting: false,
        ),
      },
    ),
    textTheme: _teks(dasar.textTheme, skema),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: teksTombol,
        iconSize: 24,
        shape: sudutTombol,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        foregroundColor: warna.tautan,
        side: BorderSide(color: warna.tautan, width: 1.5),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: sudutTombol,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: warna.tautan,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: skema.primary,
      foregroundColor: skema.onPrimary,
      extendedTextStyle: teksTombol,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: skema.surface,
      indicatorColor: skema.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? warna.tautan
              : skema.onSurfaceVariant,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: skema.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: garis(skema.outline),
      focusedBorder: garis(skema.primary, 2),
      errorBorder: garis(skema.error),
      focusedErrorBorder: garis(skema.error, 2),
      helperMaxLines: 3,
      errorMaxLines: 3,
      helperStyle: TextStyle(fontSize: 13, color: skema.onSurfaceVariant),
      errorStyle: TextStyle(fontSize: 13, color: skema.error),
    ),
    dividerTheme: DividerThemeData(
      color: skema.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

TextTheme _teks(TextTheme dasar, ColorScheme skema) {
  TextStyle gaya(TextStyle? asal, double ukuran, {Color? warna}) =>
      asal!.copyWith(fontSize: ukuran, letterSpacing: 0, color: warna);
  TextStyle tebal(TextStyle? asal, double ukuran) =>
      gaya(asal, ukuran).copyWith(fontWeight: FontWeight.w700);

  return dasar.copyWith(
    displaySmall: tebal(dasar.displaySmall, 42),
    headlineSmall: tebal(dasar.headlineSmall, 26),
    titleLarge: tebal(dasar.titleLarge, 22),
    titleMedium: tebal(dasar.titleMedium, 17),
    bodyLarge: gaya(dasar.bodyLarge, 16),
    bodyMedium: gaya(dasar.bodyMedium, 15),
    bodySmall: gaya(dasar.bodySmall, 13, warna: skema.onSurfaceVariant),
  );
}
