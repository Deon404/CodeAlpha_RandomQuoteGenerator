import 'dart:math';
import 'dart:ui' show Image, PictureRecorder, PlatformDispatcher;

import 'package:flutter/material.dart' hide Image;

import '../../core/app_motion.dart';
import '../anime_world.dart';
import 'brush.dart';

/// Rolling seigaiha waves at the bottom, under one brushed sword arc.
class WavesAndSlash extends CustomPainter {
  WavesAndSlash(this.world, this.entrance, this.idle)
    : super(repaint: Listenable.merge([entrance, idle]));

  final AnimeWorld world;
  final Animation<double> entrance;
  final Animation<double> idle;

  static const double _radius = 34;
  static const double _rowStep = _radius / 2;

  /// How much of the screen the waves cover, from the bottom.
  static const double _waveShare = 0.27;

  /// Waves follow the slash.
  static const Interval _waveDelay = Interval(0.35, 1);

  /// Each row of waves as an image: one picture to move instead of some
  /// sixty circles to draw. Kept between quotes.
  static (Size, double)? _rowsFor;
  static final List<Image> _rows = [];
  static const double _rowMargin = 3 * _radius + 2;

  Size? _laidOutFor;
  double _arcDrawn = -1;
  final Path _arc = Path();

  @override
  void paint(Canvas canvas, Size size) {
    if (_laidOutFor != size) _layOut(size);
    final t = AppMotion.pattern.transform(entrance.value);
    if (t == 0) return;

    if (_arcDrawn != t) _buildArc(size, t);
    canvas.drawPath(
      _arc,
      Paint()..color = world.second.withValues(alpha: 0.75),
    );

    final wave = _waveDelay.transform(t);
    final top = size.height * (1 - _waveShare);
    final smooth = Paint()..filterQuality = FilterQuality.low;
    for (var i = 0; i < _rows.length; i++) {
      final roll = idle.value * 2 * pi + i * 0.7;
      canvas
        ..save()
        ..translate(
          (i.isEven ? 1 : -1) * 7 * sin(roll),
          top +
              i * _rowStep +
              3 * cos(roll) +
              (1 - wave) * (size.height * _waveShare + _radius),
        )
        ..drawImageRect(
          _rows[i],
          Offset.zero &
              Size(_rows[i].width.toDouble(), _rows[i].height.toDouble()),
          _rowRect(size),
          smooth,
        )
        ..restore();
    }
  }

  Rect _rowRect(Size size) =>
      Rect.fromLTRB(-_rowMargin, -2, size.width + _rowMargin, 2 * _radius + 2);

  void _layOut(Size size) {
    _laidOutFor = size;
    _arcDrawn = -1;
    final scale =
        PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 1;
    if (_rowsFor == (size, scale)) return;
    _rowsFor = (size, scale);
    final rect = _rowRect(size);
    for (final row in _rows) {
      row.dispose();
    }
    _rows.clear();
    final count = (size.height * _waveShare / _rowStep).ceil() + 3;
    final fill = Paint()..color = world.background;
    for (var i = 0; i < count; i++) {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)
        ..scale(scale)
        ..translate(-rect.left, -rect.top);
      // Faint at the top, where the words may reach, stronger below.
      final line = Paint()
        ..color = world.second.withValues(alpha: 0.12 + 0.43 * (i / count))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      final offset = i.isEven ? 0.0 : _radius;
      for (
        var x = -2 * _radius + offset;
        x < size.width + 2 * _radius;
        x += 2 * _radius
      ) {
        final center = Offset(x, _radius);
        canvas.drawCircle(center, _radius, fill);
        for (final ring in [0.96, 0.70, 0.44, 0.18]) {
          canvas.drawCircle(center, _radius * ring, line);
        }
      }
      final picture = recorder.endRecording();
      _rows.add(
        picture.toImageSync(
          (rect.width * scale).ceil(),
          (rect.height * scale).ceil(),
        ),
      );
      picture.dispose();
    }
  }

  /// A brush stroke along a curve from the top right, drawn up to [t].
  void _buildArc(Size size, double t) {
    _arcDrawn = t;
    _arc.reset();
    final start = Offset(size.width * 1.04, size.height * 0.06);
    final control = Offset(size.width * 1.02, size.height * 0.43);
    final end = Offset(size.width * -0.06, size.height * 0.53);

    Offset at(double u) =>
        start * ((1 - u) * (1 - u)) +
        control * (2 * u * (1 - u)) +
        end * (u * u);

    // One broad stroke and thinner bristles that leave the brush beside it:
    // offset, width, where it starts and where it ends.
    const strands = [
      (0.0, 17.0, 0.0, 1.0),
      (-16.0, 4.5, 0.10, 0.86),
      (-23.0, 2.0, 0.22, 0.72),
      (14.0, 3.0, 0.30, 0.94),
      (20.0, 1.5, 0.42, 0.80),
    ];
    for (final (offset, width, from, to) in strands) {
      addStrand(
        _arc,
        at,
        width: width,
        offset: offset,
        from: from,
        to: to,
        until: t,
      );
    }
  }

  @override
  bool shouldRepaint(WavesAndSlash old) =>
      old.world != world || old.entrance != entrance || old.idle != idle;
}
