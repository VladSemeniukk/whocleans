import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/pig_scene.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../room/domain/entities/room.dart';
import '../wheel_cubit.dart';
import 'spinning_wheel.dart';

/// The question, the wheel, and how to spin it.
class WheelGame extends StatelessWidget {
  const WheelGame({
    super.key,
    required this.wheelKey,
    required this.title,
    required this.chip,
    required this.bubble,
    required this.members,
    required this.status,
    required this.winner,
    required this.lesson,
    required this.onSpin,
    required this.onSwiped,
    required this.onStopped,
  });

  final Key wheelKey;
  final String title;

  /// Under the title.
  final Widget chip;

  /// What the pig says.
  final String bubble;

  /// See [SpinningWheel].
  final List<Member> members;
  final WheelStatus status;
  final int? winner;
  final bool lesson;

  /// `null` while it spins.
  final VoidCallback? onSpin;
  final VoidCallback onSwiped;
  final VoidCallback onStopped;

  /// Not around the wheel: a finger may start next to it.
  static const _side = EdgeInsets.symmetric(horizontal: AppSpacing.screen);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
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
          chip,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 32, bottom: AppSpacing.s12),
              child: LayoutBuilder(
                builder: (context, box) => SpinningWheel(
                  key: wheelKey,
                  members: members,
                  size: min(
                    326,
                    min(box.maxWidth - _side.horizontal, box.maxHeight),
                  ),
                  status: status,
                  winner: winner,
                  lesson: lesson,
                  onSpin: onSpin,
                  onSwiped: onSwiped,
                  onStopped: onStopped,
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
                    text: bubble,
                    size: 130,
                  ),
                ),
                if (onSpin != null)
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
            visible: onSpin != null,
            child: Semantics(
              container: true,
              button: true,
              label: LocaleKeys.wheel_open.tr(),
              excludeSemantics: true,
              child: Pressable(
                onTap: onSpin,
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
}
