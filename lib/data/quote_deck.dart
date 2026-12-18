import 'dart:math';

import 'quote.dart';

/// A shuffle bag: every quote is drawn once before any is drawn again.
///
/// Each draw comes from a different anime than the last one whenever the bag
/// still has one, and the same quote never comes twice in a row.
class QuoteDeck {
  QuoteDeck(List<Quote> quotes, {Random? random})
    : assert(quotes.isNotEmpty, 'A deck needs at least one quote'),
      _quotes = List.unmodifiable(quotes),
      _random = random ?? Random();

  final List<Quote> _quotes;
  final Random _random;
  final List<Quote> _bag = [];
  Quote? _last;

  Quote draw() {
    if (_bag.isEmpty) _bag.addAll([..._quotes]..shuffle(_random));
    var index = _bag.indexWhere((quote) => quote.anime != _last?.anime);
    if (index == -1) {
      index = _bag.indexWhere((quote) => quote.id != _last?.id);
    }
    // Only a one-quote deck has nothing else to offer.
    return _last = _bag.removeAt(max(index, 0));
  }
}
