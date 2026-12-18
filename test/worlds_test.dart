import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/data/quote_repository.dart';
import 'package:kotodama/features/quote/widgets/world_background.dart';
import 'package:kotodama/worlds/worlds.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('text and buttons pass WCAG AA in every world', () {
    for (final world in worlds) {
      // The kanji sits behind the words, so check on top of it too.
      final onKanji = Color.alphaBlend(
        world.text.withValues(alpha: WorldBackground.kanjiOpacity),
        world.background,
      );
      final pairs = {
        'text': _contrast(world.text, world.background),
        'text on kanji': _contrast(world.text, onKanji),
        'muted': _contrast(world.muted, world.background),
        'muted on kanji': _contrast(world.muted, onKanji),
        'button': _contrast(world.onAccent, world.accent),
      };
      pairs.forEach((name, ratio) {
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${world.id}: $name is ${ratio.toStringAsFixed(2)}',
        );
      });
    }
  });

  test('worlds are unique and cover every quote', () async {
    final ids = worlds.map((w) => w.id).toSet();
    expect(ids, hasLength(9));
    expect(worlds.map((w) => w.kanji).toSet(), hasLength(9));
    final quotes = await QuoteRepository().load();
    expect(quotes.map((q) => q.anime).toSet(), ids);
  });

  test('the bundled font has every kanji', () async {
    final data = await rootBundle.load('assets/fonts/DelaGothicOne-Subset.ttf');
    final characters = _fontCharacters(data);
    for (final world in worlds) {
      expect(characters, contains(world.kanji.runes.single), reason: world.id);
    }
  });
}

/// Characters listed in the font's format 4 cmap table.
Set<int> _fontCharacters(ByteData font) {
  for (var i = 0; i < font.getUint16(4); i++) {
    final record = 12 + i * 16;
    if (font.getUint32(record) != 0x636D6170) continue; // 'cmap'
    final cmap = font.getUint32(record + 8);
    for (var t = 0; t < font.getUint16(cmap + 2); t++) {
      final table = cmap + font.getUint32(cmap + 4 + t * 8 + 4);
      if (font.getUint16(table) != 4) continue;
      final segments = font.getUint16(table + 6) ~/ 2;
      return {
        for (var s = 0; s < segments; s++)
          for (
            var c = font.getUint16(table + 16 + (segments + s) * 2);
            c <= font.getUint16(table + 14 + s * 2);
            c++
          )
            c,
      };
    }
  }
  return {};
}
