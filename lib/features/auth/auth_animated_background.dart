import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

/// Malla verde lenta detrás de los formularios de acceso. Ignora punteros para que toques y el
/// teclado sigan usables. Con movimiento reducido se muestra un degradado verde estático.
///
/// El bucle no se detiene mientras este widget es visible, salvo con movimiento
/// reducido o en tests de widgets (`pumpAndSettle` no puede terminar con un ticker que se repite).
class AuthAnimatedBackground extends StatefulWidget {
  const AuthAnimatedBackground({super.key});

  @override
  State<AuthAnimatedBackground> createState() => _AuthAnimatedBackgroundState();
}

class _AuthAnimatedBackgroundState extends State<AuthAnimatedBackground>
    with SingleTickerProviderStateMixin {
  static const Duration _loop = Duration(seconds: 12);

  late final AnimationController _controller;

  /// Los tests de widgets usan pumpAndSettle, que nunca termina con un ticker en bucle.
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
      child: RepaintBoundary(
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
            Color(0xFF147A4A),
            MelodixColors.background,
            Color(0xFF0E5C38),
            MelodixColors.background,
          ],
          stops: [0, 0.28, 0.62, 1],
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

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0E4A30).withValues(alpha: 0.85),
            MelodixColors.background,
            const Color(0xFF0B3A26).withValues(alpha: 0.70),
            MelodixColors.background,
          ],
          stops: const [0, 0.34, 0.68, 1],
        ).createShader(rect),
    );

    final turn = progress * math.pi * 2;
    _orb(
      canvas,
      Offset(
        size.width * (0.18 + 0.08 * math.sin(turn)),
        size.height * (0.14 + 0.05 * math.cos(turn)),
      ),
      size.shortestSide * 0.58,
      MelodixColors.accentBright.withValues(alpha: 0.52),
    );
    _orb(
      canvas,
      Offset(
        size.width * (0.86 + 0.06 * math.cos(turn * 0.85)),
        size.height * (0.28 + 0.06 * math.sin(turn * 0.9)),
      ),
      size.shortestSide * 0.48,
      MelodixColors.accent.withValues(alpha: 0.42),
    );
    _orb(
      canvas,
      Offset(
        size.width * (0.42 + 0.09 * math.sin(turn * 0.65)),
        size.height * (0.88 + 0.04 * math.cos(turn)),
      ),
      size.shortestSide * 0.62,
      MelodixColors.accentMid.withValues(alpha: 0.46),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.05,
          colors: [
            MelodixColors.background.withValues(alpha: 0.42),
            MelodixColors.background.withValues(alpha: 0.10),
            Colors.transparent,
          ],
          stops: const [0, 0.46, 1],
        ).createShader(rect),
    );
  }

  /// Caída rápida para que el orbe siga siendo un disco legible en vez de un velo borroso.
  void _orb(Canvas canvas, Offset center, double radius, Color color) {
    final shader = RadialGradient(
      colors: [
        color,
        color.withValues(alpha: color.a * 0.55),
        color.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.38, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _AuthGradientPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
