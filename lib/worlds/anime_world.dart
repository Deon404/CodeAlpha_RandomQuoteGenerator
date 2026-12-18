import 'package:flutter/material.dart';

/// Draws the part of a pattern that never moves.
typedef StillPattern = CustomPainter Function(AnimeWorld world);

/// Draws the part that plays an entrance and then loops slowly.
typedef MovingPattern =
    CustomPainter Function(
      AnimeWorld world,
      Animation<double> entrance,
      Animation<double> idle,
    );

/// How the words of a quote appear.
enum TextEntrance {
  /// Words rise and fade in, overlapping.
  rise,

  /// Words are written from left to right, one after another.
  write,

  /// Words appear at once where they stand, one after another.
  snap,
}

/// Everything that differs from one anime to the next.
@immutable
class AnimeWorld {
  const AnimeWorld({
    required this.id,
    required this.title,
    required this.kanji,
    required this.background,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.second,
    this.stillPattern,
    this.movingPattern,
    this.textEntrance = TextEntrance.rise,
    this.kick = false,
  });

  /// Matches `anime` in quotes.json.
  final String id;
  final String title;

  /// One large background character. A new one must also be added to the font
  /// subset, DelaGothicOne-Subset.ttf.
  final String kanji;

  final Color background;
  final Color text;
  final Color muted;

  /// Button, accent bar and shapes. Not for text.
  final Color accent;
  final Color onAccent;

  /// Pattern only.
  final Color second;

  final StillPattern? stillPattern;
  final MovingPattern? movingPattern;
  final TextEntrance textEntrance;

  /// Whether the words are jolted once, as by a punch.
  final bool kick;

  /// Dark when the world uses light text, so system icons match the text.
  Brightness get brightness =>
      text.computeLuminance() > 0.5 ? Brightness.dark : Brightness.light;
}
