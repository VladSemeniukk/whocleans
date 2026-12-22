import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../gen/locale_keys.gen.dart';

/// The tabs, in the order of the router branches.
enum MainTab {
  home(Icons.home_outlined, LocaleKeys.tabs_home),
  rating(Icons.leaderboard_outlined, LocaleKeys.tabs_rating),
  chores(Icons.check_box_outlined, LocaleKeys.tabs_chores);

  const MainTab(this.icon, this.labelKey);

  final IconData icon;
  final String labelKey;
}

/// The tab bar around the main screens. Each tab keeps its own stack.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: current,
        // Tapping the current tab again returns to its first screen.
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == current),
        destinations: [
          for (final tab in MainTab.values)
            NavigationDestination(
              icon: Icon(tab.icon),
              label: tab.labelKey.tr(),
            ),
        ],
      ),
    );
  }
}
