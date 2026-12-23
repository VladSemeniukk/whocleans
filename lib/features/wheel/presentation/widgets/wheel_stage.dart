import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/widgets/circle_reveal.dart';

/// The wheel, and then its winner: once the wheel stands, the winner comes in
/// a circle out of its middle.
class WheelStage extends StatefulWidget {
  const WheelStage({super.key, required this.wheel, required this.winner});

  /// Gives `key` to the wheel itself and calls `onStopped` when it stands at
  /// the winner.
  final Widget Function(Key key, VoidCallback onStopped) wheel;

  /// `null` until it is known. `appear` brings in the parts of the page,
  /// `close` takes it back into the wheel.
  final Widget Function(
    Animation<double> appear,
    Future<void> Function() close,
  )?
  winner;

  @override
  State<WheelStage> createState() => _WheelStageState();
}

class _WheelStageState extends State<WheelStage>
    with SingleTickerProviderStateMixin {
  final _wheel = GlobalKey();
  bool _stopped = false;
  Offset _middle = Offset.zero;

  late final _reveal =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1000),
        reverseDuration: const Duration(milliseconds: 600),
      )..addStatusListener((status) {
        // The wheel is out of sight from now on, or back in sight.
        if (status.isCompleted || status == AnimationStatus.reverse) {
          setState(() {});
        }
      });
  late final _circle = _reveal.drive(
    CurveTween(curve: const Interval(0, 0.7, curve: Curves.easeInOutCubic)),
  );

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _open() {
    final box = _wheel.currentContext!.findRenderObject()! as RenderBox;
    _middle = box.localToGlobal(
      box.size.center(Offset.zero),
      ancestor: context.findRenderObject(),
    );
    setState(() => _stopped = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else {
      unawaited(_reveal.forward());
    }
  }

  Future<void> _close() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 0;
    } else {
      await _reveal.reverse().orCancel.catchError(
        (Object _) {},
        test: (e) => e is TickerCanceled,
      );
    }
    if (mounted) setState(() => _stopped = false);
  }

  @override
  Widget build(BuildContext context) {
    final won = _stopped && widget.winner != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!won || !_reveal.isCompleted)
          ExcludeSemantics(
            key: const ValueKey('wheel'),
            excluding: won,
            child: IgnorePointer(
              ignoring: won,
              child: widget.wheel(_wheel, _open),
            ),
          ),
        if (won)
          CircleReveal(
            key: const ValueKey('winner'),
            animation: _circle,
            center: _middle,
            edge: context.colors.outline,
            child: widget.winner!(_reveal, _close),
          ),
      ],
    );
  }
}
