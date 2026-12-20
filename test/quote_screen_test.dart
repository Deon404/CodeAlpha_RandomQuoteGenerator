import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/app.dart';
import 'package:kotodama/core/app_motion.dart';
import 'package:kotodama/core/app_text.dart';
import 'package:kotodama/data/quote.dart';
import 'package:kotodama/data/quote_repository.dart';
import 'package:kotodama/features/quote/widgets/character_portrait.dart';
import 'package:kotodama/features/quote/widgets/ink_reveal.dart';
import 'package:kotodama/features/quote/widgets/quote_page.dart';
import 'package:kotodama/worlds/worlds.dart';

class _FakeRepository extends QuoteRepository {
  _FakeRepository(this.quotes);
  final List<Quote> quotes;

  @override
  Future<List<Quote>> load() async => quotes;
}

/// The line below the quote: who says it, and in which anime.
Finder speaker(Quote quote) =>
    find.text('${quote.character} · ${worldFor(quote.anime).title}');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Quote> quotes;

  setUpAll(() async {
    quotes = await QuoteRepository().load();
    // Real glyph widths, so the fit checks mean something.
    final font = FontLoader(AppText.family)
      ..addFont(rootBundle.load('assets/fonts/BarlowCondensed-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/BarlowCondensed-SemiBold.ttf'));
    await font.load();
  });

  Future<void> open(
    WidgetTester tester,
    List<Quote> quotes, {
    Size size = const Size(320, 568),
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      KotodamaApp(
        key: UniqueKey(),
        repository: _FakeRepository(quotes),
        showIntro: false,
      ),
    );
    await _settle(tester);
  }

  Quote shown(WidgetTester tester) =>
      quotes.singleWhere((q) => find.text(q.text).evaluate().isNotEmpty);

  testWidgets('shows quote, character and anime on open and on every tap', (
    tester,
  ) async {
    await open(tester, quotes);
    final seen = <String>{};
    for (var i = 0; i < quotes.length; i++) {
      final quote = shown(tester);
      seen.add(quote.id);
      expect(speaker(quote), findsOneWidget);
      await tester.tap(find.text('New Quote'));
      await _settle(tester);
      expect(shown(tester).id, isNot(quote.id));
    }
    expect(seen, hasLength(quotes.length));
  });

  testWidgets('every quote fits a small phone without scrolling', (
    tester,
  ) async {
    for (final quote in quotes) {
      await open(tester, [quote]);
      expect(tester.takeException(), isNull, reason: quote.id);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.maxScrollExtent, 0, reason: quote.id);
    }
  });

  testWidgets('nothing is cut off at 200% text size', (tester) async {
    const screen = Rect.fromLTWH(0, 0, 320, 568);
    for (final quote in quotes) {
      await open(tester, [quote], textScale: 2);
      expect(tester.takeException(), isNull, reason: quote.id);

      final button = tester.getRect(find.byType(FilledButton));
      expect(screen.expandToInclude(button), screen, reason: quote.id);

      await tester.ensureVisible(speaker(quote));
      await tester.pump();
      final name = tester.getRect(speaker(quote));
      expect(name.bottom, lessThanOrEqualTo(button.top), reason: quote.id);
      expect(name.right, lessThanOrEqualTo(320), reason: quote.id);
    }
  });

  testWidgets('status bar icons are light or dark like the text', (
    tester,
  ) async {
    for (final quote in quotes) {
      await open(tester, [quote]);
      final style = tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .value;
      final lightText = worldFor(quote.anime).text.computeLuminance() > 0.5;
      expect(
        style.statusBarIconBrightness,
        lightText ? Brightness.light : Brightness.dark,
        reason: quote.id,
      );
    }
  });

  testWidgets('20 fast taps leave one clean quote on screen', (tester) async {
    await open(tester, quotes);
    for (final gap in [30, 170, 1450, 1800]) {
      for (var i = 0; i < 20; i++) {
        await tester.tap(find.text('New Quote'));
        await tester.pump(Duration(milliseconds: gap));
        expect(tester.takeException(), isNull, reason: 'gap $gap, tap $i');
      }
      await _settle(tester);
      final quote = shown(tester); // Fails if two quotes are still there.
      expect(speaker(quote), findsOneWidget);
      expect(find.byType(QuotePage), findsOneWidget);
    }
  });

  testWidgets('taps wait for the ink, then work before the words finish', (
    tester,
  ) async {
    await open(tester, quotes);
    final button = find.text('New Quote');
    String incoming() =>
        tester.widgetList<QuotePage>(find.byType(QuotePage)).last.quote.id;

    await tester.tap(button);
    await tester.pump();
    final second = incoming();

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.tap(button);
    await tester.pump();
    expect(incoming(), second, reason: 'ink still spreading');

    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(button);
    await tester.pump();
    expect(incoming(), isNot(second), reason: 'screen already covered');
    await _settle(tester);
  });

  testWidgets('an accepted tap gives a light haptic', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    await open(tester, quotes);
    await tester.tap(find.text('New Quote'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('New Quote'));
    await _settle(tester);
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('words do not jump to another line when they settle', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 411.0]) {
      for (final quote in quotes) {
        await open(tester, [quote], size: Size(width, 800));
        final settled = tester.getRect(find.text(quote.text));

        await tester.tap(find.text('New Quote'));
        await tester.pump();
        await tester.pump(
          AppMotion.transition - const Duration(milliseconds: 1),
        );
        final last = find.text(quote.text.split(' ').last).last;
        expect(
          tester.getRect(last).bottom,
          moreOrLessEquals(settled.bottom, epsilon: 1),
          reason: '${quote.id} at $width',
        );
        await _settle(tester);
      }
    }
  });

  testWidgets('with a portrait, every quote still fits a small phone', (
    tester,
  ) async {
    for (final quote in quotes) {
      // Independent of whether the images are on this computer.
      await open(tester, [_withPortrait(quote)]);
      expect(tester.takeException(), isNull, reason: quote.id);
      expect(find.byType(CharacterPortrait), findsOneWidget);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.maxScrollExtent, 0, reason: quote.id);
      expect(
        tester.getRect(find.byType(CharacterPortrait)).bottom,
        lessThan(tester.getRect(find.text(quote.text)).top),
        reason: quote.id,
      );
    }
  });

  testWidgets('no portrait without an image or with very large text', (
    tester,
  ) async {
    await open(tester, [quotes.first.withoutPortrait()]);
    expect(find.byType(CharacterPortrait), findsNothing);

    await open(tester, [_withPortrait(quotes.first)], textScale: 2);
    expect(find.byType(CharacterPortrait), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion cross-fades in 200 ms, with no ink', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await open(tester, quotes);
    final first = shown(tester);

    await tester.tap(find.text('New Quote'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(InkReveal), findsNothing);
    final pages = tester.widgetList<QuotePage>(find.byType(QuotePage));
    expect(pages, hasLength(2), reason: 'half way, both are visible');
    expect(pages.last.reveal.value, 1, reason: 'words do not rise');

    await tester.pump(const Duration(milliseconds: 110));
    await tester.pump();
    expect(find.byType(QuotePage), findsOneWidget);
    expect(shown(tester).id, isNot(first.id));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('20 fast taps are safe with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await open(tester, quotes);
    for (var i = 0; i < 20; i++) {
      await tester.tap(find.text('New Quote'));
      await tester.pump(const Duration(milliseconds: 130));
      expect(tester.takeException(), isNull);
    }
    await _settle(tester);
    expect(find.byType(QuotePage), findsOneWidget);
  });
}

/// The background loops for ever, so `pumpAndSettle` would never return.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(AppMotion.transition);
  await tester.pump();
}

Quote _withPortrait(Quote quote) => Quote(
  id: quote.id,
  anime: quote.anime,
  character: quote.character,
  text: quote.text,
  portrait: 'not_a_real_file',
);
