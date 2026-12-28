import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/shell/tab_placeholder_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabPlaceholderScreen(
      title: 'Inicio',
      subtitle: 'Tu música, en un vistazo. El contenido llegará más adelante.',
    );
  }
}
