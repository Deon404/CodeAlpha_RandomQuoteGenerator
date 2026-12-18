# Kotodama (Random Quote Generator): AI Working Rules

Offline Flutter app that shows random anime quotes (CodeAlpha Internship Task 2).
Read `docs/plan.md` (scope, quote rules), `docs/design.md` (UI and motion) and
`docs/task.md` (what to build next).

## Tech stack (do not change without asking)
- Flutter 3.x stable, Dart 3, Android first, portrait only
- State: `ChangeNotifier` + `ListenableBuilder`
- Animation: built-in `AnimationController` and `CustomPainter`
- Data: `assets/data/quotes.json`, loaded with `rootBundle`
- **No runtime packages and no network calls**
- Dev only: `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash`

Dart package name: `kotodama`. App label: "KOTODAMA".

## Folder structure
```
assets/
  data/quotes.json
  icon/icon.png              # app logo from the owner; tool/make_icons.py makes the Android icons
  fonts/                     # font files + their OFL licence texts
  sounds/                    # made by tool/make_sounds.py; do not edit by hand
lib/
  main.dart
  app.dart                   # MaterialApp
  core/
    app_spacing.dart         # spacing, sizes
    app_motion.dart          # durations, curves
    app_text.dart            # text styles
    app_sound.dart           # effects, played by MainActivity.kt (SoundPool)
  data/
    quote.dart               # immutable model, fromJson
    quote_repository.dart    # loads and parses the JSON
    quote_deck.dart          # shuffle bag; takes a Random for tests
  worlds/
    anime_world.dart         # id, title, kanji, palette, painter factory
    worlds.dart              # the nine worlds; the only place with hex colours
    painters/                # one file per world
  features/intro/            # logo_intro, logo_painter, logo_art, intro_motion
  features/quote/
    quote_controller.dart
    quote_screen.dart
    widgets/                 # world_background, ink_reveal, quote_page, quote_text, character_portrait, idle_loop, new_quote_button
test/
```

## Coding rules
- Widgets never read JSON or pick quotes. Flow: repository, deck, controller, screen.
- No `if (anime == ...)` in widgets. Anything that differs per anime belongs in `AnimeWorld`.
- Colours, durations and sizes come from `worlds.dart` and `core/`, never inline.
- Painters: pass the animation via `repaint:`; cache paths; no allocation of paths per frame.
- Dispose every controller. Pause idle loops when the app is not in the foreground.
- Respect `MediaQuery.disableAnimations` and system text scaling.
- Use `const` where possible. No `print`. Split build methods over about 80 lines.

## Quote rules
- Never write a quote from memory and call it checked. Every entry needs a real `source`.
- If the wording or speaker cannot be confirmed, leave the quote out and say so.
- 140 characters or fewer; no major late-story spoilers.
- No lines about God or religion, or characters claiming to be a god (owner's choice).

## Workflow
1. Do **one task from `docs/task.md` at a time**. Do not start the next one unasked.
2. After each task run `flutter analyze` (0 issues) and `flutter test` (all pass).
3. For visual tasks, also run the app and look at it. Tests do not prove it looks good.
4. Tick the task and briefly say what changed and what was not checked.

## Do NOT
- Add a database, Firebase, login, API, ads, favourites, copy/share or filters without asking.
- Add official artwork, logos, anime fonts, music or costume patterns. One exception, the
  owner's choice: character portraits in `assets/characters/`. Git ignores them; never commit
  or publish them, and keep the app working without them.
- Add more text or controls to the main screen.
- Touch the neighbouring `Fitness Tracker App` folder.
