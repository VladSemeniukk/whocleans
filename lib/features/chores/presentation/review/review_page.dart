import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/result/failure.dart';
import '../../../../core/ui/submit_cubit.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/locale_keys.gen.dart';
import 'review_cubit.dart';

/// What the pages with a question of a neighbour share. Closes once the answer is sent.
class ReviewPage extends StatelessWidget {
  const ReviewPage({
    super.key,
    this.title,
    this.badge,
    required this.onClose,
    required this.children,
    this.actions = const [],
  });

  final String? title;

  /// Next to the title.
  final Widget? badge;
  final VoidCallback onClose;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final failure = context.watch<ReviewCubit>().state.failure;
    final changed = failure is ConflictFailure;
    return BlocListener<ReviewCubit, SubmitState>(
      listenWhen: (_, state) => state.status == SubmitStatus.done,
      listener: (_, _) => onClose(),
      child: SetupScaffold(
        onBack: onClose,
        failure: changed ? null : failure,
        actions: [
          if (changed)
            Semantics(
              liveRegion: true,
              child: Text(
                LocaleKeys.fair_changed.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.label.copyWith(
                  color: context.colors.statusDanger,
                ),
              ),
            ),
          ...actions,
        ],
        children: [
          if (title case final title?) ...[
            Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.title.copyWith(fontSize: 30),
                  ),
                ),
                ?badge,
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s16),
            child,
          ],
        ],
      ),
    );
  }
}

/// A quiet explanation.
class ReviewNote extends StatelessWidget {
  const ReviewNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.body.copyWith(
      fontSize: 14,
      color: context.colors.textSecondary,
    ),
  );
}
