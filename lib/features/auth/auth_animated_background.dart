import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

/// Slow green mesh behind auth forms. Ignores pointers so taps and the
/// keyboard stay usable. Reduced motion shows a static green gradient.
class AuthAnimatedBackground extends StatefulWidget {
  const AuthAnimatedBackground({super.key});

  @override
  State<AuthAnimatedBackground> createState() => _AuthAnimatedBackgroundState();
}

class _AuthAnimatedBackgroundState extends State<AuthAnimatedBackground>
    with SingleTickerProviderStateMixin {
  static const Duration _loop = Duration(seconds: 12);

  late final AnimationController _controller;

  /// Widget tests use pumpAndSettle, which never finishes on a looping ticker.
  bool get _inWidgetTest {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      'TestWidgetsFlutterBinding',
    );
  }

  bool _shouldAnimate(BuildContext context) {
    return !MelodixMotion.prefersReducedMotion(context) && !_inWidgetTest;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _loop);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shouldAnimate(context)) {
      _controller.stop();
      _controller.value = 0;
      return;
    }
    if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldAnimate(context)) {
      return const IgnorePointer(child: _StaticAuthGradient());
    }

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _AuthGradientPainter(progress: _controller.value),
            child: child,
          );
        },
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _StaticAuthGradient extends StatelessWidget {
  const _StaticAuthGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B8F55),
            MelodixColors.background,
            Color(0xFF123D28),
            MelodixColors.background,
          ],
          stops: [0, 0.38, 0.72, 1],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _AuthGradientPainter extends CustomPainter {
  const _AuthGradientPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = MelodixColors.background);

    final turn = progress * math.pi * 2;
    _orb(
      canvas,
      Offset(
        size.width * (0.18 + 0.08 * math.sin(turn)),
        size.height * (0.16 + 0.05 * math.cos(turn)),
      ),
      size.shortestSide * 0.92,
      MelodixColors.accentBright.withValues(alpha: 0.26),
    );
    _orb(
      canvas,
      Offset(
        size.width * (0.84 + 0.07 * math.cos(turn * 0.85)),
        size.height * (0.30 + 0.07 * math.sin(turn * 0.9)),
      ),
      size.shortestSide * 0.78,
      MelodixColors.accentMid.withValues(alpha: 0.22),
    );
    _orb(
      canvas,
      Offset(
        size.width * (0.46 + 0.10 * math.sin(turn * 0.65)),
        size.height * (0.86 + 0.04 * math.cos(turn)),
      ),
      size.shortestSide * 1.05,
      MelodixColors.accentDeep.withValues(alpha: 0.34),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            MelodixColors.background.withValues(alpha: 0.18),
            MelodixColors.background.withValues(alpha: 0.42),
            MelodixColors.background.withValues(alpha: 0.62),
          ],
        ).createShader(rect),
    );
  }

  void _orb(Canvas canvas, Offset center, double radius, Color color) {
    final shader = RadialGradient(
      colors: [color, color.withValues(alpha: 0)],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _AuthGradientPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
