import 'package:flutter/animation.dart';

import '../../core/app_sound.dart';

/// Timing of the logo intro, in milliseconds (docs/design.md, Logo intro).
abstract final class IntroMotion {
  static const int total = 3250;
  static const Duration duration = Duration(milliseconds: total);

  /// The name appears in one sweep, then holds still.
  static const int sweepStart = 200;
  static const int sweepLength = 700;

  /// Fire climbs until the whole screen is pink. A tap jumps to its start.
  static const int burnStart = 1400;
  static const int burnLength = 1300;
  static const double skipTo = burnStart / total;

  /// The first quote is built here, while the plain pink screen holds still,
  /// so that the work cannot make the fire stutter.
  static const int revealAt = burnStart + burnLength;
  static const double reveal = revealAt / total;

  /// The pink fades into the colour of the first world.
  static const int fadeStart = revealAt + 100;
  static const int fadeLength = total - fadeStart;

  /// What is heard, when, and at what pitch, in order of time.
  static const List<({int ms, AppSound sound, double rate})> sounds = [
    (ms: sweepStart, sound: AppSound.swish, rate: 0.9),
    (ms: burnStart, sound: AppSound.burn, rate: 1),
  ];

  /// Progress from 0 to 1 of something that starts at [start] ms.
  static double at(
    double ms,
    num start,
    num length, [
    Curve curve = Curves.linear,
  ]) => curve.transform(((ms - start) / length).clamp(0.0, 1.0));
}
