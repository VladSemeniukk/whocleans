import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/tick_sound.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../room/domain/entities/room.dart';
import '../../domain/wheel_turn.dart';
import '../wheel_cubit.dart';
import 'wheel_disc.dart';

/// The wheel under a finger. A swipe spins it, and so does [WheelCubit] when
/// it starts on its own. It turns until the result comes, then slows down to
/// the winner.
///
/// It fills its parent, so that the finger may also start next to the wheel,
/// where the hoof of the hint is.
class SpinningWheel extends StatefulWidget {
  const SpinningWheel({
    super.key,
    required this.members,
    required this.size,
    required this.lesson,
    required this.onSpin,
    required this.onSwiped,
    required this.onStopped,
  });

  /// In the order of the wheel.
  final List<Member> members;
  final double size;

  /// Shows how to swipe: the hoof turns the wheel a few times.
  final bool lesson;

  /// `null` when it only shows.
  final VoidCallback? onSpin;

  /// A swipe was fast enough to spin it.
  final VoidCallback onSwiped;

  /// It stands at the winner.
  final VoidCallback onStopped;

  @override
  State<SpinningWheel> createState() => _SpinningWheelState();
}

class _SpinningWheelState extends State<SpinningWheel>
    with TickerProviderStateMixin {
  late final _angle = AnimationController.unbounded(vsync: this)
    ..addListener(_click);

  static const _sound = TickSound();
  int _peg = 0;
  Duration _clickedAt = Duration.zero;
  double _clickedAngle = 0;

  /// One swipe of the hoof in the lesson.
  late final _demo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..addListener(_turnByHoof);
  double _demoTurn = 0;
  final _random = Random();

  /// Radians a second, negative for counterclockwise. A swipe changes it.
  double _speed = _tapSpeed;

  static const _tapSpeed = 12.0;
  static const _minSwipe = 1.5;

  /// How fast [_SlowDown] starts, against the average.
  static const _slope = 3.0;

  @override
  void initState() {
    super.initState();
    _sound.open();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _teach();
    });
  }

  @override
  void dispose() {
    _sound.close();
    _demo.dispose();
    _angle.dispose();
    super.dispose();
  }

  /// A peg hits the pointer. Fast pegs make one even rattle, slow ones click
  /// one by one and more quietly. The lesson is silent.
  void _click() {
    final peg = (_angle.value * WheelDisc.pegs / (2 * pi)).floor();
    if (peg == _peg) return;
    _peg = peg;
    if (_demo.isAnimating) return;
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final passed = (now - _clickedAt).inMicroseconds.abs();
    if (passed < 28000) return;
    // Radians a second since the last click, under a finger too.
    final speed = (_angle.value - _clickedAngle).abs() * 1e6 / passed;
    _clickedAt = now;
    _clickedAngle = _angle.value;
    _sound.tick(0.15 + 0.85 * min(1, speed / 10));
  }

  void _teach() {
    if (!widget.lesson ||
        widget.onSpin == null ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _demoTurn = 0;
    unawaited(_demo.repeat(count: 3).orCancel.catchError((Object _) {}));
  }

  void _stopTeaching() {
    // The hoof goes back to where the arrow starts.
    if (_demo.isAnimating) _demo.value = 0;
  }

  void _turnByHoof() {
    if (!_demo.isAnimating) return;
    final turn = SwipeLesson.turn(_demo.value);
    // Each swipe goes on from where the last one left the wheel.
    if (turn >= _demoTurn) _angle.value += turn - _demoTurn;
    _demoTurn = turn;
  }

  Offset _fromCenter(Offset local) => local - context.size!.center(Offset.zero);

  void _touch(DragStartDetails _) {
    _stopTeaching();
    _angle.stop();
  }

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
    if (at.distanceSquared < 1) return _teach();
    final speed = (at.dx * swipe.dy - at.dy * swipe.dx) / at.distanceSquared;
    if (speed.abs() < _minSwipe) return _teach();
    _speed = speed.sign * speed.abs().clamp(8, 20);
    widget.onSpin?.call();
    widget.onSwiped();
  }

  void _follow(WheelState state) {
    _stopTeaching();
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
            curve: const _SlowDown(),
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
      AnimatedBuilder(
        animation: _demo,
        child: ThemedSvg(Assets.icons.wheel.hoof, size: 40 * unit),
        builder: (context, hoof) {
          final t = _demo.value;
          final press = SwipeLesson.press(t);
          final at =
              const Offset(163, 163) +
              Offset.fromDirection(SwipeLesson.at(t), 184);
          return Positioned(
            left: (at.dx - 28) * unit,
            top: (at.dy - 28) * unit,
            child: Opacity(
              opacity: SwipeLesson.opacity(t),
              child: Container(
                width: 56 * unit,
                height: 56 * unit,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.accentOrange.withValues(
                    alpha: 0.25 + 0.45 * press,
                  ),
                ),
                child: Transform.scale(scale: 1 - 0.18 * press, child: hoof),
              ),
            ),
          );
        },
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
        behavior: HitTestBehavior.opaque,
        onPanStart: widget.onSpin == null ? null : _touch,
        onPanUpdate: widget.onSpin == null ? null : _drag,
        onPanEnd: widget.onSpin == null ? null : _letGo,
        child: Center(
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
    ),
  );
}

/// The hoof in the lesson at the moment t, from 0 to 1: it presses, pulls
/// the wheel along the arrow, lets go, and the wheel runs on.
abstract final class SwipeLesson {
  static const _pressed = 0.22;
  static const _released = 0.5;
  static const _stopped = 0.95;

  /// The ends of the arrow from Figma, clockwise from the right.
  static const _start = 22 * pi / 180;
  static const _way = 54 * pi / 180;

  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0, 1);

  /// Faster and faster, as a swipe goes.
  static double _pull(double t) {
    final part = _part(t, _pressed, _released);
    return _way * part * part;
  }

  static double at(double t) => t > 0.75 ? _start : _start + _pull(t);

  static double press(double t) =>
      _part(t, 0.1, _pressed) * (1 - _part(t, _released, 0.56));

  static double opacity(double t) =>
      t < 0.75 ? 1 - _part(t, _released, 0.62) : _part(t, 0.88, 1);

  /// How far the wheel has gone.
  static double turn(double t) {
    // Runs on at the speed of the hoof.
    const onward =
        2 * _way / (_released - _pressed) * (_stopped - _released) / 3;
    final part = 1 - _part(t, _released, _stopped);
    return _pull(t) + onward * (1 - part * part * part);
  }
}

/// [Curves.easeOutCubic], but exact: that one is off by up to 0.001, which on
/// a long way makes the wheel and its clicks shake.
class _SlowDown extends Curve {
  const _SlowDown();

  @override
  double transformInternal(double t) => 1 - pow(1 - t, 3).toDouble();
}
