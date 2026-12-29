import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/pressable_scale.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/auth/auth_controller.dart';

/// Nota pequeña de desarrollo. No bloquea el acceso.
const String kGoogleDevAdminNote = 'En desarrollo, Google entra como admin.';

/// Abre la sesión mock admin. Sin OAuth, sin `google_sign_in` y sin red.
void signInWithGoogleDevShortcut(WidgetRef ref) {
  ref.read(authControllerProvider.notifier).signInAsDemoAdmin();
}

/// Botón de Google solo visual. En desarrollo llama al atajo mock admin.
/// No inicia OAuth ni usa el paquete `google_sign_in`.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          disabledBackgroundColor: const Color(0xFFE8E8E8),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const GoogleGMark(size: 20),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Divider(color: Color(0xFF2A2A2A), thickness: 1);
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: line),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'o',
              style: TextStyle(color: MelodixColors.muted, fontSize: 13),
            ),
          ),
          Expanded(child: line),
        ],
      ),
    );
  }
}

/// G multicolor dibujada en local. Sin assets ni red.
class GoogleGMark extends StatelessWidget {
  const GoogleGMark({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  static const Color _blue = Color(0xFF4285F4);
  static const Color _red = Color(0xFFEA4335);
  static const Color _yellow = Color(0xFFFBBC05);
  static const Color _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final stroke = side * 0.22;
    final radius = (side - stroke) / 2;
    final center = Offset(side / 2, side / 2);
    final oval = Rect.fromCircle(center: center, radius: radius);

    Paint ring(Color color) {
      return Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..isAntiAlias = true;
    }

    // En sentido horario desde justo debajo de la abertura este.
    canvas.drawArc(oval, 0.18, 1.22, false, ring(_blue));
    canvas.drawArc(oval, 1.40, 1.28, false, ring(_green));
    canvas.drawArc(oval, 2.68, 1.42, false, ring(_yellow));
    canvas.drawArc(oval, 4.10, 1.55, false, ring(_red));

    final bar = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        center.dx - stroke * 0.08,
        center.dy - stroke / 2,
        radius + stroke * 0.62,
        stroke,
      ),
      Radius.circular(stroke / 5),
    );
    canvas.drawRRect(
      bar,
      Paint()
        ..color = _blue
        ..isAntiAlias = true,
    );

    // Mantener la abertura de la G a la derecha del anillo.
    canvas.drawArc(oval, -0.22, 0.40, false, ring(Colors.white));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
