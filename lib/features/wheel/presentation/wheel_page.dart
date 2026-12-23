import 'dart:async';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/result/failure.dart';
import '../../../core/ui/failure_text.dart';
import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/theme/bottom_gap.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/pig_scene.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../core/ui/widgets/circle_reveal.dart';
import '../../../core/ui/widgets/rays.dart';
import '../../../core/ui/widgets/round_back_button.dart';
import '../../../gen/assets.gen.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../chores/domain/chore_board.dart';
import '../../chores/domain/entities/chore.dart';
import '../../chores/presentation/chores_cubit.dart';
import '../../chores/presentation/widgets/board_builder.dart';
import '../../room/domain/entities/room.dart';
import '../../room/presentation/widgets/invite_card.dart';
import 'wheel_cubit.dart';
import 'widgets/spinning_wheel.dart';
import 'widgets/wheel_disc.dart';
import 'widgets/wheel_locked_card.dart';
import 'widgets/wheel_setup_sheet.dart';
import 'widgets/winner_view.dart';

/// Figma `v2-03 Колесо`, then `v2-04 Переможець`. Shows the spin of a
/// neighbour too, if it is about the same chore.
class WheelPage extends StatefulWidget {
  const WheelPage({
    super.key,
    required this.myId,
    required this.onAdd,
    required this.onClose,
  });

  final String myId;

  /// Opens the form of a new chore.
  final VoidCallback onAdd;
  final VoidCallback onClose;

  @override
  State<WheelPage> createState() => _WheelPageState();
}

/// Not around the wheel: a finger may start next to it.
const _side = EdgeInsets.symmetric(horizontal: AppSpacing.screen);

class _WheelPageState extends State<WheelPage>
    with SingleTickerProviderStateMixin {
  /// On the wheel now.
  Chore? _shown;
  bool _stopped = false;

  /// The winner comes out of the middle of the wheel.
  late final _reveal =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1000),
      )..addStatusListener((status) {
        // The wheel is out of sight now.
        if (status.isCompleted) setState(() {});
      });
  late final _circle = _reveal.drive(
    CurveTween(curve: const Interval(0, 0.7, curve: Curves.easeInOutCubic)),
  );
  final _wheelKey = GlobalKey();
  Offset _middle = Offset.zero;

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _onStopped() {
    final wheel = _wheelKey.currentContext!.findRenderObject()! as RenderBox;
    _middle = wheel.localToGlobal(
      wheel.size.center(Offset.zero),
      ancestor: context.findRenderObject(),
    );
    setState(() => _stopped = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else {
      unawaited(_reveal.forward());
    }
  }

  /// A neighbour may be faster.
  void _onChores(BuildContext context, ChoresState state) {
    final shown = _shown;
    if (shown == null) return;
    for (final chore in state.chores ?? const <Chore>[]) {
      final spin = chore.spin;
      if (chore.id == shown.id &&
          spin != null &&
          spin.dueAt == shown.dueAt &&
          spin != shown.spin) {
        context.read<WheelCubit>().follow(chore, spin);
      }
    }
  }

  void _onFailure(BuildContext context, WheelState state) {
    final text = switch (state.failure!) {
      ConflictFailure() => LocaleKeys.chores_alreadyDone.tr(),
      final failure => failure.text,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _setUp(
    BuildContext context,
    ChoreBoard board,
    Chore chore,
    Set<String> excluded,
  ) async {
    final cubit = context.read<WheelCubit>();
    final setup = await showWheelSetupSheet(
      context,
      chores: board.forWheel,
      members: board.members,
      setup: (choreId: chore.id, excluded: excluded),
    );
    if (setup != null) {
      cubit.choose(choreId: setup.choreId, excluded: setup.excluded);
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ChoresCubit, ChoresState>(listener: _onChores),
      BlocListener<WheelCubit, WheelState>(
        listenWhen: (_, state) => state.status == WheelStatus.failure,
        listener: _onFailure,
      ),
    ],
    child: Scaffold(
      body: BoardBuilder(
        myId: widget.myId,
        loading: const Center(child: CircularProgressIndicator()),
        builder: _content,
      ),
    ),
  );

  Widget _content(BuildContext context, Room room, ChoreBoard board) {
    final state = context.watch<WheelCubit>().state;
    final chore =
        state.chore ??
        board.forWheel.where((it) => it.id == state.choreId).firstOrNull ??
        board.forWheel.firstOrNull;
    _shown = chore;

    final spin = state.spin;
    // Who has left since then is not on the wheel, unless it is about them.
    final players = spin == null
        ? [
            for (final member in board.members)
              if (!state.excluded.contains(member.id)) member,
          ]
        : [for (final id in spin.among) ?board.member(id)];
    final winner = board.member(spin?.winner ?? '');
    final won = _stopped && chore != null && winner != null;
    // Neighbours who were left out may be all who stayed in the room.
    final among = players.length > 1 ? players : board.members;
    final alone = board.members.length == 1;

    final wheel = CustomPaint(
      // Calm when there is nothing to spin, like the other empty screens.
      painter: !alone && chore == null
          ? null
          : RaysPainter(
              background: context.colors.bgHighlight,
              ray: context.colors.bgSurface.withValues(alpha: 0.75),
              center: 0.51,
            ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(
            top: AppSpacing.s8,
            bottom: bottomGap(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: _side,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RoundBackButton(onTap: widget.onClose),
                ),
              ),
              if (alone)
                _alone(room)
              else if (chore == null)
                Expanded(child: _Empty(onAdd: widget.onAdd))
              else
                Expanded(
                  child: _game(context, room, board, chore, among, state),
                ),
            ],
          ),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!won || !_reveal.isCompleted)
          ExcludeSemantics(
            key: const ValueKey('wheel'),
            excluding: won,
            child: IgnorePointer(ignoring: won, child: wheel),
          ),
        if (won)
          CircleReveal(
            key: const ValueKey('winner'),
            animation: _circle,
            center: _middle,
            edge: context.colors.outline,
            child: WinnerView(
              winner: winner,
              chore: chore,
              mine: winner.id == widget.myId,
              color: WheelDisc.colorOf(
                context.colors,
                among.indexOf(winner),
                among.length,
              ),
              appear: _reveal,
              onClose: widget.onClose,
            ),
          ),
      ],
    );
  }

  Widget _game(
    BuildContext context,
    Room room,
    ChoreBoard board,
    Chore chore,
    List<Member> among,
    WheelState state,
  ) {
    final c = context.colors;
    final spinning =
        state.status == WheelStatus.spinning ||
        state.status == WheelStatus.decided;
    void spin() => unawaited(
      context.read<WheelCubit>().spin(
        roomId: room.id,
        chore: chore,
        among: [for (final member in among) member.id],
        myId: widget.myId,
      ),
    );
    final title = LocaleKeys.wheel_question.tr(args: [chore.title]);
    // One screen with a wheel that takes the finger: it must not scroll.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Column(
        children: [
          Padding(
            padding: _side,
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.hero.copyWith(
                fontSize: title.length > 20 ? 34 : 44,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          _Players(
            LocaleKeys.wheel_players.tr(
              args: ['${among.length}', '${board.members.length}'],
            ),
            onTap: spinning
                ? null
                : () =>
                      unawaited(_setUp(context, board, chore, state.excluded)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 32, bottom: AppSpacing.s12),
              child: LayoutBuilder(
                builder: (context, box) => SpinningWheel(
                  key: _wheelKey,
                  members: among,
                  size: min(
                    326,
                    min(box.maxWidth - _side.horizontal, box.maxHeight),
                  ),
                  lesson: !state.learned,
                  onSpin: spinning ? null : spin,
                  onSwiped: context.read<WheelCubit>().learn,
                  onStopped: _onStopped,
                ),
              ),
            ),
          ),
          Container(
            height: 172,
            padding: _side,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  bottom: 0,
                  right: 0,
                  child: PigScene(
                    pig: Assets.images.pigs.hero,
                    text:
                        (spinning
                                ? LocaleKeys.wheel_spinning
                                : state.learned
                                ? LocaleKeys.wheel_bubble
                                : LocaleKeys.wheel_lesson)
                            .tr(),
                    size: 130,
                  ),
                ),
                if (!spinning)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    width: 190,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: AppSpacing.s4,
                      children: [
                        Text(
                          LocaleKeys.wheel_swipe.tr(),
                          textAlign: TextAlign.end,
                          style: AppTextStyles.heading.copyWith(height: 0.95),
                        ),
                        Text(
                          LocaleKeys.wheel_swipeDetails.tr(),
                          textAlign: TextAlign.end,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Visibility.maintain(
            visible: !spinning,
            child: Semantics(
              container: true,
              button: true,
              label: LocaleKeys.wheel_open.tr(),
              excludeSemantics: true,
              child: Pressable(
                onTap: spinning ? null : spin,
                scale: 1,
                opacity: 0.6,
                child: Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 8),
                  child: Text(
                    LocaleKeys.wheel_tap.tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.label.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _alone(Room room) => Expanded(
    child: SingleChildScrollView(
      padding: _side,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s32),
          const WheelLockedCard(),
          const SizedBox(height: AppSpacing.s16),
          InviteCard(room),
        ],
      ),
    ),
  );
}

/// No chore has a deadline the wheel could decide about. Not in Figma: built
/// like `v2-27 Справи · порожньо`.
class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: _side,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              PigScene(
                pig: Assets.images.pigs.asleep,
                text: LocaleKeys.wheel_emptyBubble.tr(),
                blob: c.accentHighlight.withValues(alpha: 0.4),
              ),
              Text(
                LocaleKeys.wheel_empty.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(fontSize: 30),
              ),
              Text(
                LocaleKeys.wheel_emptyDetails.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  fontSize: 15,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Center(
                child: AppButton(
                  label: LocaleKeys.chores_addFirst.tr(),
                  kind: AppButtonKind.accent,
                  hug: true,
                  onTap: onAdd,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many take part. Opens the choice of the chore and of them.
class _Players extends StatelessWidget {
  const _Players(this.text, {required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: c.bgInverse,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            text,
            style: AppTextStyles.label.copyWith(color: c.textOnAccent),
          ),
        ),
      ),
    );
  }
}
