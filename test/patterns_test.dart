import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kotodama/features/quote/widgets/world_background.dart';
import 'package:kotodama/worlds/anime_world.dart';
import 'package:kotodama/worlds/worlds.dart';

const _width = 412, _height = 915;

/// Both pattern layers as RGBA bytes, over [background] if given.
Future<Uint8List> _paint(
  AnimeWorld world,
  double entrance,
  double idle, {
  Color? background,
}) async {
  const size = Size(_width * 1.0, _height * 1.0);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (background != null) {
    canvas.drawColor(background, BlendMode.src);
    world.stillPattern?.call(world).paint(canvas, size);
  }
  world
      .movingPattern!(
        world,
        AlwaysStoppedAnimation(entrance),
        AlwaysStoppedAnimation(idle),
      )
      .paint(canvas, size);
  final image = await recorder.endRecording().toImage(_width, _height);
  final bytes = await image.toByteData();
  image.dispose();
  return bytes!.buffer.asUint8List();
}

double _difference(Uint8List a, Uint8List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum / a.length;
}

/// Lowest contrast between [text] and any pixel inside [area] (fractions).
double _worstContrast(Uint8List pixels, Rect area, Color text, Color? wash) {
  final light = text.computeLuminance();
  var worst = 21.0;
  for (
    var y = (area.top * _height).round();
    y < area.bottom * _height;
    y += 2
  ) {
    for (
      var x = (area.left * _width).round();
      x < area.right * _width;
      x += 2
    ) {
      final i = (y * _width + x) * 4;
      var pixel = Color.fromARGB(255, pixels[i], pixels[i + 1], pixels[i + 2]);
      if (wash != null) pixel = Color.alphaBlend(wash, pixel);
      final other = pixel.computeLuminance();
      worst = min(
        worst,
        (max(light, other) + 0.05) / (min(light, other) + 0.05),
      );
    }
  }
  return worst;
}

void main() {
  test('moving patterns join up where the loop restarts', () async {
    for (final world in worlds) {
      final start = await _paint(world, 1, 0);
      // Just before the restart must look like just after it.
      expect(
        _difference(await _paint(world, 1, 0.9999), start),
        lessThan(0.3),
        reason: '${world.id}: loop jumps',
      );
      expect(
        _difference(await _paint(world, 1, 0.4), start),
        greaterThan(0.1),
        reason: '${world.id}: nothing moves',
      );
      expect(
        (await _paint(world, 0, 0)).every((byte) => byte == 0),
        isTrue,
        reason: '${world.id}: visible before its entrance',
      );
    }
  });

  test('words stay readable on every pattern', () async {
    const title = Rect.fromLTRB(0.06, 0.085, 0.5, 0.11);
    const besidePortrait = Rect.fromLTRB(0.06, 0.57, 0.94, 0.81);
    const wholePage = Rect.fromLTRB(0.06, 0.13, 0.94, 0.85);
    final problems = <String>[];
    for (final world in worlds) {
      final wash = world.background.withValues(
        alpha: WorldBackground.quietWash,
      );
      var worstTitle = 21.0, worstQuote = 21.0, worstAlone = 21.0;
      for (final idle in [0.0, 0.2, 0.4, 0.6, 0.8]) {
        final pixels = await _paint(
          world,
          1,
          idle,
          background: world.background,
        );
        worstTitle = min(
          worstTitle,
          _worstContrast(pixels, title, world.muted, null),
        );
        worstQuote = min(
          worstQuote,
          _worstContrast(pixels, besidePortrait, world.text, null),
        );
        worstAlone = min(
          worstAlone,
          _worstContrast(pixels, wholePage, world.text, wash),
        );
      }
      for (final (name, worst) in [
        ('title', worstTitle),
        ('quote', worstQuote),
        ('quote without portrait', worstAlone),
      ]) {
        if (worst < 4.5) {
          problems.add('${world.id}: $name ${worst.toStringAsFixed(2)}');
        }
      }
    }
    expect(problems, isEmpty);
  });
}
