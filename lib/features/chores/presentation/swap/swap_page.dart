import 'dart:async';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/button_pair.dart';
import '../../../../core/ui/widgets/pig_scene.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../review/review_cubit.dart';
import '../review/review_page.dart';
import '../widgets/board_builder.dart';
import '../widgets/chore_icon_tile.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';

/// Figma `v2-15 Запит на обмін`: a neighbour asks the user to do a chore, for
/// one of theirs or as a favour.
class SwapPage extends StatelessWidget {
  const SwapPage({
    super.key,
    required this.ask,
    required this.myId,
    required this.onClose,
  });

  /// As it was when the page opened: the answer is about these chores.
  final SwapAsk ask;
  final String myId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BoardBuilder(
      myId: myId,
      fullPage: true,
      onBack: onClose,
      loading: const Center(child: CircularProgressIndicator()),
      builder: (context, room, board) => _content(context, room.id, board),
    ),
  );

  Widget _content(BuildContext context, String roomId, ChoreBoard board) {
    final SwapAsk(:chore, :inReturn, :swap) = ask;
    final busy = context.watch<ReviewCubit>().state.busy;
    final from = board.member(swap.from);
    final me = board.member(myId);
    final name = from?.name ?? LocaleKeys.fair_offerGone.tr();
    void answer({required bool agree}) => unawaited(
      context.read<ReviewCubit>().answerSwap(
        roomId: roomId,
        ask: ask,
        agree: agree,
      ),
    );
    final secondary = AppTextStyles.body.copyWith(
      fontSize: 14,
      color: context.colors.textSecondary,
    );
    return ReviewPage(
      onClose: onClose,
      actions: [
        ButtonPair(
          AppButton(
            label: LocaleKeys.swap_refuse.tr(),
            kind: AppButtonKind.outlined,
            onTap: busy ? null : () => answer(agree: false),
          ),
          AppButton(
            label:
                (inReturn == null
                        ? LocaleKeys.swap_help
                        : LocaleKeys.swap_agree)
                    .tr(),
            kind: AppButtonKind.accent,
            busy: busy,
            onTap: () => answer(agree: true),
          ),
        ),
      ],
      children: [
        if (from != null && me != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              PigAvatar(from.pig, size: 64),
              ThemedSvg(Assets.icons.swap, size: 34),
              PigAvatar(me.pig, size: 64),
            ],
          ),
        Column(
          spacing: AppSpacing.s4,
          children: [
            Text(
              (inReturn == null
                      ? LocaleKeys.swap_favourTitle
                      : LocaleKeys.swap_title)
                  .tr(args: [name]),
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(fontSize: 32),
            ),
            Text(
              LocaleKeys.swap_whoGets.tr(),
              textAlign: TextAlign.center,
              style: secondary,
            ),
          ],
        ),
        _Cards(ask, name: name, now: board.now),
        _Deadline(chore.dueAt!.toLocal(), now: board.now),
        PigScene(
          pig: Assets.images.pigs.hero,
          text: _bubble(chore, inReturn),
          size: 96,
        ),
      ],
    );
  }

  static String _bubble(Chore chore, Chore? inReturn) {
    final gets = chore.shownPoints;
    if (inReturn == null) {
      return LocaleKeys.swap_bubbleFavour.tr(args: ['$gets']);
    }
    final gives = inReturn.shownPoints;
    return switch (gets.compareTo(gives)) {
      0 => LocaleKeys.swap_bubbleEven,
      < 0 => LocaleKeys.swap_bubbleLess,
      _ => LocaleKeys.swap_bubbleMore,
    }.tr(args: ['$gives', '$gets']);
  }
}

/// What the user takes and what goes for it, thrown on the table like two
/// playing cards.
class _Cards extends StatelessWidget {
  const _Cards(this.ask, {required this.name, required this.now});

  final SwapAsk ask;
  final String name;
  final DateTime now;

  static const _angle = 4 * pi / 180;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final take = _Card(
      ask.chore,
      label: LocaleKeys.swap_youTake.tr(),
      color: c.accentOrangeMuted,
      now: now,
    );
    final other = ask.inReturn;
    if (other == null) {
      return Center(
        child: SizedBox(
          width: 220,
          child: Transform.rotate(angle: -_angle / 2, child: take),
        ),
      );
    }
    final give = _Card(
      other,
      label: LocaleKeys.swap_theyTake.tr(args: [name]),
      color: c.accentSecondaryMuted,
      now: now,
    );
    // Too large a text for two of them side by side.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [take, give],
      );
    }
    return Center(
      child: ConstrainedBox(
        // Wider ones would turn too far.
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Stack(
            alignment: const Alignment(0, -0.45),
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s12,
                  children: [
                    Expanded(
                      child: Transform.rotate(angle: -_angle, child: take),
                    ),
                    Expanded(
                      child: Transform.rotate(angle: _angle, child: give),
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.bgInverse,
                  border: Border.all(color: c.bgBase, width: 4),
                ),
                child: Assets.icons.swap.svg(
                  width: 26,
                  height: 26,
                  colorFilter: ColorFilter.mode(
                    c.textOnAccent,
                    BlendMode.srcIn,
                  ),
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(
    this.chore, {
    required this.label,
    required this.color,
    required this.now,
  });

  final Chore chore;
  final String label;
  final Color color;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final due = chore.dueAt!.toLocal();
    Widget pill(Color color, Widget child) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.outline, width: 1.5),
      ),
      child: child,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.outline, width: 2.5),
        boxShadow: [BoxShadow(color: c.outline, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          pill(
            c.bgSurface,
            Text(
              label.toUpperCase(),
              style: AppTextStyles.label.copyWith(fontSize: 10),
            ),
          ),
          ChoreIconImage(chore.icon, size: 48),
          Text(
            chore.title,
            style: AppTextStyles.heading.copyWith(fontSize: 22),
          ),
          Text(
            '${ChoreText.near(due, now)} · ${ChoreText.dueBy(due)}',
            style: AppTextStyles.caption.weight(FontWeight.w700),
          ),
          pill(
            c.accentHighlight,
            PointsText('+${chore.shownPoints}', coin: 15),
          ),
        ],
      ),
    );
  }
}

class _Deadline extends StatelessWidget {
  const _Deadline(this.due, {required this.now});

  final DateTime due;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final left = due.difference(now);
    final today = due.day == now.day && left.inHours < 24;
    final clock = ChoreText.clock(due);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.borderDefault, width: 2),
      ),
      child: Row(
        spacing: 10,
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(
                // Of the last day.
                value: (left.inMinutes / Duration.minutesPerDay).clamp(0, 1),
                strokeWidth: 4,
                strokeCap: StrokeCap.round,
                color: c.accentOrange,
                backgroundColor: c.borderDefault,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  today
                      ? '${LocaleKeys.swap_answerBy.tr(args: [clock])}'
                            ' · ${LocaleKeys.swap_left.tr(args: [ChoreText.left(left)])}'
                      : LocaleKeys.swap_answerBy.tr(
                          args: ['${ChoreText.near(due, now)}, $clock'],
                        ),
                  style: AppTextStyles.label,
                ),
                Text(
                  LocaleKeys.swap_silence.tr(),
                  style: AppTextStyles.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
