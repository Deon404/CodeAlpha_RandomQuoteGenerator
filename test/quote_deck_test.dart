import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/data/quote.dart';
import 'package:kotodama/data/quote_deck.dart';

List<Quote> _quotes(Map<String, int> perAnime) => [
  for (final MapEntry(key: anime, value: count) in perAnime.entries)
    for (var i = 0; i < count; i++)
      Quote(id: '${anime}_$i', anime: anime, character: 'c', text: 't'),
];

void main() {
  final quotes = _quotes({'a': 3, 'b': 3, 'c': 3});

  test('every quote comes once per bag, over many bags', () {
    for (var seed = 0; seed < 200; seed++) {
      final deck = QuoteDeck(quotes, random: Random(seed));
      for (var bag = 0; bag < 4; bag++) {
        final ids = {for (var i = 0; i < quotes.length; i++) deck.draw().id};
        expect(ids, hasLength(quotes.length), reason: 'seed $seed, bag $bag');
      }
    }
  });

  test('never the same quote twice in a row, including across a refill', () {
    for (final set in [
      quotes,
      _quotes({'a': 2}),
      _quotes({'a': 5, 'b': 1}),
    ]) {
      for (var seed = 0; seed < 200; seed++) {
        final deck = QuoteDeck(set, random: Random(seed));
        var last = deck.draw();
        for (var i = 0; i < set.length * 4; i++) {
          final next = deck.draw();
          expect(next.id, isNot(last.id), reason: 'seed $seed, draw $i');
          last = next;
        }
      }
    }
  });

  test('the anime changes whenever the bag still has another one', () {
    for (var seed = 0; seed < 200; seed++) {
      final deck = QuoteDeck(quotes, random: Random(seed));
      var left = <Quote>[];
      Quote? last;
      for (var i = 0; i < quotes.length * 4; i++) {
        if (left.isEmpty) left = [...quotes];
        final hadOther = left.any((q) => q.anime != last?.anime);
        final next = deck.draw();
        if (hadOther) {
          expect(next.anime, isNot(last?.anime), reason: 'seed $seed, draw $i');
        }
        left.removeWhere((q) => q.id == next.id);
        last = next;
      }
    }
  });

  test('the first quote varies between app opens', () {
    final firsts = {
      for (var seed = 0; seed < 50; seed++)
        QuoteDeck(quotes, random: Random(seed)).draw().id,
    };
    expect(firsts.length, greaterThan(3));
  });

  test('a one-quote deck keeps working', () {
    final deck = QuoteDeck(_quotes({'a': 1}));
    expect([deck.draw().id, deck.draw().id], ['a_0', 'a_0']);
  });
}
