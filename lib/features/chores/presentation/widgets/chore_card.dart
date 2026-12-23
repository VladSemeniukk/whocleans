import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/pressable.dart';

/// [waiting]: done, but not counted yet.
enum ChoreCardLook { plain, late, waiting, done, mine }

/// One row of every list of chores: something on the left, the title with the
/// details, something on the right.
class ChoreCard extends StatelessWidget {
  const ChoreCard({
    super.key,
    required this.title,
    required this.details,
    this.leading,
    this.trailing,
    this.look = ChoreCardLook.plain,
    this.onTap,
  });

  final String title;
  final String details;
  final Widget? leading;
  final Widget? trailing;
  final ChoreCardLook look;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final late = look == ChoreCardLook.late;
    final done = look == ChoreCardLook.done;
    final card = Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: switch (look) {
          ChoreCardLook.late => c.statusDangerSoft,
          ChoreCardLook.mine => c.bgHighlight,
          _ => c.bgSurface,
        },
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: late ? c.statusOverdue : c.outline,
          width: late ? 1.5 : 2,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          ?leading,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyStrong.copyWith(
                    decoration: done || look == ChoreCardLook.waiting
                        ? TextDecoration.lineThrough
                        : null,
                    decorationThickness: 2,
                  ),
                ),
                Text(
                  details,
                  style: AppTextStyles.caption
                      .weight(FontWeight.w700)
                      .copyWith(color: late ? c.statusDanger : c.textSecondary),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      child: Pressable(
        onTap: onTap,
        child: done ? Opacity(opacity: 0.55, child: card) : card,
      ),
    );
  }
}

/// The small title over a group of rows.
class ChoreSectionTitle extends StatelessWidget {
  const ChoreSectionTitle(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppTextStyles.label.copyWith(
        fontSize: 12,
        color: color ?? context.colors.textSecondary,
      ),
    ),
  );
}
