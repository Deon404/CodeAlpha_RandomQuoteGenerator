import 'package:flutter/painting.dart';

abstract final class AppText {
  static const String family = 'Barlow Condensed';

  /// Quote sizes to try, largest first.
  static const List<double> quoteSizes = [40, 34, 28];
  static const int quoteMaxLines = 6;

  // `inherit: false` keeps the theme's letter spacing out, so text on screen
  // wraps exactly where QuoteText measured it.
  static const TextStyle quote = TextStyle(
    inherit: false,
    textBaseline: TextBaseline.alphabetic,
    fontFamily: family,
    fontSize: 40,
    fontWeight: FontWeight.w600,
    height: 1.12,
  );

  static const TextStyle character = TextStyle(
    inherit: false,
    textBaseline: TextBaseline.alphabetic,
    fontFamily: family,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  /// Follows the character on the same line.
  static const TextStyle animeName = TextStyle(
    inherit: false,
    textBaseline: TextBaseline.alphabetic,
    fontFamily: family,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const String kanjiFamily = 'Dela Gothic One';

  static const TextStyle kanji = TextStyle(fontFamily: kanjiFamily, height: 1);
}
