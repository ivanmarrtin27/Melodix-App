import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:melodix/features/search/search_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String kSearchNetworkError = 'No se pudo buscar. Comprueba la conexión.';
const String kSearchGenericError = 'No se pudo buscar. Inténtalo de nuevo.';

/// Fallo de búsqueda con un mensaje ya listo para mostrar en español.
class YoutubeSearchException implements Exception {
  const YoutubeSearchException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Contrato de búsqueda. Los tests inyectan un doble y no tocan la red.
abstract class YoutubeSearchClient {
  Future<List<SearchResult>> search(String query, {int maxResults = 15});
}

/// Llama a la Edge Function `youtube-search`. La clave de YouTube no viaja aquí.
class EdgeYoutubeSearchClient implements YoutubeSearchClient {
  const EdgeYoutubeSearchClient();

  @override
  Future<List<SearchResult>> search(String query, {int maxResults = 15}) async {
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'youtube-search',
        body: {'q': query, 'maxResults': maxResults},
      );
      return parseYoutubeSearchPayload(response.data);
    } on FunctionException catch (error) {
      throw YoutubeSearchException(spanishMessageFromFunctionError(error));
    } on YoutubeSearchException {
      rethrow;
    } catch (_) {
      throw const YoutubeSearchException(kSearchNetworkError);
    }
  }
}

final youtubeSearchClientProvider = Provider<YoutubeSearchClient>((ref) {
  return const EdgeYoutubeSearchClient();
});

/// Lee `{ results: [...] }` de una respuesta correcta.
List<SearchResult> parseYoutubeSearchPayload(Object? data) {
  final map = _asJsonMap(data);
  if (map == null) {
    throw const YoutubeSearchException(kSearchGenericError);
  }
  final rawResults = map['results'];
  if (rawResults is! List) {
    throw const YoutubeSearchException(kSearchGenericError);
  }
  return rawResults
      .map(SearchResult.tryParse)
      .whereType<SearchResult>()
      .toList(growable: false);
}

/// Extrae el `message` en español que envía la Edge Function.
String spanishMessageFromFunctionError(FunctionException error) {
  final fromDetails = _messageFromBody(error.details);
  if (fromDetails != null) {
    return fromDetails;
  }
  if (error is FunctionsFetchException) {
    return kSearchNetworkError;
  }
  return kSearchGenericError;
}

String? _messageFromBody(Object? details) {
  final map = _asJsonMap(details);
  if (map == null) {
    return null;
  }
  final message = map['message'];
  if (message is String && message.trim().isNotEmpty) {
    return message.trim();
  }
  return null;
}

Map<String, dynamic>? _asJsonMap(Object? data) {
  if (data is Map<String, dynamic>) {
    return data;
  }
  if (data is Map) {
    return data.map((key, value) => MapEntry(key.toString(), value));
  }
  if (data is String && data.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(data);
      return _asJsonMap(decoded);
    } catch (_) {
      return null;
    }
  }
  return null;
}
