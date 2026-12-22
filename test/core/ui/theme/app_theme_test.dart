import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whocleans/core/ui/theme/app_colors.dart';
import 'package:whocleans/core/ui/theme/app_theme.dart';

void main() {
  testWidgets('a screen follows a switch to another theme', (tester) async {
    // Stands in for the neon theme, which comes later.
    const other = Color(0xFF14121F);
    final second = ThemeData(
      extensions: [AppColors.light.copyWith(bgBase: other)],
    );
    late Color seen;
    Widget app(ThemeData theme) => MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          seen = context.colors.bgBase;
          return const SizedBox();
        },
      ),
    );

    await tester.pumpWidget(app(AppTheme.light));
    expect(seen, AppColors.light.bgBase);

    await tester.pumpWidget(app(second));
    await tester.pumpAndSettle();
    expect(seen, other);
  });
}
