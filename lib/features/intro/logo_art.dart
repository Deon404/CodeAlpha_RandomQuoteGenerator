import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../core/app_text.dart';

/// The name as two images, solid and outlined, so that painting it in any
/// colour, partly, or in pieces stays cheap.
class LogoArt {
  LogoArt._(this.solid, this.outline, this.size, this.pairs, this.pixelRatio);

  final ui.Image solid;
  final ui.Image outline;

  /// Size in dp; the images are [pixelRatio] times larger.
  final Size size;

  /// Where KO, TO, DA and MA are, in dp.
  final List<Rect> pairs;
  final double pixelRatio;

  static const List<(String, String)> _rows = [('KO', 'TO'), ('DA', 'MA')];
  static const double _padding = 4;
  static const double _rowGap = 10;

  /// Dela Gothic One capitals: top and bottom as fractions of the font size,
  /// measured from the baseline.
  static const double _capHeight = 0.80;

  factory LogoArt(double width, double pixelRatio) {
    final inner = width - 2 * _padding;
    final pairs = <Rect>[];
    final rows = <(String, double, double)>[];
    var top = _padding;
    for (final (first, second) in _rows) {
      // Each row is as wide as the other, whatever its letters.
      final atHundred = _measure('$first$second', 100);
      final fontSize = 100 * inner / atHundred;
      final split = _padding + _measure(first, fontSize);
      final height = fontSize * _capHeight;
      rows.add(('$first$second', fontSize, top + height));
      pairs
        ..add(Rect.fromLTRB(0, top, split, top + height))
        ..add(Rect.fromLTRB(split, top, width, top + height));
      top += height + _rowGap;
    }
    final size = Size(width, top - _rowGap + _padding);

    ui.Image draw(Paint paint) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(pixelRatio);
      for (final (text, fontSize, baseline) in rows) {
        final painter = _painter(text, fontSize, paint);
        painter
          ..paint(
            canvas,
            Offset(
              _padding,
              baseline -
                  painter.computeDistanceToActualBaseline(
                    TextBaseline.alphabetic,
                  ),
            ),
          )
          ..dispose();
      }
      final picture = recorder.endRecording();
      final image = picture.toImageSync(
        (size.width * pixelRatio).ceil(),
        (size.height * pixelRatio).ceil(),
      );
      picture.dispose();
      return image;
    }

    const white = Color(0xFFFFFFFF);
    return LogoArt._(
      draw(Paint()..color = white),
      draw(
        Paint()
          ..color = white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      ),
      size,
      pairs,
      pixelRatio,
    );
  }

  static TextPainter _painter(String text, double fontSize, Paint? paint) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: AppText.kanjiFamily,
            fontSize: fontSize,
            height: 1,
            foreground: paint,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  static double _measure(String text, double fontSize) {
    final painter = _painter(text, fontSize, null);
    final width = painter.width;
    painter.dispose();
    return max(1, width);
  }

  void dispose() {
    solid.dispose();
    outline.dispose();
  }
}
