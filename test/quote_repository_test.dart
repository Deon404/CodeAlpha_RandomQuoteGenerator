import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/data/quote_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the bundled quotes', () async {
    final quotes = await QuoteRepository().load();

    expect(quotes, isNotEmpty);
    final ryuk = quotes.firstWhere((q) => q.id == 'death_note_01');
    expect(ryuk.anime, 'death_note');
    expect(ryuk.character, 'Ryuk');
    expect(ryuk.text, isNotEmpty);
  });
}
