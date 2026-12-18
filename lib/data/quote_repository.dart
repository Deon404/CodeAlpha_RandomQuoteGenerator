import 'dart:convert';

import 'package:flutter/services.dart';

import 'quote.dart';

class QuoteRepository {
  QuoteRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const _path = 'assets/data/quotes.json';

  static String portraitPath(String? name) => 'assets/characters/$name.png';

  final AssetBundle _bundle;

  Future<List<Quote>> load() async {
    final json = jsonDecode(await _bundle.loadString(_path)) as List;
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final assets = manifest.listAssets().toSet();
    return [
      for (final item in json)
        _checkPortrait(Quote.fromJson(item as Map<String, dynamic>), assets),
    ];
  }

  /// The images are not in Git, so a fresh copy of the project has none.
  Quote _checkPortrait(Quote quote, Set<String> assets) =>
      assets.contains(portraitPath(quote.portrait))
      ? quote
      : quote.withoutPortrait();
}
