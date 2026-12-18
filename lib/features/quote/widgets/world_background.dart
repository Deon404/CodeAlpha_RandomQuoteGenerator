import 'package:flutter/material.dart';

import '../../../core/app_text.dart';
import '../../../worlds/anime_world.dart';

/// Which part of the pattern is faded so the words stay readable.
enum QuietZone {
  /// None: the words sit below the portrait, where patterns are calm.
  none,

  /// The middle of the screen, where the words are when there is no portrait.
  middle,

  /// The whole screen, for very large text.
  full,
}

/// Everything behind the words: the world's colour, giant kanji and pattern.
class WorldBackground extends StatelessWidget {
  const WorldBackground({
    super.key,
    required this.world,
    required this.entrance,
    required this.idle,
    this.quiet = QuietZone.none,
  });

  final AnimeWorld world;

  /// The whole transition, from 0 to 1.
  final Animation<double> entrance;

  /// Endless slow loop, from 0 to 1.
  final Animation<double> idle;

  final QuietZone quiet;

  /// How much of the pattern is washed out in the quiet zone.
  static const double quietWash = 0.82;

  static const double kanjiOpacity = 0.08;

  /// Where the middle zone starts and ends, as fractions of the height.
  static const List<double> quietStops = [0.18, 0.28, 0.72, 0.82];

  /// Kanji size and position, as fractions of the screen.
  static const double _kanjiSize = 1.02;
  static const double _kanjiCrop = 0.3;
  static const double _kanjiTop = 0.1;

  Widget _wash() {
    final wash = world.background.withValues(alpha: quietWash);
    if (quiet == QuietZone.full) return ColoredBox(color: wash);
    final clear = world.background.withValues(alpha: 0);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: quietStops,
          colors: [clear, wash, wash, clear],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final size = screen.shortestSide * _kanjiSize;
    final still = world.stillPattern?.call(world);
    final moving = world.movingPattern?.call(world, entrance, idle);
    final kanji = Positioned(
      top: screen.height * _kanjiTop,
      right: -size * _kanjiCrop,
      child: Text(
        world.kanji,
        textScaler: TextScaler.noScaling,
        style: AppText.kanji.copyWith(
          fontSize: size,
          color: world.text.withValues(alpha: kanjiOpacity),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: world.background),
          if (still != null)
            RepaintBoundary(child: CustomPaint(painter: still)),
          if (quiet == QuietZone.none) kanji,
          if (moving != null)
            RepaintBoundary(child: CustomPaint(painter: moving)),
          if (quiet != QuietZone.none) ...[_wash(), kanji],
        ],
      ),
    );
  }
}
