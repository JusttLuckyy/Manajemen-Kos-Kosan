import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_kos/utils/tema.dart';
import 'package:manajemen_kos/widgets/angka_meteran.dart';
import 'package:manajemen_kos/widgets/gantungan_kunci.dart';
import 'package:manajemen_kos/widgets/gerak.dart';
import 'package:manajemen_kos/widgets/kartu.dart';
import 'package:manajemen_kos/widgets/kolom_isian.dart';
import 'package:manajemen_kos/widgets/uang_bergerak.dart';
import 'package:material_ui/material_ui.dart';

/// Animasi boleh bergerak, tetapi hasil akhirnya harus selalu benar.
void main() {
  Future<void> tampilkan(WidgetTester tester, Widget isi) => tester.pumpWidget(
    MaterialApp(
      theme: temaTerang(),
      home: Scaffold(body: Center(child: isi)),
    ),
  );

  const setengahJalan = Duration(milliseconds: 150);

  testWidgets('uang berjalan dari nol lalu berhenti di nilai benar', (
    tester,
  ) async {
    await tampilkan(tester, const UangBergerak(1180000, dari: 0));
    expect(find.text('Rp0'), findsOneWidget);
    expect(find.bySemanticsLabel('Rp1.180.000'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Rp1.180.000'), findsOneWidget);

    await tampilkan(tester, const UangBergerak(1210000, dari: 0));
    await tester.pump(setengahJalan);
    expect(find.text('Rp1.210.000'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Rp1.210.000'), findsOneWidget);
  });

  testWidgets('digit meteran berhenti di angka yang benar', (tester) async {
    await tampilkan(tester, const AngkaMeteran(1320));
    expect(find.bySemanticsLabel('1.320 kWh'), findsOneWidget);
    await tester.pumpAndSettle();
    final kotak = tester.getRect(find.byType(AngkaMeteran));
    final terlihat = [
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data!.length == 1 &&
            kotak.contains(tester.getCenter(find.byWidget(e.widget))))
          (e.widget as Text).data,
    ];
    expect(terlihat.join(), '01320');
  });

  testWidgets('kartu bergeser saat daftar disaring', (tester) async {
    Widget papan(List<String> nomor) => SizedBox(
      width: 400,
      child: PapanKunci(
        kartu: [
          for (final n in nomor)
            KartuKunci(
              nomor: n,
              judul: 'Kosong',
              keterangan: '',
              kosong: true,
              saatDitekan: () {},
            ),
        ],
      ),
    );
    Offset tempat(String nomor) =>
        tester.getTopLeft(find.widgetWithText(KartuKunci, nomor));

    await tampilkan(tester, papan(['A1', 'A2', 'A3', 'B1']));
    await tester.pumpAndSettle();
    final (a1, b1) = (tempat('A1'), tempat('B1'));

    await tampilkan(tester, papan(['B1']));
    expect(tempat('B1').dx, closeTo(b1.dx, 0.01));
    await tester.pump(setengahJalan);
    expect(tempat('B1').dx, inExclusiveRange(a1.dx, b1.dx));
    await tester.pumpAndSettle();
    expect(tempat('B1').dx, a1.dx);
  });

  testWidgets('kolom yang ditolak bergoyang, yang benar diam', (tester) async {
    final form = GlobalKey<FormState>();
    final isi = TextEditingController(text: 'A1');
    addTearDown(isi.dispose);
    final kosong = TextEditingController();
    addTearDown(kosong.dispose);
    String? wajib(String? t) => t!.isEmpty ? 'Wajib diisi.' : null;
    await tampilkan(
      tester,
      Form(
        key: form,
        child: Column(
          children: [
            KolomTeks(label: 'Benar', controller: isi, validator: wajib),
            KolomTeks(label: 'Salah', controller: kosong, validator: wajib),
          ],
        ),
      ),
    );
    double kiri(int i) => tester.getTopLeft(find.byType(TextField).at(i)).dx;
    final awal = kiri(0);

    expect(periksaIsian(form), isFalse);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(kiri(0), awal);
    expect(kiri(1), isNot(closeTo(awal, 1)));
    await tester.pumpAndSettle();
    expect(kiri(1), closeTo(awal, 0.01));

    kosong.text = 'sudah diisi';
    expect(periksaIsian(form), isTrue);
  });

  testWidgets('kunci terbang dari daftar ke detail', (tester) async {
    Widget kunci({required bool besar}) => KunciTerbang(
      tanda: 'kamar-1',
      kunci: GantunganKunci('A1', besar: besar),
    );
    await tampilkan(
      tester,
      Builder(
        builder: (context) => GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: kunci(besar: true),
                ),
              ),
            ),
          ),
          child: kunci(besar: false),
        ),
      ),
    );
    await tester.tap(find.text('A1'));
    await tester.pump();
    await tester.pump(setengahJalan);
    final tengah = tester.getSize(
      find.ancestor(of: find.text('A1'), matching: find.byType(Container)),
    );
    expect(tengah.width, inExclusiveRange(64, 112));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(GantunganKunci)), const Size(112, 68));
  });
}
