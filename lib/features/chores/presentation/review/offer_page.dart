import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/chore.dart';
import '../widgets/board_builder.dart';
import '../widgets/chore_icon_tile.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';
import 'review_cubit.dart';
import 'review_page.dart';

/// A neighbour wants points for a chore. Not in Figma: built like `v2-25`.
class OfferPage extends StatelessWidget {
  const OfferPage({
    super.key,
    required this.chore,
    required this.myId,
    required this.onClose,
  });

  /// As it was when the page opened: the answer is about these points.
  final Chore chore;
  final String myId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BoardBuilder(
      myId: myId,
      fullPage: true,
      onBack: onClose,
      loading: const Center(child: CircularProgressIndicator()),
      builder: (context, room, board) {
        final offer = chore.offer!;
        final busy = context.watch<ReviewCubit>().state.busy;
        void answer({required bool agree}) => unawaited(
          context.read<ReviewCubit>().answerOffer(
            roomId: room.id,
            chore: chore,
            agree: agree,
          ),
        );
        return ReviewPage(
          title: LocaleKeys.fair_offerTitle.tr(),
          badge: PointsBadge(offer.points),
          onClose: onClose,
          actions: [
            AppButton(
              label: LocaleKeys.fair_agree.tr(args: ['${offer.points}']),
              kind: AppButtonKind.accent,
              busy: busy,
              onTap: () => answer(agree: true),
            ),
            AppButton(
              label: LocaleKeys.fair_refuse.tr(),
              kind: AppButtonKind.outlined,
              onTap: busy ? null : () => answer(agree: false),
            ),
          ],
          children: [
            ComicCard(
              radius: 20,
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  ChoreIconTile(chore.icon, size: 48),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(chore.title, style: AppTextStyles.heading),
                        Text(
                          ChoreText.schedule(chore.schedule),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              ChoreText.offer(chore, board),
              style: AppTextStyles.bodyStrong,
            ),
            ReviewNote(LocaleKeys.fair_offerFor.tr()),
            ReviewNote(
              chore.isUnpaid
                  ? LocaleKeys.fair_offerRefusedNew.tr()
                  : LocaleKeys.fair_offerRefusedMore.tr(
                      args: ['${chore.points}'],
                    ),
            ),
          ],
        );
      },
    ),
  );
}
