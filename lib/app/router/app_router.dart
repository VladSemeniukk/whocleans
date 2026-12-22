import 'package:go_router/go_router.dart';

import '../../features/chores/presentation/chores_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/rating/presentation/rating_page.dart';
import '../../features/wheel/presentation/wheel_page.dart';
import 'main_shell.dart';
import 'routes.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: Routes.home,
    routes: [
      // Branches in the order of MainTab.
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.rating,
                builder: (_, _) => const RatingPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.chores,
                builder: (_, _) => const ChoresPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: Routes.wheel, builder: (_, _) => const WheelPage()),
    ],
  );
}
