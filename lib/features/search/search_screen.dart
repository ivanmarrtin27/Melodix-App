import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melodix/core/motion/fade_slide.dart';
import 'package:melodix/core/theme/melodix_theme.dart';
import 'package:melodix/features/search/search_controller.dart';
import 'package:melodix/features/search/search_keys.dart';
import 'package:melodix/features/search/search_result.dart';
import 'package:melodix/features/shell/screen_header.dart';

const String kSearchEmptyValidation = 'Escribe algo para buscar';
const String kSearchEmptyResultsCopy = 'No hay resultados para esta búsqueda.';
const String kSearchCategoriesTitle = 'Categorías';

/// Etiquetas de exploración de la pestaña Buscar en reposo. Solo UI; no es un catálogo en vivo.
/// Cada color está oscurecido para que el nombre en blanco tenga contraste sobre el fondo oscuro.
const List<SearchCategory> kSearchCategories = [
  SearchCategory(name: 'Pop', accent: Color(0xFFC2185B)),
  SearchCategory(name: 'Rock', accent: Color(0xFFC62828)),
  SearchCategory(name: 'Electrónica', accent: Color(0xFF007A86)),
  SearchCategory(name: 'Hip hop', accent: Color(0xFFB45309)),
  SearchCategory(name: 'Latina', accent: Color(0xFFC2410C)),
  SearchCategory(name: 'Indie', accent: Color(0xFF7B1FA2)),
  SearchCategory(name: 'Clásica', accent: Color(0xFF8A6A14)),
  SearchCategory(name: 'Jazz', accent: Color(0xFF0D47A1)),
  SearchCategory(name: 'R&B', accent: Color(0xFFBE3D6E)),
  SearchCategory(name: 'Metal', accent: Color(0xFF546E7A)),
];

class SearchCategory {
  const SearchCategory({required this.name, required this.accent});

  final String name;
  final Color accent;
}

/// Pestaña Buscar: categorías en reposo y resultados de la Edge Function al enviar.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  bool _showEmptyValidation = false;

  @override
  void initState() {
    super.initState();
    _queryController.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _queryController.removeListener(_onQueryChanged);
    _queryController.dispose();
    super.dispose();
  }

  /// Hay texto en el campo (también espacios). La cruceta aparece en ese caso.
  bool get _hasQueryText => _queryController.text.isNotEmpty;

  void _onQueryChanged() {
    if (_queryController.text.trim().isNotEmpty && _showEmptyValidation) {
      _showEmptyValidation = false;
    }
    // Reconstruye también para mostrar u ocultar la cruceta al escribir.
    setState(() {});
  }

  /// Vacía la consulta y vuelve al reposo: categorías otra vez visibles.
  void _clearQuery() {
    _queryController.clear();
    ref.read(searchControllerProvider.notifier).reset();
    setState(() => _showEmptyValidation = false);
  }

  void _submit() {
    final query = _queryController.text.trim();
    if (query.isEmpty) {
      setState(() => _showEmptyValidation = true);
      return;
    }
    setState(() => _showEmptyValidation = false);
    ref.read(searchControllerProvider.notifier).search(query);
  }

  void _submitCategory(String name) {
    _queryController.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    _submit();
  }

  void _openResult(SearchResult result) {
    context.push('/watch/${result.videoId}', extra: result);
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchControllerProvider);
    final searching = search.isActive;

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
                    suffixIcon: _hasQueryText
                        ? _ClearSearchButton(onPressed: _clearQuery)
                        : null,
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
                if (_showEmptyValidation) ...[
                  const SizedBox(height: 12),
                  const Text(
                    kSearchEmptyValidation,
                    style: TextStyle(color: Color(0xFFFF8A80), fontSize: 14),
                  ),
                ],
                if (searching) ...[
                  const SizedBox(height: 28),
                  Expanded(
                    child: _SearchBody(state: search, onOpen: _openResult),
                  ),
                ] else ...[
                  const SizedBox(height: 24),
                  Expanded(child: _CategoryCatalog(onSelect: _submitCategory)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cruceta atenuada para vaciar el campo. Solo se muestra si hay texto.
class _ClearSearchButton extends StatelessWidget {
  const _ClearSearchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: SearchKeys.clear,
      tooltip: 'Borrar búsqueda',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: MelodixColors.tabMuted,
        shape: const CircleBorder(),
        overlayColor: MelodixColors.accentWash,
        tapTargetSize: MaterialTapTargetSize.padded,
        minimumSize: const Size(40, 40),
      ),
      icon: const Icon(Icons.close_rounded, size: 20),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody({required this.state, required this.onOpen});

  final SearchUiState state;
  final ValueChanged<SearchResult> onOpen;

  @override
  Widget build(BuildContext context) {
    switch (state.phase) {
      case SearchPhase.idle:
        return const SizedBox.shrink();
      case SearchPhase.loading:
        return const _SearchLoading();
      case SearchPhase.empty:
        return const _SearchMessage(
          key: SearchKeys.emptyResults,
          text: kSearchEmptyResultsCopy,
        );
      case SearchPhase.error:
        return _SearchMessage(
          key: SearchKeys.error,
          text: state.message ?? 'No se pudo buscar. Inténtalo de nuevo.',
          isError: true,
        );
      case SearchPhase.results:
        return _SearchResults(results: state.results, onOpen: onOpen);
    }
  }
}

class _SearchLoading extends StatelessWidget {
  const _SearchLoading();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(top: 24),
        child: CircularProgressIndicator(key: SearchKeys.loading),
      ),
    );
  }
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({super.key, required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isError ? const Color(0xFFFF8A80) : MelodixColors.muted,
            fontSize: 16,
            height: 1.45,
          ),
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.results, required this.onOpen});

  final List<SearchResult> results;
  final ValueChanged<SearchResult> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: SearchKeys.results,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 2),
      itemBuilder: (context, index) {
        final result = results[index];
        return _SearchResultTile(result: result, onTap: () => onOpen(result));
      },
    );
  }
}

/// Fila de pista al estilo Spotify: portada cuadrada, nombre y artista.
class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.result, required this.onTap});

  final SearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: SearchKeys.result(result.videoId),
        onTap: onTap,
        overlayColor: const WidgetStatePropertyAll(MelodixColors.accentWash),
        child: Padding(
          // Altura cómoda sobre la portada de 56, como una fila de Spotify.
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              _ResultCover(videoId: result.videoId, url: result.thumbnailUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.channelTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: MelodixColors.tabMuted,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Portada cuadrada: recorta la miniatura 16:9 de YouTube a un álbum.
class _ResultCover extends StatelessWidget {
  const _ResultCover({required this.videoId, required this.url});

  final String videoId;
  final String? url;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: MelodixColors.searchFill,
      child: const Center(
        child: Icon(Icons.music_note, color: MelodixColors.tabMuted, size: 22),
      ),
    );

    return ClipRRect(
      key: SearchKeys.resultCover(videoId),
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: _size,
        height: _size,
        child: url == null
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                width: _size,
                height: _size,
                errorBuilder: (_, _, _) => placeholder,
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return _CategoryGrid(
                constraints: constraints,
                onSelect: onSelect,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.constraints, required this.onSelect});

  final BoxConstraints constraints;
  final ValueChanged<String> onSelect;

  static const double _spacing = 10;
  static const double _minTileHeight = 78;
  static const double _wideBreakpoint = 560;

  @override
  Widget build(BuildContext context) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final columns = width >= _wideBreakpoint ? 3 : 2;
    final rows = (kSearchCategories.length / columns).ceil();
    final fittedHeight = rows == 0
        ? _minTileHeight
        : (height - _spacing * (rows - 1)) / rows;
    final tileHeight = fittedHeight >= _minTileHeight
        ? fittedHeight
        : _minTileHeight;
    final canFit = fittedHeight >= _minTileHeight - 0.5;
    final tileWidth = (width - _spacing * (columns - 1)) / columns;
    final aspectRatio = tileHeight <= 0 ? 1.0 : tileWidth / tileHeight;

    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: canFit
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: _spacing,
        crossAxisSpacing: _spacing,
        childAspectRatio: aspectRatio <= 0 ? 1 : aspectRatio,
      ),
      itemCount: kSearchCategories.length,
      itemBuilder: (context, index) {
        final category = kSearchCategories[index];
        return _CategoryTile(
          category: category,
          onTap: () => onSelect(category.name),
        );
      },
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
        splashColor: const Color(0x33FFFFFF),
        highlightColor: const Color(0x1AFFFFFF),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MelodixColors.hairline),
            // Campo plano del color del género, sin dibujos ni degradados claros.
            color: category.accent,
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 16),
              // Encaja nombres largos (Electrónica) sin recortar en teselas estrechas.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  category.name,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.35,
                    height: 1.12,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
