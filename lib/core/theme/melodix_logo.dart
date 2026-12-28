import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/theme/melodix_theme.dart';

/// In-app Melodix mark: green musical-note M on a transparent background.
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
