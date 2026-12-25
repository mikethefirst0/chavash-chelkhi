import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'chuvash_icon.dart';

/// Persistent 4-tab Material You navigation shell (Home, Lessons, Review, Profile).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: const [
        NavigationDestination(
          icon: ChuvashIcon(ChuvashIcons.sunRosette, size: 24),
          label: 'Главная',
        ),
        NavigationDestination(
          icon: ChuvashIcon(ChuvashIcons.treeOfLife, size: 24),
          label: 'Уроки',
        ),
        NavigationDestination(
          icon: ChuvashIcon(ChuvashIcons.ornamentDiamond, size: 24),
          label: 'Повтор',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Профиль',
        ),
      ],
    ),
  );
}
