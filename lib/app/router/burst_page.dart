import 'package:material_ui/material_ui.dart';

import '../../core/ui/theme/app_colors.dart';
import '../../core/ui/widgets/circle_reveal.dart';
import '../../core/ui/widgets/rays.dart';

/// A page for a big moment: it bursts out of the point its rays come from,
/// over the page before it. It closes like any other page of the platform.
class BurstPage<T> extends Page<T> {
  const BurstPage({required this.child, super.key, super.name});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _BurstRoute<T>(this);
}

class _BurstRoute<T> extends PageRoute<T> {
  _BurstRoute(BurstPage<T> page) : super(settings: page);

  /// All of the screen was covered once. From then on the platform moves it.
  bool _open = false;

  late final _circle = CurveTween(curve: Curves.easeInOutCubic)
      .animate(animation!);

  @override
  Duration get transitionDuration => const Duration(milliseconds: 550);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 400);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  void install() {
    super.install();
    // Not of [animation]: it jumps to the end for a frame while heroes are
    // measured.
    controller!.addStatusListener((status) {
      if (status.isCompleted) _open = true;
    });
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: (settings as BurstPage<T>).child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Theme.of(context).pageTransitionsTheme.buildTransitions<T>(
      this,
      context,
      _open ? animation : kAlwaysCompleteAnimation,
      secondaryAnimation,
      LayoutBuilder(
        builder: (context, box) => CircleReveal(
          animation: _open || still ? kAlwaysCompleteAnimation : _circle,
          center: Offset(
            box.maxWidth / 2,
            box.maxHeight * RaysPainter.defaultCenter,
          ),
          edge: context.colors.outline,
          child: child,
        ),
      ),
    );
  }
}
