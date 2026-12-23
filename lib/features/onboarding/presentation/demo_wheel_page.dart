import 'dart:async';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/theme/bottom_gap.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../core/ui/widgets/rays.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../profile/domain/entities/pig.dart';
import '../../room/domain/entities/room.dart';
import '../../wheel/presentation/wheel_cubit.dart';
import '../../wheel/presentation/widgets/wheel_disc.dart';
import '../../wheel/presentation/widgets/wheel_game.dart';
import '../../wheel/presentation/widgets/wheel_stage.dart';
import '../../wheel/presentation/widgets/winner_view.dart';

/// Figma `v2-65 Онбординг · демо-колесо` and `v2-66 Онбординг ·
/// демо-переможець`: the real wheel with made-up neighbours, before any
/// account. Nothing is stored.
class DemoWheelPage extends StatefulWidget {
  const DemoWheelPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<DemoWheelPage> createState() => _DemoWheelPageState();
}

class _DemoWheelPageState extends State<DemoWheelPage> {
  final _random = Random();

  /// The place among the players, once the wheel spins.
  int? _winner;
  bool _swiped = false;

  static const _you = 'you';

  List<Member> get _players => [
    for (final (id, name, pig) in [
      ('snorer', LocaleKeys.onboarding_snorer.tr(), Pig.plain),
      ('sonya', LocaleKeys.onboarding_sonya.tr(), Pig.bandana),
      ('cat', LocaleKeys.onboarding_cat.tr(), Pig.cleaner),
      (_you, LocaleKeys.onboarding_you.tr(), Pig.sleepy),
    ])
      Member(id: id, name: name, pig: pig, joinedAt: DateTime.utc(2026)),
  ];

  void _spin() => setState(() => _winner = _random.nextInt(_players.length));

  Future<void> _again(Future<void> Function() close) async {
    await close();
    if (mounted) setState(() => _winner = null);
  }

  @override
  Widget build(BuildContext context) {
    final players = _players;
    return Scaffold(
      body: WheelStage(
        wheel: (key, onStopped) => _wheel(players, key, onStopped),
        winner: switch (_winner) {
          null => null,
          final winner => (appear, close) => WinnerView(
            winner: players[winner],
            details:
                (players[winner].id == _you
                        ? LocaleKeys.onboarding_youWash
                        : LocaleKeys.onboarding_theyWash)
                    .tr(),
            points: 3,
            due: LocaleKeys.onboarding_due.tr(),
            color: WheelDisc.colorOf(context.colors, winner, players.length),
            appear: appear,
            bubble: LocaleKeys.onboarding_fair.tr(),
            actions: [
              AppButton(
                label: LocaleKeys.onboarding_want.tr(),
                onTap: widget.onDone,
              ),
              AppButton(
                label: LocaleKeys.onboarding_again.tr(),
                kind: AppButtonKind.outlined,
                onTap: () => unawaited(_again(close)),
              ),
            ],
          ),
        },
      ),
    );
  }

  Widget _wheel(List<Member> players, Key key, VoidCallback onStopped) {
    final c = context.colors;
    final spinning = _winner != null;
    return CustomPaint(
      painter: RaysPainter(
        background: c.bgHighlight,
        ray: c.bgSurface.withValues(alpha: 0.75),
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
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _Skip(onTap: widget.onDone),
              ),
              Expanded(
                child: WheelGame(
                  wheelKey: key,
                  title: LocaleKeys.onboarding_question.tr(),
                  chip: const _DemoChip(),
                  bubble:
                      (spinning
                              ? LocaleKeys.wheel_spinning
                              : LocaleKeys.onboarding_bubble)
                          .tr(),
                  members: players,
                  // The result is there at once: it only slows down to it.
                  status: spinning ? WheelStatus.decided : WheelStatus.ready,
                  winner: _winner,
                  lesson: !_swiped,
                  onSpin: spinning ? null : _spin,
                  onSwiped: () => _swiped = true,
                  onStopped: onStopped,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Skip extends StatelessWidget {
  const _Skip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen,
          vertical: AppSpacing.s8,
        ),
        child: Text(
          LocaleKeys.common_skip.tr(),
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.5),
          style: AppTextStyles.bodyStrong.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

class _DemoChip extends StatelessWidget {
  const _DemoChip();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.bgInverse,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s8,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accentHighlight,
            ),
          ),
          Flexible(
            child: Text(
              LocaleKeys.onboarding_demo.tr(),
              style: AppTextStyles.label.copyWith(
                fontSize: 12,
                color: c.textOnAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
