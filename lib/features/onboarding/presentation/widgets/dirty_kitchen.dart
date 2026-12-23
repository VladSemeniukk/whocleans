import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/widgets/speech_bubble.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';

/// Figma `Scene · кухня вночі`: a sink of dirty dishes, and somebody who
/// looks out of it.
class DirtyKitchen extends StatefulWidget {
  const DirtyKitchen({super.key});

  @override
  State<DirtyKitchen> createState() => _DirtyKitchenState();
}

class _DirtyKitchenState extends State<DirtyKitchen>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  /// First only the ears and the eyes, then the whole head.
  late final _pig = _controller.drive(
    TweenSequence([
      TweenSequenceItem(tween: ConstantTween<double>(190), weight: 18),
      TweenSequenceItem(tween: _move(190, 95, Curves.easeOutBack), weight: 18),
      TweenSequenceItem(tween: ConstantTween<double>(95), weight: 26),
      TweenSequenceItem(tween: _move(95, 0, Curves.easeOutBack), weight: 20),
      TweenSequenceItem(tween: ConstantTween<double>(0), weight: 18),
    ]),
  );
  late final _bubble = _controller.drive(
    CurveTween(curve: const Interval(0.84, 1, curve: Curves.easeOutBack)),
  );

  static Animatable<double> _move(double from, double to, Curve curve) =>
      Tween(begin: from, end: to).chain(CurveTween(curve: curve));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.value > 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The size of the scene in Figma. A screen of other proportions cuts its
  /// edges.
  static const _size = Size(350, 466);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(32);
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 280),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: c.outline, width: 2.5),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.cover,
                  // The dishes and the pig matter more than the drawers.
                  alignment: const Alignment(0, 0.1),
                  child: SizedBox.fromSize(size: _size, child: _scene(c)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scene(AppColors c) {
    final kitchen = Assets.images.kitchen;
    final line = Border.all(color: c.outline, width: 2.5);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _Tiles(
              wall: c.accentSecondary,
              gap: c.bgSurface.withValues(alpha: 0.18),
            ),
          ),
        ),
        Positioned(
          left: -25,
          top: -30,
          width: 400,
          height: 340,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  c.accentHighlight.withValues(alpha: 0.55),
                  c.accentHighlight.withValues(alpha: 0.5),
                  c.accentHighlight.withValues(alpha: 0),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
          ),
        ),
        Positioned(
          left: 173.5,
          top: 0,
          width: 3,
          height: 20,
          child: ColoredBox(color: c.outline),
        ),
        Positioned(
          left: 126.5,
          top: 16,
          child: kitchen.lamp.svg(width: 97, height: 41),
        ),
        Positioned(
          left: 163,
          top: 42,
          width: 24,
          height: 24,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accentHighlightSoft,
              border: line,
            ),
          ),
        ),
        for (final (x, y, size) in [
          (40.0, 109.0, 14.0),
          (92.0, 118.0, 17.0),
          (61.0, 150.0, 29.0),
          (252.0, 170.0, 23.0),
          (287.0, 140.0, 15.0),
        ])
          Positioned(left: x, top: y, child: _Foam(size)),
        AnimatedBuilder(
          animation: _pig,
          child: Assets.images.pigs.dirty.svg(width: 199, height: 213),
          builder: (_, pig) =>
              Positioned(left: 75.7, top: 137.8 + _pig.value, child: pig!),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 330,
          bottom: 0,
          child: ColoredBox(color: c.accentOrange),
        ),
        Positioned(
          left: -10,
          top: 322,
          width: 370,
          height: 18,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.accentHighlight,
              borderRadius: BorderRadius.circular(9),
              border: line,
            ),
          ),
        ),
        for (final x in [17.0, 129.0, 241.0]) ...[
          Positioned(
            left: x,
            top: 356,
            width: 98,
            height: 98,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.alphaBlend(
                  c.bgSurface.withValues(alpha: 0.17),
                  c.accentOrange,
                ),
                borderRadius: BorderRadius.circular(14),
                border: line,
              ),
            ),
          ),
          Positioned(
            left: x + 31,
            top: 372,
            width: 36,
            height: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.outline,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
        Positioned(
          left: -34,
          top: 192,
          child: kitchen.dishesLeft.svg(width: 176, height: 150),
        ),
        Positioned(
          left: 280,
          top: 203,
          child: kitchen.dishesRight.svg(width: 104, height: 140),
        ),
        Positioned(
          left: 33,
          top: 288,
          child: kitchen.sink.svg(width: 284, height: 78),
        ),
        Positioned(
          left: 206.8,
          top: 115,
          child: ScaleTransition(
            alignment: Alignment.bottomLeft,
            scale: _bubble,
            child: SpeechBubble(LocaleKeys.onboarding_whoBubble.tr()),
          ),
        ),
      ],
    );
  }
}

/// A soap bubble.
class _Foam extends StatelessWidget {
  const _Foam(this.size);

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: const Alignment(-0.45, -0.45),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.bgSurface.withValues(alpha: 0.95),
        border: Border.all(color: c.outline, width: 2),
      ),
      child: FractionallySizedBox(
        widthFactor: 0.3,
        heightFactor: 0.3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.accentSecondarySoft,
          ),
        ),
      ),
    );
  }
}

class _Tiles extends CustomPainter {
  const _Tiles({required this.wall, required this.gap});

  final Color wall;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = wall);
    final paint = Paint()
      ..color = gap
      ..strokeWidth = 2;
    for (var x = 44.0; x < size.width; x += 44) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 44.0; y < size.height; y += 44) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_Tiles old) => old.wall != wall || old.gap != gap;
}
