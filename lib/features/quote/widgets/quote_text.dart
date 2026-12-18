import 'dart:math';
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/material.dart';

import '../../../core/app_motion.dart';
import '../../../core/app_spacing.dart';
import '../../../core/app_text.dart';
import '../../../data/quote.dart';
import '../../../worlds/anime_world.dart';

/// The quote and who says it, vertically centred in the space given.
///
/// Uses the largest quote size that fits, and scrolls if none does.
class QuoteText extends StatelessWidget {
  const QuoteText({
    super.key,
    required this.quote,
    required this.world,
    required this.reveal,
  });

  final Quote quote;
  final AnimeWorld world;

  /// The whole transition, from 0 to 1.
  final Animation<double> reveal;

  static const double _barSpace =
      AppSpacing.md + AppSpacing.accentBarHeight + AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = _fitSize(constraints, scaler);
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
              minWidth: constraints.maxWidth,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AnimatedWords(
                  text: quote.text,
                  style: AppText.quote.copyWith(
                    color: world.text,
                    fontSize: size,
                  ),
                  maxWidth: constraints.maxWidth,
                  reveal: reveal,
                  entrance: world.textEntrance,
                ),
                const SizedBox(height: AppSpacing.md),
                ScaleTransition(
                  scale: reveal.drive(CurveTween(curve: AppMotion.bar)),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: AppSpacing.accentBarWidth,
                    height: AppSpacing.accentBarHeight,
                    color: world.accent,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                FadeTransition(
                  opacity: reveal.drive(CurveTween(curve: AppMotion.character)),
                  child: Text(
                    quote.character,
                    style: AppText.character.copyWith(color: world.text),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _fitSize(BoxConstraints constraints, TextScaler scaler) {
    final width = constraints.maxWidth;
    final name = _measure(quote.character, AppText.character, width, scaler);
    final nameHeight = name.height;
    name.dispose();
    final room = constraints.maxHeight - _barSpace - nameHeight;

    for (final size in AppText.quoteSizes) {
      final style = AppText.quote.copyWith(fontSize: size);
      final painter = _measure(quote.text, style, width, scaler);
      final fits =
          painter.height <= room &&
          painter.computeLineMetrics().length <= AppText.quoteMaxLines &&
          _longestWord(style, scaler) <= width;
      painter.dispose();
      if (fits) return size;
    }

    // Very large system text: scroll, but never split a word across lines.
    final smallest = AppText.quoteSizes.last;
    final word = _longestWord(
      AppText.quote.copyWith(fontSize: smallest),
      scaler,
    );
    return word <= width ? smallest : smallest * width / word * 0.98;
  }

  double _longestWord(TextStyle style, TextScaler scaler) {
    var longest = 0.0;
    for (final word in quote.text.split(' ')) {
      final painter = _measure(word, style, double.infinity, scaler);
      longest = max(longest, painter.width);
      painter.dispose();
    }
    return longest;
  }

  TextPainter _measure(
    String text,
    TextStyle style,
    double maxWidth,
    TextScaler scaler,
  ) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout(maxWidth: maxWidth);
}

/// Text whose words rise into place or are written, one after another.
///
/// The full text is always laid out underneath, so line breaks and screen
/// readers never depend on the animation.
class _AnimatedWords extends StatelessWidget {
  const _AnimatedWords({
    required this.text,
    required this.style,
    required this.maxWidth,
    required this.reveal,
    required this.entrance,
  });

  final String text;
  final TextStyle style;
  final double maxWidth;
  final Animation<double> reveal;
  final TextEntrance entrance;

  @override
  Widget build(BuildContext context) {
    final words = _placeWords(MediaQuery.textScalerOf(context));
    return AnimatedBuilder(
      animation: reveal,
      builder: (context, _) {
        final done = reveal.value >= 1;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              text,
              style: done ? style : style.copyWith(color: Colors.transparent),
            ),
            if (!done)
              for (var i = 0; i < words.length; i++)
                _word(words[i], i, words.length),
          ],
        );
      },
    );
  }

  Widget _word((String, int, Offset) word, int index, int count) {
    final (written, start, offset) = word;
    final label = Text(written, style: style, softWrap: false);
    switch (entrance) {
      case TextEntrance.rise:
        final t = AppMotion.word(index, count).transform(reveal.value);
        return Positioned(
          left: offset.dx,
          top: offset.dy + AppMotion.wordRise * (1 - t),
          child: ExcludeSemantics(
            child: Opacity(opacity: t, child: label),
          ),
        );
      case TextEntrance.snap:
        final start = AppMotion.word(index, count).begin;
        return Positioned(
          left: offset.dx,
          top: offset.dy,
          child: ExcludeSemantics(
            child: Visibility(visible: reveal.value > start, child: label),
          ),
        );
      case TextEntrance.write:
        final t = AppMotion.writtenWord(
          start / text.length,
          (start + written.length) / text.length,
        ).transform(reveal.value);
        return Positioned(
          left: offset.dx,
          top: offset.dy,
          child: ExcludeSemantics(
            child: ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: t,
                child: label,
              ),
            ),
          ),
        );
    }
  }

  List<(String, int, Offset)> _placeWords(TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: maxWidth);
    final words = [
      for (final match in RegExp(r'\S+').allMatches(text))
        (
          match[0]!,
          match.start,
          painter
              .getBoxesForSelection(
                TextSelection(baseOffset: match.start, extentOffset: match.end),
                boxHeightStyle: BoxHeightStyle.max,
              )
              .first
              .toRect()
              .topLeft,
        ),
    ];
    painter.dispose();
    return words;
  }
}
