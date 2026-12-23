import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/chores/domain/chore_board.dart';
import '../../features/chores/presentation/chores_cubit.dart';
import '../../features/chores/presentation/swap/swap_news.dart';
import '../../features/room/presentation/room_cubit.dart';
import 'main_tab_bar.dart';
import 'routes.dart';

/// The tab bar over the main screens. Each tab keeps its own stack; the
/// branches go in the order of [MainTab].
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.myId,
    required this.navigationShell,
  });

  final String myId;
  final StatefulNavigationShell navigationShell;

  bool _wheelWaits(BuildContext context) {
    final room = context.watch<RoomCubit>().state.room;
    final ChoresState(:chores, :done, :now) = context
        .watch<ChoresCubit>()
        .state;
    if (room == null || chores == null) return false;
    return ChoreBoard(
      members: room.members,
      myId: myId,
      chores: chores,
      done: done ?? const [],
      now: now,
    ).wheelWaits;
  }

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    return Scaffold(
      // The screens go on under the floating bar; its height comes to them
      // as the bottom padding of MediaQuery.
      extendBody: true,
      body: SwapNews(myId: myId, child: navigationShell),
      bottomNavigationBar: MainTabBar(
        current: MainTab.values[current],
        wheelWaits: _wheelWaits(context),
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
