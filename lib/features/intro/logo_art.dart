import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../core/app_text.dart';
import '../../worlds/worlds.dart';

/// The name as one image, so that painting it every frame stays cheap.
class LogoArt {
  LogoArt._(this.image, this.size, this.pixelRatio);

  final ui.Image image;

  /// Size in dp; the image is [pixelRatio] times larger.
  final Size size;

  final double pixelRatio;

  static const List<(String, Color)> _words = [
    ('KOTO', brandFlame),
    ('DAMA', brandPaper),
  ];
  static const double _padding = 4;
  static const double _rowGap = 10;

  /// Dela Gothic One capitals: top and bottom as fractions of the font size,
  /// measured from the baseline.
  static const double _capHeight = 0.80;

  factory LogoArt(double width, double pixelRatio) {
    final lines = <(String, Color, double, double)>[];
    var top = _padding;
    for (final (word, color) in _words) {
      // Each row is as wide as the other, whatever its letters.
      final fontSize = 100 * (width - 2 * _padding) / _measure(word, 100);
      final baseline = top + fontSize * _capHeight;
      lines.add((word, color, fontSize, baseline));
      top = baseline + _rowGap;
    }
    final size = Size(width, top - _rowGap + _padding);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    for (final (word, color, fontSize, baseline) in lines) {
      final painter = _painter(word, fontSize, color);
      final ascent = painter.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      painter
        ..paint(canvas, Offset(_padding, baseline - ascent))
        ..dispose();
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (size.width * pixelRatio).ceil(),
      (size.height * pixelRatio).ceil(),
    );
    picture.dispose();
    return LogoArt._(image, size, pixelRatio);
  }

  static TextPainter _painter(String text, double fontSize, Color color) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: AppText.kanjiFamily,
            fontSize: fontSize,
            height: 1,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  static double _measure(String text, double fontSize) {
    final painter = _painter(text, fontSize, brandPaper);
    final width = painter.width;
    painter.dispose();
    return max(1, width);
  }

  void dispose() => image.dispose();
}
