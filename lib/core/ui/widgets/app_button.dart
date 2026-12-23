import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'pressable.dart';

enum AppButtonKind { dark, accent, orange, danger, dangerSoft, outlined, text }

/// The button at the bottom of a screen.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = AppButtonKind.dark,
    this.icon,
    this.trailing,
    this.busy = false,
    this.hug = false,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onTap;
  final AppButtonKind kind;
  final Widget? icon;

  /// After the label.
  final Widget? trailing;

  /// Shows a spinner and takes no taps.
  final bool busy;

  /// As wide as the text, not as the screen.
  final bool hug;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (kind) {
      AppButtonKind.dark => (c.bgInverse, c.textOnAccent),
      AppButtonKind.accent => (c.accentPrimary, c.textOnAccent),
      AppButtonKind.orange => (c.accentOrange, c.textOnAccent),
      AppButtonKind.danger => (c.statusDanger, c.textOnAccent),
      AppButtonKind.dangerSoft => (c.statusDangerSoft, c.statusDanger),
      AppButtonKind.outlined => (c.bgSurface, c.textPrimary),
      AppButtonKind.text => (null, c.textPrimary),
    };
    final enabled = onTap != null && !busy;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: busy ? label : null,
      child: Pressable(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s20,
              vertical: AppSpacing.s12,
            ),
            alignment: hug ? null : Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: kind == AppButtonKind.outlined
                  ? Border.all(color: c.outline, width: 2)
                  : null,
            ),
            child: busy
                ? SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: foreground,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.s8,
                    children: [
                      ?icon,
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.button.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
