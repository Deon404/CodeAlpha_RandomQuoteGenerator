import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/app_motion.dart';
import '../../../core/app_spacing.dart';
import '../../../core/app_text.dart';
import '../../../data/quote.dart';
import '../../../worlds/anime_world.dart';
import 'character_portrait.dart';
import 'quote_text.dart';
import 'world_background.dart';

/// The words on screen: anime name, quote and character.
class QuotePage extends StatelessWidget {
  const QuotePage({
    super.key,
    required this.quote,
    required this.world,
    required this.reveal,
  });

  final Quote quote;
  final AnimeWorld world;
  final Animation<double> reveal;

  /// The part of the background that the words of [quote] need calm.
  static QuietZone quietZone(BuildContext context, Quote quote) {
    if (MediaQuery.textScalerOf(context).scale(1) > _maxTextScale) {
      return QuietZone.full;
    }
    return quote.portrait == null ? QuietZone.middle : QuietZone.none;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeTransition(
          opacity: reveal.drive(CurveTween(curve: AppMotion.title)),
          child: Text(
            world.title.toUpperCase(),
            style: AppText.animeName.copyWith(color: world.muted),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final words = QuoteText(
                quote: quote,
                world: world,
                reveal: reveal,
              );
              final height = _portraitHeight(context, constraints);
              if (height == null) return words;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: height,
                    child: CharacterPortrait(
                      name: quote.portrait!,
                      world: world,
                      reveal: reveal,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(child: words),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// Null when there is no image, or no room for one next to the words.
  double? _portraitHeight(BuildContext context, BoxConstraints constraints) {
    if (quietZone(context, quote) != QuietZone.none) return null;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final height = [
      constraints.maxHeight * _heightShare,
      constraints.maxWidth * _widthShare / CharacterPortrait.aspectRatio,
      constraints.maxHeight - AppSpacing.md - _wordsHeight * textScale,
    ].reduce(min);
    return height < _minHeight ? null : height;
  }

  static const double _maxTextScale = 1.3;
  static const double _minHeight = 120;
  static const double _heightShare = 0.48;
  static const double _widthShare = 0.72;

  /// Room for a 140-character quote at the smallest size, with its speaker.
  static const double _wordsHeight = 232;
}
