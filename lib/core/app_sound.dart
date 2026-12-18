import 'package:flutter/services.dart';

/// Short effects from assets/sounds, played by Android itself.
///
/// The names must match the files; MainActivity.kt loads them at start.
enum AppSound {
  tap,
  hit,
  swish,
  slash;

  static const MethodChannel channel = MethodChannel('kotodama/sound');

  /// Plays at once. A higher [rate] is faster and higher in pitch.
  ///
  /// Sound is an extra: on a platform without it nothing happens.
  void play({double rate = 1}) {
    channel
        .invokeMethod<void>('play', {'name': name, 'rate': rate})
        .catchError((_) {}, test: (e) => e is MissingPluginException);
  }
}
