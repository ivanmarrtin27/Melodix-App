import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/shell/screen_header.dart';

class TabPlaceholderScreen extends StatelessWidget {
  const TabPlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: SafeArea(
        child: Padding(
          padding: TabScreenLayout.screenPadding,
          child: ContentEntrance(
            child: ScreenHeader(title: title, subtitle: subtitle),
          ),
        ),
      ),
    );
  }
}
