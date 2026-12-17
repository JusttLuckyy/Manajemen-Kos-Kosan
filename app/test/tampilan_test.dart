import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_kos/models/data_kos.dart';
import 'package:manajemen_kos/providers/kos_provider.dart';
import 'package:manajemen_kos/screens/beranda_screen.dart';
import 'package:manajemen_kos/utils/tema.dart';
import 'package:material_ui/material_ui.dart';

class _KosPalsu extends KosNotifier {
  _KosPalsu(this.muat);

  final Future<DataKos> Function() muat;

  @override
  Future<DataKos> build() => muat();
}

/// Beranda harus punya tampilan untuk data kosong, memuat, dan error.
void main() {
  Future<void> bukaBeranda(
    WidgetTester tester,
    Future<DataKos> Function() muat,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [kosProvider.overrideWith(() => _KosPalsu(muat))],
        child: MaterialApp(theme: temaTerang(), home: const BerandaScreen()),
      ),
    );
    await tester.pump();
  }

  testWidgets('data kosong mengajak menambah kamar', (tester) async {
    await bukaBeranda(tester, () async => const DataKos());
    expect(find.text('Belum ada kamar'), findsOneWidget);
    expect(find.text('Tambah kamar'), findsOneWidget);
  });

  testWidgets('sedang memuat menampilkan indikator', (tester) async {
    await bukaBeranda(tester, () => Completer<DataKos>().future);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('error menampilkan tombol coba lagi', (tester) async {
    await bukaBeranda(tester, () async => throw Exception('rusak'));
    expect(find.text('Data tidak bisa dibuka'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
