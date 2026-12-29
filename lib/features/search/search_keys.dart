import 'package:flutter/foundation.dart';

abstract final class SearchKeys {
  static const field = Key('search-field');
  static const categories = Key('search-categories');

  static Key category(String name) => Key('search-category-$name');
}
