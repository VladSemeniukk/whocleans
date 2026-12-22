import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../room/domain/entities/room.dart';
import '../../domain/wheel_turn.dart';
import '../wheel_cubit.dart';
import 'wheel_disc.dart';

/// The wheel under a finger. A swipe spins it, and so does [WheelCubit] when
/// it starts on its own. It turns until the result comes, then slows down to
/// the winner.
class SpinningWheel extends StatefulWidget {
  const SpinningWheel({
    super.key,
    required this.members,
    required this.size,
    required this.onSpin,
    required this.onStopped,
  });

  /// In the order of the wheel.
  final List<Member> members;
  final double size;

  /// `null` when it only shows.
  final VoidCallback? onSpin;

  /// It stands at the winner.
  final VoidCallback onStopped;

  @override
  State<SpinningWheel> createState() => _SpinningWheelState();
}

class _SpinningWheelState extends State<SpinningWheel>
    with SingleTickerProviderStateMixin {
  late final _angle = AnimationController.unbounded(vsync: this);
  final _random = Random();

  /// Radians a second, negative for counterclockwise. A swipe changes it.
  double _speed = _tapSpeed;

  static const _tapSpeed = 12.0;
  static const _minSwipe = 1.5;

  /// How fast [Curves.easeOutCubic] starts, against the average.
  static const _slope = 2.84;

  @override
  void dispose() {
    _angle.dispose();
    super.dispose();
  }

  Offset _fromCenter(Offset local) =>
      local - Offset(widget.size, widget.size) / 2;

  void _drag(DragUpdateDetails details) {
    final to = _fromCenter(details.localPosition);
    final from = to - details.delta;
    var turn = to.direction - from.direction;
    if (turn > pi) turn -= 2 * pi;
    if (turn < -pi) turn += 2 * pi;
    _angle.value += turn;
  }

  void _letGo(DragEndDetails details) {
    final at = _fromCenter(details.localPosition);
    final swipe = details.velocity.pixelsPerSecond;
    if (at.distanceSquared < 1) return;
    final speed = (at.dx * swipe.dy - at.dy * swipe.dx) / at.distanceSquared;
    if (speed.abs() < _minSwipe) return;
    _speed = speed.sign * speed.abs().clamp(8, 20);
    widget.onSpin?.call();
  }

  void _follow(WheelState state) {
    switch (state.status) {
      case WheelStatus.spinning:
        if (MediaQuery.disableAnimationsOf(context)) return;
        unawaited(HapticFeedback.lightImpact());
        // Longer than a transaction may take.
        const wait = Duration(seconds: 20);
        unawaited(
          _angle.animateTo(
            _angle.value + _speed * wait.inSeconds,
            duration: wait,
          ),
        );
      case WheelStatus.decided:
        unawaited(_stopAt(state));
      case WheelStatus.ready || WheelStatus.failure:
        _angle.stop();
        _speed = _tapSpeed;
    }
  }

  Future<void> _stopAt(WheelState state) async {
    final spin = state.spin!;
    final still = MediaQuery.disableAnimationsOf(context);
    final to = WheelTurn.stop(
      from: _angle.value,
      // The harder the swipe, the longer: from 3 to 6 seconds.
      distance: _speed * (2.2 + _speed.abs() / 6) / _slope,
      winner: max(
        0,
        widget.members.indexWhere((member) => member.id == spin.winner),
      ),
      count: widget.members.length,
      shift: _random.nextDouble() * 2 - 1,
    );
    if (still) {
      _angle.value = to;
    } else {
      final seconds = (to - _angle.value).abs() * _slope / _speed.abs();
      await _angle
          .animateTo(
            to,
            duration: Duration(milliseconds: (seconds * 1000).round()),
            curve: Curves.easeOutCubic,
          )
          .orCancel
          .catchError((Object _) {}, test: (e) => e is TickerCanceled);
      if (!mounted) return;
      unawaited(HapticFeedback.heavyImpact());
      // A moment to see where it stands.
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (mounted) widget.onStopped();
  }

  /// Figma `Swipe hint`: where to put the finger and which way to go.
  List<Widget> _hint(BuildContext context) {
    final unit = widget.size / 326;
    return [
      Positioned(
        left: 183 * unit,
        top: 207 * unit,
        child: ThemedSvg(
          Assets.icons.wheel.swipe,
          size: 175 * unit,
          height: 165 * unit,
        ),
      ),
      Positioned(
        left: 305.6 * unit,
        top: 203.9 * unit,
        child: Container(
          width: 56 * unit,
          height: 56 * unit,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.accentOrange.withValues(alpha: 0.25),
          ),
          child: ThemedSvg(Assets.icons.wheel.hoof, size: 40 * unit),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => BlocListener<WheelCubit, WheelState>(
    listenWhen: (before, state) => before.status != state.status,
    // After the frame: the wheel already shows who took part.
    listener: (_, state) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow(state);
    }),
    child: ExcludeSemantics(
      child: GestureDetector(
        onPanStart: widget.onSpin == null ? null : (_) => _angle.stop(),
        onPanUpdate: widget.onSpin == null ? null : _drag,
        onPanEnd: widget.onSpin == null ? null : _letGo,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            WheelDisc(
              members: widget.members,
              angle: _angle,
              size: widget.size,
            ),
            if (widget.onSpin != null) ..._hint(context),
          ],
        ),
      ),
    ),
  );
}
