import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/app_text.dart';
import '../../worlds/painters/brush.dart';
import '../../worlds/worlds.dart';
import 'intro_motion.dart';
import 'logo_art.dart';

/// Every frame of the logo intro. Draws no background of its own, so the
/// first quote can appear underneath the flying pieces.
class LogoPainter extends CustomPainter {
  LogoPainter(this.art, this.progress) : super(repaint: progress);

  final LogoArt art;
  final Animation<double> progress;

  static const double _skew = -0.12;

  /// Direction of the blade, rising to the right.
  static const double _slashAngle = -0.42;
  static const double _shardSize = 42;

  static final List<Color> _pairColors = [
    worldFor('jujutsu_kaisen').accent,
    worldFor('one_punch_man').background,
    worldFor('solo_leveling').accent,
    worldFor('mob_psycho').accent,
  ];

  /// Colours that fill the whole name, and the direction each comes from.
  static final List<(Color, Offset)> _fills = [
    (worldFor('demon_slayer').accent, const Offset(1, 0.35)),
    (worldFor('mob_psycho').second, const Offset(-1, 0.35)),
    (worldFor('one_piece').accent, const Offset(0.35, -1)),
    (worldFor('solo_leveling').second, const Offset(1, -0.35)),
    (brandPaper, const Offset(0.25, 1)),
  ];

  late final List<_Shard> _shards = _breakUp();

  @override
  void paint(Canvas canvas, Size size) {
    final ms = progress.value * IntroMotion.total;
    _kanji(canvas, size, ms);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..skew(_skew, 0);
    if (ms < IntroMotion.fillsStart) {
      _outline(canvas, ms);
      for (var i = 0; i < art.pairs.length; i++) {
        _pair(canvas, i, ms);
      }
    } else if (ms < IntroMotion.slash) {
      // Draws in a little, like a breath before the cut.
      final breath = IntroMotion.at(
        ms,
        IntroMotion.slash - 160,
        160,
        Curves.easeIn,
      );
      canvas.scale(1 - 0.05 * breath);
      _fillSweeps(canvas, ms);
    } else {
      _pieces(canvas, ms);
      _sparks(canvas, size, ms);
      _blade(canvas, size, ms);
    }
    canvas.restore();
  }

  /// The name as it is written in Japanese, small below the letters.
  void _kanji(Canvas canvas, Size size, double ms) {
    final shown =
        IntroMotion.at(ms, IntroMotion.fillsStart - 300, 400) *
        (1 - IntroMotion.at(ms, IntroMotion.slash, 120));
    if (shown == 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: '言霊',
        style: AppText.kanji.copyWith(
          fontSize: 30,
          letterSpacing: 14,
          color: brandPaper.withValues(alpha: 0.75 * shown),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(
        canvas,
        Offset(
          // The last letter's spacing does not count.
          (size.width - painter.width + 14) / 2,
          (size.height + art.size.height) / 2 + 30 + 10 * (1 - shown),
        ),
      )
      ..dispose();
  }

  void _outline(Canvas canvas, double ms) {
    final shown = IntroMotion.at(ms, 0, 300);
    _image(canvas, art.outline, brandPaper.withValues(alpha: 0.35 * shown));
  }

  /// One pair of letters lights up in its colour, then cools to white.
  void _pair(Canvas canvas, int index, double ms) {
    final start = IntroMotion.pairsStart + index * IntroMotion.pairStep;
    if (ms <= start) return;
    final rect = art.pairs[index].shift(-art.size.center(Offset.zero));
    final pop = IntroMotion.at(ms, start, 240, Curves.easeOutBack);
    final cool = IntroMotion.at(ms, start + IntroMotion.pairStep, 180);
    final color = _pairColors[index];

    _impactLines(canvas, rect, color, IntroMotion.at(ms, start + 40, 340));
    final scale = 1.35 - 0.35 * pop;
    canvas
      ..save()
      ..translate(rect.center.dx, rect.center.dy)
      ..scale(scale)
      ..translate(-rect.center.dx, -rect.center.dy);
    _image(
      canvas,
      art.solid,
      Color.lerp(
        color,
        brandPaper,
        cool,
      )!.withValues(alpha: IntroMotion.at(ms, start, 80)),
      part: art.pairs[index],
    );
    canvas.restore();
  }

  /// Short strokes thrown out from around a pair as it lands.
  void _impactLines(Canvas canvas, Rect rect, Color color, double t) {
    if (t == 0 || t == 1) return;
    final out = Curves.easeOutCubic.transform(t);
    final paint = Paint()..color = color.withValues(alpha: 1 - t);
    final path = Path();
    const count = 14;
    for (var i = 0; i < count; i++) {
      final angle = (i + 0.5) / count * 2 * pi;
      final edge = Offset(
        cos(angle) * rect.width * 0.62,
        sin(angle) * rect.height * 0.72,
      );
      final direction = edge / edge.distance;
      final from = rect.center + edge + direction * (44 * out);
      final length = (i.isEven ? 34 : 20) * (1 - out * 0.6);
      addStrand(
        path,
        (u) => from + direction * (length * u),
        width: i.isEven ? 6 : 3.5,
        steps: 6,
      );
    }
    canvas.drawPath(path, paint);
  }

  /// Each colour sweeps over the one before, behind a thin bright edge.
  void _fillSweeps(Canvas canvas, double ms) {
    var base = brandPaper;
    for (var i = 0; i < _fills.length; i++) {
      final (color, direction) = _fills[i];
      final t = IntroMotion.at(
        ms,
        IntroMotion.fillsStart + i * IntroMotion.fillStep,
        IntroMotion.fillLength,
        Curves.easeInOutCubic,
      );
      if (t == 1) {
        base = color;
        continue;
      }
      _image(canvas, art.solid, base);
      if (t > 0) {
        _sweep(canvas, brandPaper, direction, t, 16);
        _sweep(canvas, color, direction, t, 0);
      }
      return;
    }
    _image(canvas, art.solid, base);
  }

  void _sweep(Canvas canvas, Color color, Offset way, double t, double ahead) {
    final direction = way / way.distance;
    final across = Offset(-direction.dy, direction.dx);
    final reach = art.size.longestSide * 0.75;
    final edge = direction * (reach * (2 * t - 1) + ahead);
    final behind = direction * (reach * 3);
    final side = across * (reach * 2);
    canvas
      ..save()
      ..clipPath(
        Path()..addPolygon([
          edge - side,
          edge + side,
          edge + side - behind,
          edge - side - behind,
        ], true),
      );
    _image(canvas, art.solid, color);
    canvas.restore();
  }

  void _image(Canvas canvas, ui.Image image, Color color, {Rect? part}) {
    final area = part ?? Offset.zero & art.size;
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(
        area.left * art.pixelRatio,
        area.top * art.pixelRatio,
        area.right * art.pixelRatio,
        area.bottom * art.pixelRatio,
      ),
      area.shift(-art.size.center(Offset.zero)),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
    );
  }

  /// Triangles that tile the name, none of which crosses the cut.
  List<_Shard> _breakUp() {
    final random = Random(4);
    final along = Offset.fromDirection(_slashAngle);
    final across = Offset(-along.dy, along.dx);
    final bounds = Rect.fromCenter(
      center: Offset.zero,
      width: art.size.width,
      height: art.size.height,
    );
    final n =
        (bounds.size.bottomRight(Offset.zero).distance / 2 / _shardSize)
            .ceil() +
        1;

    final points = [
      for (var row = -n; row <= n; row++)
        [
          for (var column = -n; column <= n; column++)
            along *
                    ((column + (random.nextDouble() - 0.5) * 0.7) *
                        _shardSize) +
                across *
                    ((row +
                            (row == 0
                                ? 0
                                : (random.nextDouble() - 0.5) * 0.6)) *
                        _shardSize),
        ],
    ];
    final shards = <_Shard>[];
    for (var r = 0; r < 2 * n; r++) {
      for (var c = 0; c < 2 * n; c++) {
        final a = points[r][c], b = points[r][c + 1];
        final d = points[r + 1][c], e = points[r + 1][c + 1];
        for (final corners in [
          [a, b, d],
          [b, e, d],
        ]) {
          final center = (corners[0] + corners[1] + corners[2]) / 3;
          if (!bounds.inflate(_shardSize).contains(center)) continue;
          final side = r < n ? -1.0 : 1.0;
          shards.add((
            corners: corners,
            center: center,
            side: side,
            velocity:
                across * (side * (90 + 190 * random.nextDouble())) +
                center * (0.9 + 0.9 * random.nextDouble()),
            spin: (random.nextDouble() - 0.5) * 7,
            color: random.nextDouble() < 0.45
                ? brandPaper
                : _pairColors[random.nextInt(_pairColors.length)],
          ));
        }
      }
    }
    return shards;
  }

  /// The two halves slip along the cut, then burst into coloured pieces.
  void _pieces(Canvas canvas, double ms) {
    final slip = IntroMotion.at(
      ms,
      IntroMotion.slash + 60,
      140,
      Curves.easeOutCubic,
    );
    final t = IntroMotion.at(
      ms,
      IntroMotion.shatter,
      IntroMotion.total - IntroMotion.shatter,
    );
    if (t == 1) return;
    final out = Curves.easeOutCubic.transform(t);
    final along = Offset.fromDirection(_slashAngle);
    final positions = Float32List(_shards.length * 6);
    final texture = Float32List(_shards.length * 6);
    final colors = Int32List(_shards.length * 3);
    final half = art.size.center(Offset.zero);
    var i = 0;
    for (final shard in _shards) {
      final move =
          along * (shard.side * 16 * slip) +
          shard.velocity * out +
          Offset(0, 130 * t * t);
      final angle = shard.spin * out, size = 1 - 0.45 * t;
      final c = cos(angle) * size, s = sin(angle) * size;
      final color = Color.lerp(
        brandPaper,
        shard.color,
        (t * 5).clamp(0.0, 1.0),
      )!.withValues(alpha: 1 - Curves.easeIn.transform(t)).toARGB32();
      for (final corner in shard.corners) {
        final p = corner - shard.center;
        positions[i * 2] = shard.center.dx + move.dx + p.dx * c - p.dy * s;
        positions[i * 2 + 1] = shard.center.dy + move.dy + p.dx * s + p.dy * c;
        texture[i * 2] = corner.dx + half.dx;
        texture[i * 2 + 1] = corner.dy + half.dy;
        colors[i] = color;
        i++;
      }
    }
    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      positions,
      textureCoordinates: texture,
      colors: colors,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()
        ..shader = ImageShader(
          art.solid,
          TileMode.decal,
          TileMode.decal,
          Matrix4.diagonal3Values(
            1 / art.pixelRatio,
            1 / art.pixelRatio,
            1,
          ).storage,
          filterQuality: FilterQuality.medium,
        ),
    );
    vertices.dispose();
  }

  /// Ink drops and streaks thrown out along the cut.
  void _sparks(Canvas canvas, Size size, double ms) {
    final t = IntroMotion.at(ms, IntroMotion.slash + 60, 700);
    if (t == 0 || t == 1) return;
    final out = Curves.easeOutQuart.transform(t);
    final random = Random(9);
    final along = Offset.fromDirection(_slashAngle);
    for (var i = 0; i < 34; i++) {
      final start = along * ((random.nextDouble() - 0.5) * size.width * 0.9);
      final side = i.isEven ? 1 : -1;
      final angle =
          _slashAngle + side * (pi / 2 + (random.nextDouble() - 0.5) * 1.5);
      final way = Offset.fromDirection(angle);
      final at = start + way * ((60 + 260 * random.nextDouble()) * out);
      final radius = (2 + 5 * random.nextDouble()) * (1 - t);
      final paint = Paint()
        ..color = _pairColors[i % _pairColors.length]
        ..strokeWidth = radius
        ..strokeCap = StrokeCap.round;
      if (i % 3 == 0) {
        canvas.drawLine(at, at - way * (36 * (1 - t)), paint);
      } else {
        canvas.drawCircle(at, radius, paint);
      }
    }
  }

  /// A white stroke across the screen that thins out as it fades.
  void _blade(Canvas canvas, Size size, double ms) {
    final drawn = IntroMotion.at(ms, IntroMotion.slash, 120, Curves.easeOut);
    final gone = IntroMotion.at(ms, IntroMotion.slash + 130, 260);
    if (drawn == 0 || gone == 1) return;
    final along = Offset.fromDirection(_slashAngle, size.width * 0.72);
    final ink = Path(), light = Path();
    for (final (width, offset, from, to) in const [
      (15.0, 0.0, 0.0, 1.0),
      (4.0, 17.0, 0.12, 0.78),
      (3.0, -16.0, 0.25, 0.92),
    ]) {
      for (final (path, extra) in [(ink, 9.0), (light, 0.0)]) {
        addStrand(
          path,
          (u) => along * (2 * u - 1),
          width: width * (1 - 0.8 * gone) + extra,
          offset: offset,
          from: from,
          to: to,
          until: drawn,
        );
      }
    }
    // A dark edge parts the white letters from the white blade.
    canvas
      ..drawPath(ink, Paint()..color = brandInk.withValues(alpha: 1 - gone))
      ..drawPath(
        light,
        Paint()..color = brandPaper.withValues(alpha: 1 - gone),
      );
  }

  @override
  bool shouldRepaint(LogoPainter old) =>
      old.art != art || old.progress != progress;
}

typedef _Shard = ({
  List<Offset> corners,
  Offset center,

  /// Which side of the cut: -1 above, 1 below.
  double side,
  Offset velocity,
  double spin,
  Color color,
});
