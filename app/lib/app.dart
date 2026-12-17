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
    StatefulShellRoute.indexedStack(
      builder: (_, _, tab) => KerangkaScreen(tab: tab),
      branches: [
        _tab('/beranda', const BerandaScreen()),
        _tab('/kamar', const KamarScreen()),
        _tab('/penghuni', const PenghuniScreen()),
        _tab('/tagihan', const TagihanScreen()),
      ],
    ),
    GoRoute(path: '/kamar/tambah', builder: (_, _) => const KamarFormScreen()),
    GoRoute(
      path: '/kamar/:id',
      builder: (_, s) => KamarDetailScreen(
        id: _id(s),
        tandaKunci: s.uri.queryParameters['kunci'],
      ),
    ),
    GoRoute(
      path: '/kamar/:id/ubah',
      builder: (_, s) => KamarFormScreen(id: _id(s)),
    ),
    GoRoute(
      path: '/kamar/:id/meteran',
      builder: (_, s) => MeteranFormScreen(
        kamarId: _id(s),
        ubahTerakhir: s.uri.queryParameters.containsKey('ubah'),
      ),
    ),
    GoRoute(
      path: '/penghuni/tambah',
      builder: (_, s) => PenghuniFormScreen(
        kamarId: int.tryParse(s.uri.queryParameters['kamar'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/penghuni/:id',
      builder: (_, s) => PenghuniDetailScreen(id: _id(s)),
    ),
    GoRoute(
      path: '/penghuni/:id/ubah',
      builder: (_, s) => PenghuniFormScreen(id: _id(s)),
    ),
    GoRoute(
      path: '/tagihan/:id',
      builder: (_, s) => TagihanDetailScreen(id: _id(s)),
    ),
  ],
);

int _id(GoRouterState s) => int.parse(s.pathParameters['id']!);

StatefulShellBranch _tab(String path, Widget layar) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => layar)],
);
