import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _animeIds = {
  'death_note',
  'one_punch_man',
  'solo_leveling',
  'mob_psycho',
  'parasyte',
  'jujutsu_kaisen',
  'demon_slayer',
  'naruto',
  'one_piece',
};

const _quotesPerAnime = 6;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Map<String, dynamic>> quotes;

  setUpAll(() async {
    final raw = await rootBundle.loadString('assets/data/quotes.json');
    quotes = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  });

  test('every field is filled in', () {
    for (final quote in quotes) {
      for (final key in [
        'id',
        'anime',
        'character',
        'portrait',
        'text',
        'source',
      ]) {
        final value = quote[key];
        expect(value, isA<String>(), reason: '${quote['id']}: $key');
        expect(
          (value as String).trim(),
          isNotEmpty,
          reason: '${quote['id']}: $key',
        );
      }
    }
  });

  test('ids and texts are unique', () {
    expect(quotes.map((q) => q['id']).toSet(), hasLength(quotes.length));
    expect(quotes.map((q) => q['text']).toSet(), hasLength(quotes.length));
  });

  test('each known anime has the same number of quotes', () {
    final counts = <String, int>{};
    for (final quote in quotes) {
      counts.update(quote['anime'] as String, (n) => n + 1, ifAbsent: () => 1);
    }
    expect(counts, {for (final id in _animeIds) id: _quotesPerAnime});
  });

  test('texts are 140 characters or fewer', () {
    for (final quote in quotes) {
      expect(
        (quote['text'] as String).length,
        lessThanOrEqualTo(140),
        reason: '${quote['id']}',
      );
    }
  });
}
