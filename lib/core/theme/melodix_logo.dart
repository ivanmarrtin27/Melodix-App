import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

/// Marca de Melodix en la app: M verde de nota musical sobre fondo transparente.
class MelodixLogo extends StatelessWidget {
  const MelodixLogo({super.key, this.height = 96});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      MelodixAssets.logo,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Logo de Melodix',
    );
  }
}
