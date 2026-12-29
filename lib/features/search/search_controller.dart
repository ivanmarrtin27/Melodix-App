import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:melodix/features/search/search_result.dart';
import 'package:melodix/features/search/youtube_search_client.dart';

enum SearchPhase { idle, loading, results, empty, error }

/// Estado de la pestaña Buscar tras enviar una consulta.
class SearchUiState {
  const SearchUiState({
    this.phase = SearchPhase.idle,
    this.query = '',
    this.results = const [],
    this.message,
  });

  final SearchPhase phase;
  final String query;
  final List<SearchResult> results;
  final String? message;

  bool get isActive => phase != SearchPhase.idle;
}

/// Orquesta la búsqueda contra [YoutubeSearchClient]. No inventa resultados.
class YoutubeSearchController extends Notifier<SearchUiState> {
  int _generation = 0;

  @override
  SearchUiState build() => const SearchUiState();

  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      return;
    }

    final generation = ++_generation;
    state = SearchUiState(phase: SearchPhase.loading, query: query);

    try {
      final results = await ref.read(youtubeSearchClientProvider).search(query);
      if (generation != _generation) {
        return;
      }
      if (results.isEmpty) {
        state = SearchUiState(phase: SearchPhase.empty, query: query);
        return;
      }
      state = SearchUiState(
        phase: SearchPhase.results,
        query: query,
        results: results,
      );
    } on YoutubeSearchException catch (error) {
      if (generation != _generation) {
        return;
      }
      state = SearchUiState(
        phase: SearchPhase.error,
        query: query,
        message: error.message,
      );
    } catch (_) {
      if (generation != _generation) {
        return;
      }
      state = SearchUiState(
        phase: SearchPhase.error,
        query: query,
        message: kSearchNetworkError,
      );
    }
  }

  /// Vuelve al reposo e ignora una respuesta que aún esté en vuelo.
  void reset() {
    _generation++;
    state = const SearchUiState();
  }
}

final searchControllerProvider =
    NotifierProvider<YoutubeSearchController, SearchUiState>(
      YoutubeSearchController.new,
    );
