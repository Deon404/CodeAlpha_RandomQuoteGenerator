import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/app.dart';
import 'package:kotodama/core/app_sound.dart';
import 'package:kotodama/data/quote.dart';
import 'package:kotodama/data/quote_repository.dart';
import 'package:kotodama/features/intro/intro_motion.dart';

class _FakeRepository extends QuoteRepository {
  _FakeRepository(this.quotes);
  final List<Quote> quotes;

  @override
  Future<List<Quote>> load() async => quotes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Quote> quotes;
  late List<String> played;
  setUpAll(() async => quotes = await QuoteRepository().load());
  setUp(() {
    played = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppSound.channel, (call) async {
          played.add((call.arguments as Map)['name'] as String);
          return null;
        });
  });

  Future<void> open(WidgetTester tester, {required bool intro}) async {
    await tester.pumpWidget(
      KotodamaApp(repository: _FakeRepository(quotes), showIntro: intro),
    );
    await tester.pump();
  }

  test('every sound has a file that SoundPool can hold', () {
    for (final sound in AppSound.values) {
      final file = File('assets/sounds/${sound.name}.wav');
      expect(file.existsSync(), isTrue, reason: sound.name);
      expect(file.lengthSync(), lessThan(1 << 20), reason: sound.name);
    }
  });

  testWidgets('the intro plays each sound once, in order', (tester) async {
    await open(tester, intro: true);
    for (var ms = 0; ms < IntroMotion.total + 200; ms += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(played, [for (final s in IntroMotion.sounds) s.sound.name]);
  });

  testWidgets('a skipped intro only plays the blade', (tester) async {
    await open(tester, intro: true);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(played, ['slash']);
  });

  testWidgets('an accepted tap makes one sound, an ignored one none', (
    tester,
  ) async {
    await open(tester, intro: false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(played, isEmpty);
    await tester.tap(find.text('New Quote'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('New Quote'));
    await tester.pump(const Duration(seconds: 3));
    expect(played, ['tap']);
  });
}
