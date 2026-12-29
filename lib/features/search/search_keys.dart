import 'package:flutter/foundation.dart';

abstract final class SearchKeys {
  static const field = Key('search-field');
  static const clear = Key('search-clear');
  static const categories = Key('search-categories');
  static const loading = Key('search-loading');
  static const error = Key('search-error');
  static const emptyResults = Key('search-empty-results');
  static const results = Key('search-results');

  static Key category(String name) => Key('search-category-$name');

  static Key result(String videoId) => Key('search-result-$videoId');

  static Key resultCover(String videoId) => Key('search-result-cover-$videoId');
}
