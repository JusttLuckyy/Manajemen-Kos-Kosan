import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/beranda_screen.dart';
import 'screens/kamar_detail_screen.dart';
import 'screens/kamar_form_screen.dart';
import 'screens/kamar_screen.dart';
import 'screens/kerangka_screen.dart';
import 'screens/meteran_form_screen.dart';
import 'screens/penghuni_detail_screen.dart';
import 'screens/penghuni_form_screen.dart';
import 'screens/penghuni_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/tagihan_detail_screen.dart';
import 'screens/tagihan_screen.dart';
import 'utils/tema.dart';
import 'widgets/perpindahan.dart';

class AplikasiKos extends StatefulWidget {
  const AplikasiKos({super.key});

  @override
  State<AplikasiKos> createState() => _AplikasiKosState();
}

class _AplikasiKosState extends State<AplikasiKos> {
  final _router = buatRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Manajemen Kos',
    debugShowCheckedModeBanner: false,
    theme: temaTerang(),
    darkTheme: temaGelap(),
    locale: const Locale('id'),
    supportedLocales: const [Locale('id')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
  );
}

/// Semua alamat layar. Empat tab utama berada di dalam [KerangkaScreen],
/// sedangkan layar detail dan form menutupi navigasi bawah.
GoRouter buatRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
    StatefulShellRoute(
      pageBuilder: (_, s, tab) =>
          halamanDariSplash(s, KerangkaScreen(tab: tab)),
      navigatorContainerBuilder: (_, tab, children) =>
          GeserTab(aktif: tab.currentIndex, children: children),
      branches: [
        _tab('/beranda', const BerandaScreen()),
        _tab('/kamar', const KamarScreen()),
        _tab('/penghuni', const PenghuniScreen()),
        _tab('/tagihan', const TagihanScreen()),
      ],
    ),
    _form('/kamar/tambah', (_) => const KamarFormScreen()),
    _detail(
      '/kamar/:id',
      (s) => KamarDetailScreen(
        id: _id(s),
        tandaKunci: s.uri.queryParameters['kunci'],
      ),
    ),
    _form('/kamar/:id/ubah', (s) => KamarFormScreen(id: _id(s))),
    _form(
      '/kamar/:id/meteran',
      (s) => MeteranFormScreen(
        kamarId: _id(s),
        ubahTerakhir: s.uri.queryParameters.containsKey('ubah'),
      ),
    ),
    _form(
      '/penghuni/tambah',
      (s) => PenghuniFormScreen(
        kamarId: int.tryParse(s.uri.queryParameters['kamar'] ?? ''),
      ),
    ),
    _detail('/penghuni/:id', (s) => PenghuniDetailScreen(id: _id(s))),
    _form('/penghuni/:id/ubah', (s) => PenghuniFormScreen(id: _id(s))),
    _detail('/tagihan/:id', (s) => TagihanDetailScreen(id: _id(s))),
  ],
);

GoRoute _detail(String path, Widget Function(GoRouterState s) layar) =>
    GoRoute(path: path, pageBuilder: (_, s) => halamanMembesar(s, layar(s)));

GoRoute _form(String path, Widget Function(GoRouterState s) layar) =>
    GoRoute(path: path, pageBuilder: (_, s) => halamanNaik(s, layar(s)));

int _id(GoRouterState s) => int.parse(s.pathParameters['id']!);

StatefulShellBranch _tab(String path, Widget layar) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => layar)],
);
