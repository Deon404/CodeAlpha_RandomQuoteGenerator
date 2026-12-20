// Measures frame times on a phone: the intro, then taps and idle in each world.
//
//   flutter build apk --profile -t tool/perf_main.dart
//   (add --dart-define=WORLDS=naruto,one_piece for some worlds only)
//
// Results go to the log as lines starting with PERF. Not part of the app.
// ignore_for_file: avoid_print
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kotodama/app.dart';
import 'package:kotodama/data/quote.dart';
import 'package:kotodama/data/quote_repository.dart';
import 'package:kotodama/features/intro/intro_motion.dart';

const _only = String.fromEnvironment('WORLDS');
const _worlds = [
  'death_note',
  'one_punch_man',
  'solo_leveling',
  'mob_psycho',
  'parasyte',
  'jujutsu_kaisen',
  'demon_slayer',
  'naruto',
  'one_piece',
];

class _OneWorld extends QuoteRepository {
  _OneWorld(this.anime);
  final String anime;

  @override
  Future<List<Quote>> load() async => [
    for (final quote in await super.load())
      if (quote.anime == anime) quote,
  ];
}

final _frames = <FrameTiming>[];

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  binding.addTimingsCallback(_frames.addAll);

  runApp(KotodamaApp(key: UniqueKey()));
  await _measure('intro', IntroMotion.duration);
  for (final anime in _only.isEmpty ? _worlds : _only.split(',')) {
    runApp(
      KotodamaApp(
        key: UniqueKey(),
        repository: _OneWorld(anime),
        showIntro: false,
      ),
    );
    await Future<void>.delayed(const Duration(seconds: 4));
    for (var i = 0; i < 3; i++) {
      _tap();
      await _measure('$anime tap', const Duration(milliseconds: 2500));
    }
    await _measure('$anime idle', const Duration(seconds: 5));
  }
  print('PERF done');
}

void _tap() {
  void visit(Element element) {
    final widget = element.widget;
    if (widget is FilledButton) {
      widget.onPressed!();
    } else {
      element.visitChildren(visit);
    }
  }

  WidgetsBinding.instance.rootElement!.visitChildren(visit);
}

Future<void> _measure(String name, Duration length) async {
  // Timings arrive in batches, up to a second late in profile mode.
  final from = DateTime.now();
  await Future<void>.delayed(length);
  final to = DateTime.now();
  await Future<void>.delayed(const Duration(milliseconds: 1200));
  final frames = _frames.where((f) {
    final at = f.timestampInMicroseconds(FramePhase.rasterFinishWallTime);
    return at >= from.microsecondsSinceEpoch && at <= to.microsecondsSinceEpoch;
  }).toList();
  _frames.clear();
  if (frames.isEmpty) return print('PERF $name | no frames');
  final ui = [for (final f in frames) f.buildDuration.inMicroseconds / 1000]
    ..sort();
  final raster = [
    for (final f in frames) f.rasterDuration.inMicroseconds / 1000,
  ]..sort();
  String spread(List<double> v) => [
    0.5,
    0.9,
    0.99,
  ].map((p) => v[(p * (v.length - 1)).round()].toStringAsFixed(1)).join('/');
  final fps = frames.length * 1e6 / to.difference(from).inMicroseconds;
  final slow = frames.where(
    (f) =>
        f.buildDuration.inMicroseconds > 16667 ||
        f.rasterDuration.inMicroseconds > 16667,
  );
  print(
    'PERF $name | fps ${fps.toStringAsFixed(1)} | ui ${spread(ui)} '
    'max ${ui.last.toStringAsFixed(1)} | raster ${spread(raster)} '
    'max ${raster.last.toStringAsFixed(1)} | slow ${slow.length}/${frames.length}',
  );
}
