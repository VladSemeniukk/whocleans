import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/sign_in_cubit.dart';
import '../../features/auth/presentation/sign_in_page.dart';
import '../../features/chores/domain/chore_board.dart';
import '../../features/chores/domain/entities/chore.dart';
import '../../features/chores/domain/entities/done_chore.dart';
import '../../features/chores/presentation/chore_action_cubit.dart';
import '../../features/chores/presentation/chores_cubit.dart';
import '../../features/chores/presentation/chores_page.dart';
import '../../features/chores/presentation/done/chore_done_page.dart';
import '../../features/chores/presentation/form/add_chore_page.dart';
import '../../features/chores/presentation/review/entry_page.dart';
import '../../features/chores/presentation/review/offer_page.dart';
import '../../features/chores/presentation/review/review_cubit.dart';
import '../../features/chores/presentation/save_chore_cubit.dart';
import '../../features/chores/presentation/swap/swap_cubit.dart';
import '../../features/chores/presentation/swap/swap_page.dart';
import '../../features/chores/presentation/widgets/board_builder.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/onboarding/domain/onboarding.dart';
import '../../features/onboarding/presentation/demo_wheel_page.dart';
import '../../features/onboarding/presentation/meet_page.dart';
import '../../features/onboarding/presentation/who_page.dart';
import '../../features/profile/domain/entities/profile.dart';
import '../../features/profile/presentation/profile_setup_cubit.dart';
import '../../features/profile/presentation/profile_setup_page.dart';
import '../../features/rating/presentation/rating_page.dart';
import '../../features/room/presentation/choice/room_choice_page.dart';
import '../../features/room/presentation/create/create_room_cubit.dart';
import '../../features/room/presentation/create/create_room_page.dart';
import '../../features/room/presentation/invite/invite_page.dart';
import '../../features/room/presentation/join/join_room_cubit.dart';
import '../../features/room/presentation/join/join_room_page.dart';
import '../../features/room/presentation/join/welcome_page.dart';
import '../../features/room/presentation/room/leave_room_cubit.dart';
import '../../features/room/presentation/room/room_page.dart';
import '../../features/room/presentation/room_cubit.dart';
import '../../features/session/presentation/session_cubit.dart';
import '../../features/session/presentation/session_state.dart';
import '../../features/session/presentation/start_page.dart';
import '../../features/session/presentation/widgets/sign_out_sheet.dart';
import '../../features/wheel/presentation/wheel_cubit.dart';
import '../../features/wheel/presentation/wheel_page.dart';
import '../di.dart';
import 'burst_page.dart';
import 'main_shell.dart';
import 'routes.dart';
import 'session_redirect.dart';
import 'stream_listenable.dart';

GoRouter createRouter(SessionCubit session) {
  final onboarding = sl<Onboarding>();
  void signOut() => unawaited(session.signOut());
  Future<void> confirmSignOut(BuildContext context) async {
    if (await showSignOutSheet(context)) signOut();
  }

  void showDone(BuildContext context, Completion completion) =>
      unawaited(context.push(Routes.choreDone, extra: completion));

  void showSwap(BuildContext context, SwapAsk ask) =>
      unawaited(context.push(Routes.swap, extra: ask));

  void showOffer(BuildContext context, Chore chore) =>
      unawaited(context.push(Routes.offer, extra: chore));

  void showEntry(BuildContext context, DoneChore entry) =>
      unawaited(context.push(Routes.entry, extra: entry));

  void showWheel(BuildContext context, Chore chore) =>
      unawaited(context.push(Routes.wheel, extra: chore.id));

  return GoRouter(
    initialLocation: Routes.start,
    refreshListenable: StreamListenable(session.stream),
    redirect: (_, state) => sessionRedirect(
      session.state,
      state.matchedLocation,
      onboarded: onboarding.seen,
    ),
    routes: [
      GoRoute(path: Routes.start, builder: (_, _) => const StartPage()),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, _) => WhoPage(onNext: () => context.go(Routes.meet)),
        routes: [
          GoRoute(
            path: Routes.meetPart,
            builder: (context, _) => MeetPage(
              onNext: () => context.go(Routes.demoWheel),
              onBack: () => context.go(Routes.onboarding),
            ),
            routes: [
              GoRoute(
                path: Routes.demoWheelPart,
                builder: (context, _) => DemoWheelPage(
                  onDone: () {
                    unawaited(onboarding.finish());
                    context.go(Routes.signIn);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.signIn,
        builder: (_, _) => BlocProvider(
          create: (_) => sl<SignInCubit>(),
          child: const SignInPage(),
        ),
      ),
      GoRoute(
        path: Routes.profileSetup,
        builder: (_, _) => _WhenSession<SessionNeedsProfile>(
          builder: (session) => BlocProvider(
            create: (_) => sl<ProfileSetupCubit>(),
            child: ProfileSetupPage(user: session.user, onSignOut: signOut),
          ),
        ),
      ),
      GoRoute(
        path: Routes.roomChoice,
        builder: (context, _) => RoomChoicePage(
          onCreate: () => context.go(Routes.createRoom),
          onJoin: () => context.go(Routes.joinRoom),
          onSignOut: () => unawaited(confirmSignOut(context)),
        ),
        routes: [
          GoRoute(
            path: Routes.createRoomPart,
            builder: (_, _) => _WhenSession<SessionNeedsRoom>(
              builder: (session) => BlocProvider(
                create: (_) => sl<CreateRoomCubit>(),
                child: _WithBack(
                  (back) => CreateRoomPage(me: session.profile, onBack: back),
                ),
              ),
            ),
          ),
          GoRoute(
            path: Routes.joinRoomPart,
            builder: (_, _) => _WhenSession<SessionNeedsRoom>(
              builder: (session) => BlocProvider(
                create: (_) => sl<JoinRoomCubit>(),
                child: _WithBack(
                  (back) => JoinRoomPage(me: session.profile, onBack: back),
                ),
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.invite,
        builder: (context, _) => _InRoom(
          builder: (_) => InvitePage(onDone: () => context.go(Routes.home)),
        ),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, _) => _InRoom(
          builder: (_) => WelcomePage(onDone: () => context.go(Routes.home)),
        ),
      ),
      // Branches in the order of MainTab.
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => _InRoom(
          builder: (me) =>
              MainShell(myId: me.id, navigationShell: navigationShell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, _) => _InRoom(
                  builder: (me) => HomePage(
                    myId: me.id,
                    onRoom: () => unawaited(context.push(Routes.room)),
                    onChores: () => context.go(Routes.chores),
                    onAdd: () => unawaited(context.push(Routes.newChore)),
                    onCompleted: (completion) => showDone(context, completion),
                    onWheel: (chore) => showWheel(context, chore),
                    onSwapAsk: (ask) => showSwap(context, ask),
                    onOffer: (chore) => showOffer(context, chore),
                    onEntry: (entry) => showEntry(context, entry),
                    newSaveCubit: () => sl<SaveChoreCubit>(),
                    newSwapCubit: () => sl<SwapCubit>(),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.rating,
                builder: (context, _) => _InRoom(
                  builder: (me) => RatingPage(
                    myId: me.id,
                    onChores: () => context.go(Routes.chores),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.chores,
                builder: (context, _) => _InRoom(
                  builder: (me) => ChoresPage(
                    myId: me.id,
                    onAdd: () => unawaited(context.push(Routes.newChore)),
                    onCompleted: (completion) => showDone(context, completion),
                    onWheel: (chore) => showWheel(context, chore),
                    onSwapAsk: (ask) => showSwap(context, ask),
                    onOffer: (chore) => showOffer(context, chore),
                    onEntry: (entry) => showEntry(context, entry),
                    newSaveCubit: () => sl<SaveChoreCubit>(),
                    newSwapCubit: () => sl<SwapCubit>(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.room,
        builder: (context, _) => _InRoom(
          builder: (me) => BlocProvider(
            create: (_) => sl<LeaveRoomCubit>(),
            child: RoomPage(
              myId: me.id,
              onSignOut: () => unawaited(confirmSignOut(context)),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.newChore,
        builder: (context, _) => _InRoom(
          builder: (me) => BlocProvider(
            create: (_) => sl<SaveChoreCubit>(),
            child: AddChorePage(myId: me.id, onClose: () => context.pop()),
          ),
        ),
      ),
      GoRoute(
        path: Routes.choreDone,
        pageBuilder: (context, state) => BurstPage<void>(
          key: state.pageKey,
          name: state.name,
          child: ChoreDonePage(
            completion: state.extra! as Completion,
            onHome: () => context.go(Routes.home),
          ),
        ),
      ),
      GoRoute(
        path: Routes.swap,
        builder: (context, state) => _InRoom(
          builder: (me) => BlocProvider(
            create: (_) => sl<ReviewCubit>(),
            child: SwapPage(
              ask: state.extra! as SwapAsk,
              myId: me.id,
              onClose: () => context.pop(),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.offer,
        builder: (context, state) => _InRoom(
          builder: (me) => BlocProvider(
            create: (_) => sl<ReviewCubit>(),
            child: OfferPage(
              chore: state.extra! as Chore,
              myId: me.id,
              onClose: () => context.pop(),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.entry,
        builder: (context, state) => _InRoom(
          builder: (me) => BlocProvider(
            create: (_) => sl<ReviewCubit>(),
            child: EntryPage(
              entry: state.extra! as DoneChore,
              myId: me.id,
              onClose: () => context.pop(),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.wheel,
        builder: (context, state) => _InRoom(
          builder: (me) => BlocProvider(
            create: (_) => sl<WheelCubit>(param1: state.extra as String?),
            child: WheelPage(
              myId: me.id,
              onAdd: () => unawaited(context.push(Routes.newChore)),
              onClose: () => context.pop(),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Builds a page from the session as it was when the page opened. The page
/// stays on screen for the closing animation, when the session is already
/// at the next step.
class _WhenSession<S extends SessionState> extends StatefulWidget {
  const _WhenSession({required this.builder});

  final Widget Function(S session) builder;

  @override
  State<_WhenSession<S>> createState() => _WhenSessionState<S>();
}

class _WhenSessionState<S extends SessionState> extends State<_WhenSession<S>> {
  S? _session;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionCubit>().state;
    if (session is S) _session = session;
  }

  @override
  Widget build(BuildContext context) => switch (_session) {
    null => const SizedBox(),
    final session => widget.builder(session),
  };
}

/// A page that shows the room of the user and its chores.
class _InRoom extends StatelessWidget {
  const _InRoom({required this.builder});

  final Widget Function(Profile me) builder;

  @override
  Widget build(BuildContext context) => _WhenSession<SessionInRoom>(
    builder: (session) => MultiBlocProvider(
      // Lazy: only what the page reads starts to listen.
      providers: [
        BlocProvider(create: (_) => sl<RoomCubit>(param1: session.roomId)),
        BlocProvider(create: (_) => sl<ChoresCubit>(param1: session.roomId)),
        BlocProvider(create: (_) => sl<ChoreActionCubit>()),
      ],
      child: builder(session.profile),
    ),
  );
}

class _WithBack extends StatelessWidget {
  const _WithBack(this.builder);

  final Widget Function(VoidCallback back) builder;

  @override
  Widget build(BuildContext context) =>
      builder(() => context.go(Routes.roomChoice));
}
