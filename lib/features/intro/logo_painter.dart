import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../worlds/worlds.dart';
import 'flame_art.dart';
import 'intro_motion.dart';
import 'logo_art.dart';

/// Every frame of the logo intro: the name on a dark sheet, which then burns
/// away from the bottom up. The fire leaves the screen pink, and the pink
/// fades to show the first quote underneath.
class LogoPainter extends CustomPainter {
  LogoPainter(this.art, this.flame, this.progress) : super(repaint: progress);

  final LogoArt art;
  final FlameArt flame;
  final Animation<double> progress;

  static const double _skew = -0.12;

  /// Width of the sweep's soft edge, as a fraction of the name's width.
  static const double _softEdge = 0.35;

  /// Keeps the flame apart from letters of the same colour, in dp.
  static const double _flameOutline = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final ms = progress.value * IntroMotion.total;
    final burnt = IntroMotion.at(
      ms,
      IntroMotion.burnStart,
      IntroMotion.burnLength,
      Curves.easeInOutSine,
    );
    if (burnt == 1) {
      final faded = IntroMotion.at(
        ms,
        IntroMotion.fadeStart,
        IntroMotion.fadeLength,
        Curves.easeInOut,
      );
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = brandFlame.withValues(alpha: 1 - faded),
      );
      return;
    }
    // Where the tongues stand: from under the screen to above it.
    final front = ui.lerpDouble(
      size.height + flame.above,
      -flame.below,
      burnt,
    )!;
    final sheet = Rect.fromLTRB(
      0,
      0,
      size.width,
      min(size.height, front + flame.covered),
    );
    if (!sheet.isEmpty) {
      canvas
        ..save()
        ..clipRect(sheet)
        ..drawRect(sheet, Paint()..color = brandInk);
      _name(canvas, size, ms);
      canvas.restore();
    }
    if (burnt > 0) _fire(canvas, size, front, burnt);
  }

  /// The name appears from left to right behind a soft edge.
  void _name(Canvas canvas, Size size, double ms) {
    final t = IntroMotion.at(
      ms,
      IntroMotion.sweepStart,
      IntroMotion.sweepLength,
      Curves.easeInOutCubic,
    );
    if (t == 0) return;
    final area = Offset.zero & art.size;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..skew(_skew, 0)
      ..translate(-art.size.width / 2, -art.size.height / 2);
    if (t < 1) canvas.saveLayer(area, Paint());
    canvas.drawImageRect(
      art.image,
      Offset.zero & art.size * art.pixelRatio,
      area,
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (t < 1) {
      final soft = art.size.width * _softEdge;
      final edge = (art.size.width + soft) * t;
      canvas
        ..drawRect(
          area,
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = ui.Gradient.linear(
              Offset(edge - soft, 0),
              Offset(edge, 0),
              [brandPaper, brandPaper.withValues(alpha: 0)],
            ),
        )
        ..restore();
    }
    canvas.restore();
  }

  /// The tongues lean one way and back as they climb, so they look alive.
  void _fire(Canvas canvas, Size size, double front, double t) {
    canvas
      ..save()
      ..translate(0, front)
      ..skew(0.08 * sin(2 * pi * t), 0)
      ..drawPath(
        flame.border,
        Paint()
          ..color = brandInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = _flameOutline,
      )
      ..drawPath(flame.border, Paint()..color = brandPaper)
      ..drawPath(flame.core, Paint()..color = brandFlame)
      ..restore();
    final pink = front + flame.below;
    if (pink < size.height) {
      canvas.drawRect(
        Rect.fromLTRB(0, pink, size.width, size.height),
        Paint()..color = brandFlame,
      );
    }
  }

  @override
  bool shouldRepaint(LogoPainter old) =>
      old.art != art || old.flame != flame || old.progress != progress;
}
