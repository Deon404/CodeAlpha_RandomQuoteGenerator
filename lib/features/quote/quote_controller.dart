import 'package:flutter/foundation.dart';

import '../../data/quote.dart';
import '../../data/quote_deck.dart';
import '../../data/quote_repository.dart';

class QuoteController extends ChangeNotifier {
  QuoteController(this._repository);

  final QuoteRepository _repository;
  QuoteDeck? _deck;
  Quote? _quote;
  bool _disposed = false;

  /// Null until the first call to [next] after loading.
  Quote? get quote => _quote;

  Future<void> load() async {
    final quotes = await _repository.load();
    if (_disposed) return;
    _deck = QuoteDeck(quotes);
  }

  void next() {
    final deck = _deck;
    if (deck == null || _disposed) return;
    _quote = deck.draw();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
