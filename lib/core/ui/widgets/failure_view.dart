import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../gen/assets.gen.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../result/failure.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'app_button.dart';
import 'pig_scene.dart';
import 'setup_scaffold.dart';

/// Figma `v2-30 Немає інтернету` and `v2-31 Щось пішло не так`, instead of
/// what could not be loaded. Without the report: there is nobody to send it
/// to yet.
class FailureView extends StatelessWidget {
  const FailureView(this.failure, {super.key, this.onRetry});

  final Failure failure;

  /// Adds the button. `null` when it is somewhere else.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final offline = failure is NetworkFailure;
    final pigs = Assets.images.pigs;
    final icons = Assets.icons.states;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A larger text would break the words in the bubble.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: PigScene(
            pig: offline ? pigs.surprised : pigs.grumpy,
            text:
                (offline
                        ? LocaleKeys.errors_offlineBubble
                        : LocaleKeys.errors_brokenBubble)
                    .tr(),
            blob: (offline ? c.accentTertiary : c.statusDanger).withValues(
              alpha: 0.4,
            ),
            sticker: offline ? icons.offline : icons.wrench,
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        Semantics(
          liveRegion: true,
          child: Text(
            (offline ? LocaleKeys.errors_offline : LocaleKeys.errors_broken)
                .tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(fontSize: 30, height: 1.05),
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          (offline
                  ? LocaleKeys.errors_offlineDetails
                  : LocaleKeys.errors_brokenDetails)
              .tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            fontSize: 15,
            color: c.textSecondary,
          ),
        ),
        if (onRetry case final onRetry?) ...[
          const SizedBox(height: AppSpacing.s20),
          Center(
            child: AppButton(
              label: LocaleKeys.common_retry.tr(),
              hug: true,
              onTap: onRetry,
            ),
          ),
        ],
      ],
    );
  }
}

/// The same on a whole page.
class FailurePage extends StatelessWidget {
  const FailurePage(
    this.failure, {
    super.key,
    required this.onRetry,
    this.onBack,
  });

  final Failure failure;
  final VoidCallback onRetry;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => SetupScaffold(
    centered: true,
    onBack: onBack,
    actions: [AppButton(label: LocaleKeys.common_retry.tr(), onTap: onRetry)],
    children: [FailureView(failure)],
  );
}
