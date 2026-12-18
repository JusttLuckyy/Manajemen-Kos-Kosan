import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:manajemen_kos/app.dart';
import 'package:manajemen_kos/models/data_kos.dart';
import 'package:manajemen_kos/providers/kos_provider.dart';
import 'package:manajemen_kos/screens/beranda_screen.dart';
import 'package:manajemen_kos/screens/kamar_detail_screen.dart';
import 'package:manajemen_kos/screens/kamar_screen.dart';
import 'package:manajemen_kos/services/data_contoh.dart';
import 'package:manajemen_kos/services/kos_database.dart';
import 'package:manajemen_kos/services/kos_repository.dart';
import 'package:manajemen_kos/widgets/gantungan_kunci.dart';
import 'package:manajemen_kos/widgets/logo_splash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _KosContoh extends KosNotifier {
  _KosContoh(this.data);

  final DataKos data;

  @override
  Future<DataKos> build() async => data;
}

/// Menjalankan aplikasi lengkap dengan data contoh, lalu memeriksa perpindahan
/// antarlayar di tengah gerakan dan setelah selesai.
void main() {
  final hariIni = DateTime(2026, 12, 17);
  const setengahJalan = Duration(milliseconds: 190);
  late DataKos data;

  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('id');
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: KosDatabase.pengaturan,
    );
    final repo = KosRepository(db);
    await isiDataContoh(repo, hariIni);
    data = await repo.muatSemua();
    await db.close();
  });

  Future<void> bukaAplikasi(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          kosProvider.overrideWith(() => _KosContoh(data)),
          hariIniProvider.overrideWithValue(() => hariIni),
        ],
        child: const AplikasiKos(),
      ),
    );
    await tester.pump();
  }

  Future<void> tekan(WidgetTester tester, Finder tujuan) async {
    await tester.tap(tujuan);
    await tester.pump();
    await tester.pump();
    await tester.pump(setengahJalan);
  }

  Finder tab(String nama) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(nama),
  );
  Finder kunci(String nomor) => find.descendant(
    of: find.byType(KamarScreen),
    matching: find.widgetWithText(GantunganKunci, nomor),
  );

  testWidgets('splash menyusut menjadi Beranda', (tester) async {
    await bukaAplikasi(tester);
    expect(find.byType(LogoSplash), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(setengahJalan);
    expect(find.byType(BerandaScreen), findsOneWidget);
    expect(find.byType(LogoSplash), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(LogoSplash), findsNothing);
    expect(find.text('Rp2.817.500'), findsWidgets);
    expect(find.text('29% dari Rp3.960.000'), findsOneWidget);
  });

  testWidgets('tab bergeser dan menyimpan keadaannya', (tester) async {
    await bukaAplikasi(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tekan(tester, tab('Kamar'));
    expect(tester.getTopLeft(find.byType(KamarScreen)).dx, greaterThan(0));
    expect(tester.getTopLeft(find.byType(BerandaScreen)).dx, lessThan(0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(KamarScreen)).dx, 0);
    expect(find.byType(BerandaScreen), findsNothing);

    await tester.tap(find.text('Terisi 4'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Kamar'));
    await tester.pumpAndSettle();
    expect(kunci('A1'), findsOneWidget);
    expect(kunci('A3'), findsNothing);
  });

  testWidgets('kartu membesar jadi detail dan kembali lagi', (tester) async {
    await bukaAplikasi(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(tab('Kamar'));
    await tester.pumpAndSettle();
    final semula = tester.getRect(kunci('A1'));

    await tekan(tester, kunci('A1'));
    final bingkai = find
        .ancestor(
          of: find.byType(KamarDetailScreen),
          matching: find.byType(ClipRRect),
        )
        .first;
    final layar = tester.getSize(find.byType(AplikasiKos));
    expect(tester.getSize(bingkai).width, lessThan(layar.width));
    await tester.pumpAndSettle();
    expect(tester.getSize(bingkai), layar);
    expect(find.text('Riwayat meteran'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(KamarDetailScreen), findsNothing);
    expect(tester.getRect(kunci('A1')), semula);
  });

  testWidgets('papan berubah menjadi daftar satu kolom', (tester) async {
    await bukaAplikasi(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(tab('Kamar'));
    await tester.pumpAndSettle();
    final a1 = tester.getTopLeft(kunci('A1'));
    expect(tester.getTopLeft(kunci('A2')).dy, a1.dy);

    await tester.tap(find.byTooltip('Tampilkan daftar'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(kunci('A2')).dx, a1.dx);
    expect(tester.getTopLeft(kunci('A2')).dy, greaterThan(a1.dy));
    expect(find.byTooltip('Tampilkan papan'), findsOneWidget);
  });

  testWidgets('form naik dari bawah', (tester) async {
    await bukaAplikasi(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(tab('Kamar'));
    await tester.pumpAndSettle();
    await tekan(tester, find.text('Tambah kamar'));
    expect(
      tester.getTopLeft(find.text('Simpan kamar')).dy,
      greaterThan(tester.getSize(find.byType(AplikasiKos)).height / 2),
    );
    await tester.pumpAndSettle();
    expect(find.text('Simpan kamar').hitTestable(), findsOneWidget);
  });

  testWidgets('total pindah ke samping judul saat digulir', (tester) async {
    await bukaAplikasi(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    double terlihat() => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.descendant(
                  of: find.byType(SliverAppBar),
                  matching: find.text('Rp2.817.500'),
                ),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(terlihat(), 0);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(terlihat(), 1);
  });
}
