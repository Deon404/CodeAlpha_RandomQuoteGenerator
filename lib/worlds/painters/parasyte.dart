import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../anime_world.dart';

/// One living cell that swells into view and opens an eye.
class LivingCell extends CustomPainter {
  LivingCell(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  /// Position and radius as fractions of the screen size and width.
  static const Offset _at = Offset(0.88, 0.25);
  static const double _radius = 0.27;
  static const int _seed = 1;

  /// The eye opens once the cell has arrived.
  static const Interval _eyeOpens = Interval(0.75, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;
    final pulse = 0.05 * sin(idle.value * 4 * pi + _seed);
    final radius = _radius * size.width * (0.5 + 0.5 * t);
    canvas
      ..save()
      ..translate(_at.dx * size.width, _at.dy * size.height)
      ..scale(1 + pulse, 1 - pulse)
      ..drawPath(
        _blob(_seed, radius),
        Paint()..color = world.second.withValues(alpha: 0.42 * t),
      );
    _eye(canvas, radius * 0.40, _eyeOpens.transform(t));
    canvas.restore();
  }

  Path _blob(int seed, double radius) {
    const points = 60;
    final breath = idle.value * 2 * pi;
    return Path()..addPolygon([
      for (var i = 0; i < points; i++)
        Offset.fromDirection(
          i / points * 2 * pi,
          radius *
              (1 +
                  0.07 * sin(i / points * 6 * pi + seed + breath) +
                  0.04 * sin(i / points * 10 * pi + seed * 2 - breath)),
        ),
    ], true);
  }

  void _eye(Canvas canvas, double half, double open) {
    // One blink per loop, away from the point where the loop restarts.
    final blink = 1 - (1 - ((idle.value - 0.6) / 0.018).abs()).clamp(0.0, 1.0);
    final lid = half * 1.25 * open * blink;
    final shape = Path()
      ..moveTo(-half, 0)
      ..quadraticBezierTo(0, -lid, half, 0)
      ..quadraticBezierTo(0, lid, -half, 0)
      ..close();
    final look = Offset(sin(idle.value * 2 * pi) * half * 0.16, 0);
    canvas
      ..drawPath(shape, Paint()..color = world.onAccent)
      ..save()
      ..clipPath(shape)
      ..drawCircle(look, half * 0.46, Paint()..color = world.accent)
      ..drawOval(
        Rect.fromCenter(center: look, width: half * 0.2, height: half * 0.7),
        Paint()..color = world.text,
      )
      ..restore()
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round
          ..color = world.text,
      );
  }

  @override
  bool shouldRepaint(LivingCell old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
