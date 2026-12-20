import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/app.dart';
import 'package:kotodama/data/quote.dart';
import 'package:kotodama/data/quote_repository.dart';
import 'package:kotodama/features/intro/intro_motion.dart';
import 'package:kotodama/features/intro/logo_intro.dart';
import 'package:kotodama/features/quote/widgets/quote_page.dart';

class _FakeRepository extends QuoteRepository {
  _FakeRepository(this.quotes);
  final List<Quote> quotes;

  @override
  Future<List<Quote>> load() async => quotes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Quote> quotes;
  setUpAll(() async => quotes = await QuoteRepository().load());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(KotodamaApp(repository: _FakeRepository(quotes)));
    await tester.pump();
  }

  testWidgets('plays once, then leaves the first quote on screen', (
    tester,
  ) async {
    await open(tester);
    for (var ms = 0; ms < IntroMotion.revealAt - 100; ms += 100) {
      expect(find.byType(LogoIntro), findsOneWidget);
      expect(find.byType(QuotePage), findsNothing);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.byType(QuotePage), findsOneWidget);
    expect(find.byType(LogoIntro), findsOneWidget, reason: 'still burning');

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(LogoIntro), findsNothing);
    expect(find.byType(QuotePage), findsOneWidget);
  });

  testWidgets('a tap skips to the fire', (tester) async {
    await open(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump(
      const Duration(
        milliseconds: IntroMotion.total - IntroMotion.burnStart + 50,
      ),
    );
    await tester.pump();
    expect(find.byType(LogoIntro), findsNothing);
    expect(find.byType(QuotePage), findsOneWidget);
  });

  testWidgets('is left out with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester);
    await tester.pump();
    await tester.pump();
    expect(find.byType(LogoIntro), findsNothing);
    expect(find.byType(QuotePage), findsOneWidget);
  });
}
