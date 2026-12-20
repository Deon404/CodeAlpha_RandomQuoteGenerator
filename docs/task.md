# Task Plan

Do **one task at a time**. A task is done only when its "Done when" line is true,
`flutter analyze` reports 0 issues and `flutter test` passes. Tick it with `[x]`.

## Phase 1: Working app (meets the whole Task 2 brief)
- [x] **1.1 Project setup**: run `flutter create --project-name kotodama --platforms android .` in this folder, create the folder structure from CLAUDE.md, lock portrait.
  - Done when: a placeholder screen runs on an emulator or phone.
- [x] **1.2 Quotes**: fill `quotes.json` following the quote rules in plan.md. Start with 2 per anime (18).
  - Done when: a test confirms unique ids, known anime ids, no empty fields, and text of 140 characters or fewer.
- [x] **1.3 Model, repository, deck**: with the shuffle-bag rules from plan.md.
  - Done when: tests with a seeded `Random` show every quote once per bag, no back-to-back repeat across a refill, and a different anime next whenever one is left.
- [x] **1.4 Quote screen**: final layout and fonts, flat world colours, New Quote button, no effects yet. Status bar icons turn light or dark to suit each world.
  - Done when: opening the app and each tap show a quote with its character and anime; the longest quote fits a 320 dp wide screen; at 200% text size nothing is cut off.

## Phase 2: Worlds and motion
- [x] **2.1 World system**: `AnimeWorld`, nine palettes, kanji font subset.
  - Done when: a contrast test passes 4.5:1 for text, muted and button text in all nine worlds.
- [x] **2.2 New Quote transition**: ink flood from the button, word stagger, haptic, tap handling.
  - Done when: 20 fast taps cause no error, stuck state or overlapping text.
- [x] **2.3 Reduced motion and lifecycle**: cross-fade mode; idle loops pause in the background.
  - Done when: widget tests cover both.
- [x] **2.4 First three backgrounds**: Death Note (quiet), One Punch Man (loud), Demon Slayer (flowing).
  - Done when: each has its pattern, entrance and idle motion, **and the look is approved before 2.5**.
- [x] **2.5 Other six backgrounds**: Solo Leveling, Mob Psycho 100, Parasyte, Jujutsu Kaisen, Naruto, One Piece.
  - Done when: each can be recognised with the anime name covered, and the quote is still easy to read.

## Phase 3: Finish
- [x] **3.1 All 54 quotes**: 6 per anime, each with a `source`.
  - Done when: the 1.2 test passes and checks for 6 per anime.
- [x] **3.1b Sound** (asked for by the owner): New Quote tap and logo intro, as in design.md.
  - Done when: each sound plays once at its moment, and none on silent.
- [ ] **3.2 Performance**: profile mode on a real phone.
  - Done when: transitions and idle run at about 60 fps in every world.
- [ ] **3.3 Accessibility**: screen-reader reading and announcement as in design.md.
  - Done when: checked with TalkBack on a phone.
- [x] **3.0 Logo intro** (asked for by the owner): animated name on opening, as in design.md.
  - Done when: it plays once, a tap skips it, and reduced motion leaves it out.
- [x] **3.0b Simpler intro** (asked for by the owner): one sweep, then a fire in the icon's colours, as in design.md.
  - Done when: every phase has been looked at on a phone or emulator.
- [x] **3.0c Minimal quote screen** (asked for by the owner): one signature per world, as in design.md.
  - Done when: all nine worlds and the New Quote motion have been looked at, and tests pass.
- [x] **3.4 Icon and splash**: as in design.md.
  - Done when: no white flash between the splash and the first world.

## Phase 4: Submit
- [x] **4.1 README**: features, screenshots (no demo GIF yet), how to run, series credits, unofficial fan-project note.
- [ ] **4.2 Release APK**: `flutter build apk --release`, installed and tested on a phone in airplane mode.
- [x] **4.3 GitHub**: own repository, `CodeAlpha_RandomQuoteGenerator` (check the naming in the CodeAlpha instructions). Push only after the owner says so.
