import 'package:flutter/animation.dart';

import '../../core/app_sound.dart';

/// Timing of the logo intro, in milliseconds (docs/design.md, Logo intro).
abstract final class IntroMotion {
  static const int total = 4700;
  static const Duration duration = Duration(milliseconds: total);

  /// Letters light up two at a time: KO, TO, DA, MA.
  static const int pairsStart = 300;
  static const int pairStep = 430;

  /// Then colours sweep across the whole name, one after another.
  static const int fillsStart = 2150;
  static const int fillStep = 320;
  static const int fillLength = 270;

  /// The blade crosses, and the name breaks apart.
  static const int slash = 3800;
  static const int shatter = 3960;

  /// The first quote starts under the flying pieces.
  static const double reveal = shatter / total;

  /// Where a tap jumps to.
  static const double skipTo = slash / total;

  /// What is heard, when, and at what pitch, in order of time.
  static const List<({int ms, AppSound sound, double rate})> sounds = [
    (ms: pairsStart, sound: AppSound.hit, rate: 1),
    (ms: pairsStart + pairStep, sound: AppSound.hit, rate: 1.12),
    (ms: pairsStart + 2 * pairStep, sound: AppSound.hit, rate: 1.26),
    (ms: pairsStart + 3 * pairStep, sound: AppSound.hit, rate: 1.5),
    (ms: fillsStart, sound: AppSound.swish, rate: 0.9),
    (ms: fillsStart + fillStep, sound: AppSound.swish, rate: 1),
    (ms: fillsStart + 2 * fillStep, sound: AppSound.swish, rate: 1.12),
    (ms: fillsStart + 3 * fillStep, sound: AppSound.swish, rate: 1.26),
    (ms: fillsStart + 4 * fillStep, sound: AppSound.swish, rate: 1.41),
    (ms: slash, sound: AppSound.slash, rate: 1),
  ];

  /// Progress from 0 to 1 of something that starts at [start] ms.
  static double at(
    double ms,
    num start,
    num length, [
    Curve curve = Curves.linear,
  ]) => curve.transform(((ms - start) / length).clamp(0.0, 1.0));
}
