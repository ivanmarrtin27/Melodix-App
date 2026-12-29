import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/search/search_keys.dart';
import 'package:melodix/features/shell/screen_header.dart';

const String kSearchEmptyValidation = 'Escribe algo para buscar';
const String kSearchNextStepCopy =
    'La búsqueda oficial llegará en el siguiente paso.';
const String kSearchCategoriesTitle = 'Categorías';

/// Browse labels shown on the idle Search tab. UI only; not a live catalog.
const List<SearchCategory> kSearchCategories = [
  SearchCategory(name: 'Pop', accent: Color(0xFF1A8F62)),
  SearchCategory(name: 'Rock', accent: Color(0xFF1F6B52)),
  SearchCategory(name: 'Electrónica', accent: Color(0xFF147A6A)),
  SearchCategory(name: 'Hip hop', accent: Color(0xFF2A6B3A)),
  SearchCategory(name: 'Latina', accent: Color(0xFF3D7A28)),
  SearchCategory(name: 'Indie', accent: Color(0xFF1A5C48)),
  SearchCategory(name: 'Clásica', accent: Color(0xFF245C4E)),
  SearchCategory(name: 'Jazz', accent: Color(0xFF1E5640)),
  SearchCategory(name: 'R&B', accent: Color(0xFF2C6A3C)),
  SearchCategory(name: 'Metal', accent: Color(0xFF1A4A3C)),
];

class SearchCategory {
  const SearchCategory({required this.name, required this.accent});

  final String name;
  final Color accent;
}

enum _SearchFeedback { idle, empty, deferred }

/// Local search UI. Does not call YouTube, Supabase or any catalog API.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  _SearchFeedback _feedback = _SearchFeedback.idle;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _submit() {
    final query = _queryController.text.trim();
    setState(() {
      _feedback = query.isEmpty
          ? _SearchFeedback.empty
          : _SearchFeedback.deferred;
    });
  }

  void _submitCategory(String name) {
    _queryController.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final submitted = _feedback == _SearchFeedback.deferred;

    return Scaffold(
      backgroundColor: MelodixColors.background,
      body: SafeArea(
        child: Padding(
          padding: TabScreenLayout.screenPadding,
          child: ContentEntrance(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScreenHeader(title: 'Buscar'),
                const SizedBox(height: 20),
                TextField(
                  key: SearchKeys.field,
                  controller: _queryController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submit(),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Temas, artistas…',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: MelodixColors.tabMuted,
                    ),
                    filled: true,
                    fillColor: MelodixColors.searchFill,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: MelodixColors.accent,
                        width: 1,
                      ),
                    ),
                  ),
                ),
                if (_feedback == _SearchFeedback.empty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    kSearchEmptyValidation,
                    style: TextStyle(color: Color(0xFFFF8A80), fontSize: 14),
                  ),
                ],
                if (submitted) ...[
                  const SizedBox(height: 28),
                  const _SearchStatus(),
                ],
                const SizedBox(height: 24),
                Expanded(child: _CategoryCatalog(onSelect: _submitCategory)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchStatus extends StatelessWidget {
  const _SearchStatus();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        kSearchNextStepCopy,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: MelodixColors.muted,
          fontSize: 16,
          height: 1.45,
        ),
      ),
    );
  }
}

class _CategoryCatalog extends StatelessWidget {
  const _CategoryCatalog({required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: SearchKeys.categories,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          kSearchCategoriesTitle,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.zero,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.35,
            ),
            itemCount: kSearchCategories.length,
            itemBuilder: (context, index) {
              final category = kSearchCategories[index];
              return _CategoryTile(
                category: category,
                onTap: () => onSelect(category.name),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final SearchCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: SearchKeys.category(category.name),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: MelodixColors.accentWash,
        highlightColor: MelodixColors.accentWash,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MelodixColors.hairline),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                category.accent.withValues(alpha: 0.42),
                MelodixColors.searchFill,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
