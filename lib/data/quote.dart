import 'package:flutter/foundation.dart';

@immutable
class Quote {
  const Quote({
    required this.id,
    required this.anime,
    required this.character,
    required this.text,
    this.portrait,
  });

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    id: json['id'] as String,
    anime: json['anime'] as String,
    character: json['character'] as String,
    text: json['text'] as String,
    portrait: json['portrait'] as String?,
  );

  final String id;

  /// Id of the anime world this quote belongs to, such as `death_note`.
  final String anime;
  final String character;
  final String text;

  /// Image name in assets/characters, or null when there is no image.
  final String? portrait;

  Quote withoutPortrait() =>
      Quote(id: id, anime: anime, character: character, text: text);
}
