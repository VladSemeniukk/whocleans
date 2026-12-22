import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Something to tap that answers the finger: held, it shrinks a
/// little, or dims if it is a text link, and springs back when let go.
/// A tap too quick to see still shows the press for [press].
///
/// A scroll that starts on it lets it go: the press shows only once the
/// finger is surely tapping. With «reduce motion» it dims instead of
/// shrinking. Without [onTap] it keeps still and takes no taps: only what
/// does something answers.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.scale = 0.97,
    this.opacity = 1,
    this.behavior = HitTestBehavior.opaque,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// Held, it shrinks to this: 0.97 for a card, 0.9 for a small button,
  /// 1 for a text link.
  final double scale;

  /// Held, it fades to this: below 1 for a text link.
  final double opacity;

  final HitTestBehavior behavior;

  /// The press is quick, the spring back a little slower.
  static const press = Duration(milliseconds: 100);
  static const release = Duration(milliseconds: 160);

  /// A strong ease-out: the change shows the moment the finger lands.
  static const curve = Cubic(0.23, 1, 0.32, 1);

  /// With «reduce motion»: dims to this instead of shrinking.
  static const stillOpacity = 0.7;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  var _down = false;

  /// Runs while the press is still showing in: a quick tap waits for it.
  Timer? _showing;
  var _upEarly = false;

  void _onDown(TapDownDetails _) {
    _showing?.cancel();
    _upEarly = false;
    _showing = Timer(Pressable.press, () {
      _showing = null;
      if (_upEarly) _release();
    });
    setState(() => _down = true);
  }

  void _onUp(TapUpDetails _) {
    if (_showing != null) {
      _upEarly = true;
    } else {
      _release();
    }
  }

  void _release() {
    _showing?.cancel();
    _showing = null;
    _upEarly = false;
    if (mounted && _down) setState(() => _down = false);
  }

  @override
  void dispose() {
    _showing?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final down = _down && enabled;
    final still = MediaQuery.disableAnimationsOf(context);
    final opacity = !down
        ? 1.0
        : widget.opacity < 1
        ? widget.opacity
        : still
        ? Pressable.stillOpacity
        : 1.0;
    final duration = down ? Pressable.press : Pressable.release;
    return GestureDetector(
      behavior: widget.behavior,
      onTap: widget.onTap,
      onTapDown: enabled ? _onDown : null,
      onTapUp: enabled ? _onUp : null,
      onTapCancel: enabled ? _release : null,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: duration,
        curve: Pressable.curve,
        child: AnimatedScale(
          scale: down && !still ? widget.scale : 1,
          duration: duration,
          curve: Pressable.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
