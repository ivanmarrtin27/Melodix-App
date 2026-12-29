import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/melodix_motion.dart';

/// Respuesta sutil al pulsar acciones principales. No roba los toques de [child].
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MelodixMotion.prefersReducedMotion(context);
    final duration = MelodixMotion.durationOf(context, MelodixMotion.fast);
    final scale = (!reduce && _pressed) ? 0.97 : 1.0;
    final opacity = (!reduce && _pressed) ? 0.92 : 1.0;

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: scale,
        duration: duration,
        curve: MelodixMotion.curve,
        child: AnimatedOpacity(
          opacity: opacity,
          duration: duration,
          curve: MelodixMotion.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
