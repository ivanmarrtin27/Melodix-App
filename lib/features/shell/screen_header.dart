import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

/// Espaciado compartido de las pantallas de pestaña con sesión.
abstract final class TabScreenLayout {
  static const double horizontalPadding = 20;
  static const double topPadding = 20;
  static const double bottomPadding = 16;

  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(
    horizontalPadding,
    topPadding,
    horizontalPadding,
    bottomPadding,
  );
}

/// Título grande alineado a la izquierda que usan Inicio, Buscar, Biblioteca y Perfil.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFF3FFF8), Color(0xFFD8FFE9)],
              stops: [0.0, 0.62, 1.0],
            ).createShader(bounds);
          },
          child: Text(title, style: MelodixText.largeTitle),
        ),
        const SizedBox(height: 10),
        const _TitleAccent(),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Text(subtitle!, style: MelodixText.subtitle),
        ],
      ],
    );
  }
}

/// Subrayado verde corto que va bajo el título grande.
class _TitleAccent extends StatelessWidget {
  const _TitleAccent();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        gradient: const LinearGradient(
          colors: [MelodixColors.accentBright, MelodixColors.accentMid],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x553DFF8A),
            blurRadius: 8,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
