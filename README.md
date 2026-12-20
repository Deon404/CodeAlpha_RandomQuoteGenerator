<img src="assets/icon/icon.png" width="96" alt="KOTODAMA logo: a speech bubble drawn as a brush-ink flame">

# KOTODAMA

A random quote generator where every anime has its own animated world. Tap
**New Quote** and ink floods the screen from your finger into the next one.

Built with Flutter for the CodeAlpha App Development internship
(Task 2: Random Quote Generator).

![Six of the nine worlds: One Punch Man, Mob Psycho 100, One Piece, Demon Slayer, Death Note and Solo Leveling](docs/screenshots.jpg)

## Features

- 54 quotes with the speaker's name, six from each of nine anime
- Nine worlds, each with its own colours and one moving signature shape, all drawn in code
- Shuffled so that no quote repeats until all 54 have been shown
- Animated logo intro (tap to skip), with sound and haptics
- Sounds stay off when the phone is on silent or vibrate
- A simple cross-fade when the phone is set to reduce motion
- Works fully offline: no account, no network calls, no runtime packages

## Run it

You need the Flutter SDK (made with 3.41, Dart 3.11) and an Android phone or
emulator.

```
flutter pub get
flutter run
```

Run the tests with `flutter test`.

## How it works

`quotes.json` → `QuoteRepository` → `QuoteDeck` (shuffle bag) →
`QuoteController` → `QuoteScreen`

| Folder | What is in it |
| --- | --- |
| `lib/data` | Quote model, JSON loading and the shuffle bag |
| `lib/worlds` | Colours and background painter for each anime |
| `lib/features` | Quote screen and logo intro |
| `lib/core` | Spacing, motion, text styles and sound |
| `tool` | Scripts that make the sounds and icons, and measure frame times |
| `docs` | Plan, design and task list |

Animations use Flutter's own `AnimationController` and `CustomPainter`. Sounds
are played by a small piece of Kotlin with Android's `SoundPool`.

## Character portraits

The app can show a portrait beside each quote. Those images belong to their
owners, so they are not in this repository, and the app shows the world's kanji
instead. See [assets/characters/README.md](assets/characters/README.md) to add
your own.

## Credits

Quotes are from Death Note, One Punch Man, Solo Leveling, Mob Psycho 100,
Parasyte, Jujutsu Kaisen, Demon Slayer, Naruto and One Piece. Each entry in
[quotes.json](assets/data/quotes.json) lists the page it was checked against;
wording can differ between translations.

Fonts: Barlow Condensed and Dela Gothic One, under the SIL Open Font License.

This is an unofficial fan project made for learning. It is not connected to or
endorsed by the creators or publishers of these series.
