import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// A calm sea with one small boat.
class SeaAndBoat extends CustomPainter {
  SeaAndBoat(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  /// Waves from back to front: water line, height in dp, waves across the
  /// width, share of white over the sea.
  static const List<(double, double, double, double)> _waves = [
    (0.84, 8, 1.1, 0.07),
    (0.865, 9, 0.8, 0.12),
  ];
  static const int _boatWave = 1;

  /// Small enough that the white sail stays below the white words.
  static const double _boatScale = 0.8;

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    final rise = (1 - t) * size.height * 0.2;
    for (var i = 0; i < _waves.length; i++) {
      if (i == _boatWave) _boat(canvas, size, rise);
      _wave(canvas, size, i, rise);
    }
  }

  double _level(Size size, int wave, double x) {
    final (line, height, count, _) = _waves[wave];
    final direction = wave.isEven ? 1 : -1;
    final phase =
        x / size.width * count * 2 * pi +
        wave * 2 +
        direction * idle.value * 4 * pi;
    // Pointed crests and wide troughs.
    return size.height * line - height * (2 * pow((sin(phase) + 1) / 2, 2) - 1);
  }

  void _wave(Canvas canvas, Size size, int wave, double rise) {
    final body = Path()..moveTo(0, size.height);
    for (var x = 0.0; x < size.width + 6; x += 6) {
      body.lineTo(x, _level(size, wave, x) + rise);
    }
    body
      ..lineTo(size.width + 6, size.height)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..color = Color.alphaBlend(
          world.text.withValues(alpha: _waves[wave].$4),
          world.background,
        ),
    );
  }

  /// A small plain sailing boat riding between the two waves.
  void _boat(Canvas canvas, Size size, double rise) {
    final x = size.width * 0.80;
    final level = _level(size, _boatWave, x);
    final slope =
        (_level(size, _boatWave, x + 8) - _level(size, _boatWave, x - 8)) / 16;
    canvas
      ..save()
      ..translate(x, level + rise)
      ..rotate(slope * 0.5)
      ..scale(_boatScale)
      ..drawPath(
        Path()
          ..moveTo(-22, -9)
          ..lineTo(22, -9)
          ..lineTo(14, 8)
          ..lineTo(-14, 8)
          ..close(),
        Paint()..color = world.onAccent,
      )
      ..drawPath(
        Path()
          ..moveTo(-2, -46)
          ..quadraticBezierTo(20, -30, 16, -13)
          ..lineTo(-2, -13)
          ..close(),
        Paint()..color = world.text,
      )
      ..drawPath(
        Path()
          ..moveTo(-5, -40)
          ..lineTo(-5, -13)
          ..lineTo(-18, -13)
          ..close(),
        Paint()..color = world.second,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(SeaAndBoat old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
