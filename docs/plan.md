# Plan: Kotodama, an anime quote app

CodeAlpha App Development internship, Task 2 (Random Quote Generator).

*Kotodama* (言霊) is the Japanese belief that words carry a spirit. In this app each quote
brings its anime's world with it: the colours, pattern and motion change with the words.

## Goal
Meet every Task 2 requirement with a screen an anime fan wants to keep tapping.

| Task 2 requirement | How the app meets it |
|---|---|
| Random quote on every app open | One is drawn at launch, after the splash |
| "New Quote" button, different quote each click | Shuffle bag: no quote repeats until all have been shown |
| Text and author clearly shown | Large quote; below it the character who says it, then the anime |
| Clean and minimal UI | One screen, one quote, one button. The spectacle is in the background and the transition |

## Scope
**In:** one screen, nine anime worlds, 54 quotes (6 per anime), offline JSON, animated
transitions, reduced-motion support, app icon, splash, README with screenshots and a demo.

**Out:** database, Firebase, login, API calls, favourites, copy/share, anime filter, music.
None are in the brief. Ask before adding any.

## The nine worlds
Characters are suggestions for who to quote; balance them so one lead does not dominate.

| Id | Anime | Characters | Quote themes |
|---|---|---|---|
| `death_note` | Death Note | L, Light Yagami, Ryuk, Soichiro Yagami | Justice, power, boredom |
| `one_punch_man` | One Punch Man | Saitama, Genos, Mumen Rider | Effort, being a hero, humility |
| `solo_leveling` | Solo Leveling | Sung Jinwoo, Cha Hae-In, Yoo Jinho | Growth, fear, survival |
| `mob_psycho` | Mob Psycho 100 | Mob, Reigen, Ritsu, Dimple | Kindness, changing yourself |
| `parasyte` | Parasyte -the maxim- | Migi, Shinichi Izumi, Reiko Tamura | Humanity, life, instinct |
| `jujutsu_kaisen` | Jujutsu Kaisen | Gojo, Nanami, Yuji, Nobara, Megumi | Death, duty, strength |
| `demon_slayer` | Demon Slayer | Tanjiro, Rengoku, Giyu, Zenitsu, Shinobu | Perseverance, compassion |
| `naruto` | Naruto / Shippuden | Naruto, Itachi, Jiraiya, Kakashi, Pain | Bonds, pain, never giving up |
| `one_piece` | One Piece | Luffy, Zoro, Robin, Dr. Hiriluk, Ace | Freedom, dreams, crew |

## Quote data
`assets/data/quotes.json`, one object per quote:

```json
{
  "id": "naruto_01",
  "anime": "naruto",
  "character": "Jiraiya",
  "text": "...",
  "source": "Where it was checked: episode, or page URL"
}
```

Research finding: fan quote sites disagree on wording, mix anime, manga and webtoon lines, and
rarely give episodes. A wrong speaker is the first thing a fan will notice. So:

1. Use only lines actually spoken in the series, by the named character.
2. Check each one against the episode's official subtitles, or two independent sources.
   Record it in `source`. If it cannot be confirmed, replace it.
3. Keep them short: 140 characters or fewer, one or two sentences.
4. Avoid major late-story spoilers.
5. No lines about God or religion, or characters claiming to be a god.

Starting points (leads to check, not proof): [Animechan](https://animechan.io),
[Anime Characters Database](https://www.animecharactersdatabase.com) (some entries have episode
and timestamp), [MagicalQuote](https://www.magicalquote.com).

## Random logic
- Shuffle all 54 quotes into a bag and draw from it. Refill when it is empty.
- Prefer a quote from a different anime than the last one, so every tap changes the world.
- Never show the same quote twice in a row, including across a refill.
- The bag lives in memory. After a restart a quote may reappear by chance; that is fine.

## Technical approach
- **Flutter**, same as Task 3. Android first, portrait.
- **No runtime packages.** `ChangeNotifier` is enough state for one screen, and built-in
  `AnimationController` and `CustomPainter` cover the motion.
- **Backgrounds are drawn in code**, so they are original, sharp at any size, and add no images.
- Flow: `quotes.json` → `QuoteRepository` → `QuoteDeck` (bag) → `QuoteController` → `QuoteScreen`.

## Copyright
This is an unofficial, non-commercial fan project for an internship.
- No logos, anime fonts or music. Anime names are plain text.
- Character portraits (`assets/characters/`) are official art, used for the owner's own build.
  Git ignores them. An APK built with them contains them too, so do not publish that APK.
- Worlds suggest a mood with original shapes and traditional patterns such as seigaiha (waves).
- Do not copy character costume patterns. Japan's Patent Office refused trademarks on the Tanjiro,
  Nezuko and Zenitsu patterns, but **registered** those of Giyu, Shinobu and Rengoku
  ([Anime News Network](https://www.animenewsnetwork.com/interest/2021-10-04/shueisha-fails-appeal-for-tanjiro-nezuko-zenitsu-pattern-trademarks/.178121)).
- The README credits each series and says the app is not affiliated with the rights holders.
- Publishing on the Play Store would need a separate rights check.

## Risks
| Risk | Response |
|---|---|
| Wrong or misattributed quotes | `source` on every entry; a test rejects empty ones |
| Nine backgrounds take too long | Build three first (task 2.4), review the look, then do six |
| Animation stutters on cheap phones | Cache still layers, move only a few shapes, profile on a real phone |
| Effects overpower the words | Contrast test, quiet zone behind the text, reduced-motion mode |

## Done when
All tasks in [task.md](task.md) are ticked, the app runs offline on a real Android phone, and the
README shows screenshots and a short demo.
