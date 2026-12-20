import 'package:flutter/animation.dart';

/// Timing of the New Quote transition (docs/design.md, Motion).
abstract final class AppMotion {
  static const Duration transition = Duration(milliseconds: 1800);

  /// The very first quote is slower: the logo intro is timed to it. All the
  /// intervals below are written for this length.
  static const Duration firstTransition = Duration(milliseconds: 2400);

  /// Replaces the whole transition when the system asks for less motion.
  static const Duration crossFade = Duration(milliseconds: 200);

  /// One round of a world's slow background motion.
  static const Duration idleLoop = Duration(seconds: 10);

  /// Taps are ignored until the new world has covered the screen.
  static const double tapUnlock = 1425 / 2400;

  static const Duration press = Duration(milliseconds: 100);
  static const double pressScale = 0.96;

  static const Interval oldTextOut = Interval(0, 330 / 2400);
  static const double oldTextLift = 12;

  static const Interval flood = Interval(
    180 / 2400,
    1425 / 2400,
    curve: Curves.easeInOutCubic,
  );

  /// The very first quote skips the part meant for the old quote and the ink,
  /// so its portrait and words arrive as the intro has gone.
  static const double firstStart = 400 / 2400;

  /// Kanji and pattern of the very first world, once the intro has gone.
  static const Interval firstWorld = Interval(900 / 2400, 1500 / 2400);

  /// The button takes the new colours as the ink leaves it.
  static const Interval buttonColour = Interval(150 / 2400, 600 / 2400);

  static const Interval button = Interval(975 / 2400, 1575 / 2400);
  static const Interval portrait = Interval(
    900 / 2400,
    1650 / 2400,
    curve: Curves.easeOutCubic,
  );

  /// How far the portrait slides in, as a fraction of its width.
  static const double portraitSlide = 0.5;

  static const Interval character = Interval(1800 / 2400, 1);

  /// Pattern entrances play while the ink finishes and the words arrive.
  static const Interval pattern = Interval(
    960 / 2400,
    2040 / 2400,
    curve: Curves.easeOutCubic,
  );

  static const double wordRise = 16;
  static const double _wordsStart = 975 / 2400;
  static const double _wordLength = 630 / 2400;
  static const double _wordStagger = 80 / 2400;

  /// Words start 80 ms apart, closer together when there are too many to
  /// finish in time.
  static Interval word(int index, int count) {
    const room = 1 - _wordsStart - _wordLength;
    final stagger = count < 2
        ? 0.0
        : (room / (count - 1)).clamp(0.0, _wordStagger);
    final start = _wordsStart + index * stagger;
    return Interval(
      start,
      (start + _wordLength).clamp(0.0, 1.0),
      curve: Curves.easeOutCubic,
    );
  }

  /// Writing runs at an even pace and ends as the speaker's name appears.
  ///
  /// [from] and [to] are the word's place in the text, as fractions of it.
  static Interval writtenWord(double from, double to) {
    const start = 1000 / 2400, end = 1850 / 2400;
    const span = end - start;
    return Interval(start + span * from, start + span * to);
  }
}
