import 'package:material_ui/material_ui.dart';
import 'package:melodix/features/shell/tab_placeholder_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabPlaceholderScreen(
      title: 'Buscar',
      subtitle: 'Encuentra temas cuando conectemos la búsqueda oficial.',
    );
  }
}
