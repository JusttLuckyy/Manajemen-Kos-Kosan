import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Navigasi bawah untuk empat tab utama.
class KerangkaScreen extends StatelessWidget {
  const KerangkaScreen({super.key, required this.tab});

  final StatefulNavigationShell tab;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: tab,
    bottomNavigationBar: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerTheme.color!),
        ),
      ),
      child: NavigationBar(
        selectedIndex: tab.currentIndex,
        onDestinationSelected: (i) =>
            tab.goBranch(i, initialLocation: i == tab.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.door_front_door_outlined),
            label: 'Kamar',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Penghuni',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Tagihan',
          ),
        ],
      ),
    ),
  );
}
