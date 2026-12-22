import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'main_tab_bar.dart';
import 'routes.dart';

/// The tab bar over the main screens. Each tab keeps its own stack; the
/// branches go in the order of [MainTab].
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    return Scaffold(
      // The screens go on under the floating bar; its height comes to them
      // as the bottom padding of MediaQuery.
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: MainTabBar(
        current: MainTab.values[current],
        // Tapping the current tab again returns to its first screen.
        onTab: (tab) => navigationShell.goBranch(
          tab.index,
          initialLocation: tab.index == current,
        ),
        onWheel: () => unawaited(context.push(Routes.wheel)),
      ),
    );
  }
}
