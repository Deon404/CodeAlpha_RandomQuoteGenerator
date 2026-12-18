# Design Spec: Kotodama

## Idea
**The quote is the hero; the world reacts to it.** The layout never moves. Colour, pattern and
motion change completely with each anime, so a tap feels like cutting to another show.

Three rules keep it minimal:
1. One quote, one speaker, one button. Nothing else asks for attention.
2. One signature effect per world, not five.
3. Motion is big during the change (about two seconds), then nearly still while you read.

## Layout (portrait)
```
┌──────────────────────────┐
│ DEATH NOTE               │  anime name, small, top left
│                          │
│                    死    │  giant kanji, cropped by the right edge,
│                          │  8% opacity, part of the background
│ The quote, large,        │
│ left aligned, up to      │  vertically centred
│ six lines.               │
│                          │
│ ━━                       │  accent bar, 32 × 4
│ L Lawliet                │  character name, clearly readable
│                          │
│ [      New Quote       ] │  full width, 56 high, in thumb reach
└──────────────────────────┘
```
- 8 dp grid, 24 dp side padding, safe areas respected. Max content width 480 dp on tablets.
- Left aligned: long lines are easier to read, and it looks like a title card.
- Quiet zone: beside a portrait, patterns stay calm where the words are. Without one, the middle
  of the screen is washed 82% towards the background colour; with text above 130%, all of it.
- No cards, shadows, app bar or menu.
- Character portrait: a slanted manga panel above the quote, left aligned so the kanji shows
  beside it. Accent-coloured block offset behind it, 3 dp border in the text colour.
  Left out when there is no image, the screen is too short, or system text is above 130%.

## Worlds
Text and button pairs below were measured and pass WCAG AA (4.5:1).

| World | Background | Text | Muted | Accent (button) | On accent | Second |
|---|---|---|---|---|---|---|
| Death Note | `#ECE6D8` | `#17130F` | `#5C5348` | `#A3121F` | `#FFFFFF` | `#17130F` |
| One Punch Man | `#FFD21F` | `#1A1405` | `#574707` | `#C4161C` | `#FFFFFF` | `#FFFFFF` |
| Solo Leveling | `#070B1C` | `#EAF2FF` | `#93A6CF` | `#4CC2FF` | `#04101F` | `#7A4DFF` |
| Mob Psycho 100 | `#1B1036` | `#FFF6FB` | `#C3B2E0` | `#FF5FA8` | `#1B0718` | `#35E0C2` |
| Parasyte | `#E3E8DC` | `#1B2418` | `#4E5B48` | `#8C1D3A` | `#FFFFFF` | `#7E9A6C` |
| Jujutsu Kaisen | `#0D0D12` | `#F4F1EC` | `#A5A2AD` | `#E5383B` | `#120304` | `#3D5AFE` |
| Demon Slayer | `#0E2F3A` | `#F2FAF8` | `#A3C6CB` | `#FF8A5B` | `#2A0F04` | `#4FB6C4` |
| Naruto | `#F47B20` | `#1C0F04` | `#3D2209` | `#14213D` | `#FFFFFF` | `#FFC85C` |
| One Piece | `#0F5E9C` | `#FFFFFF` | `#DDEEFB` | `#FFD166` | `#2A1C00` | `#E63946` |

Text uses only Text or Muted. Accent is for the button, the bar and shapes. Second is for the
pattern only. Anime name uses Muted; quote and character name use Text.

| World | Kanji | Pattern | Entrance (once) | Idle (slow) |
|---|---|---|---|---|
| Death Note | 死 death | Ruled notebook page, red margin line, ink blots | Text writes in from left to right | One ink blot spreads |
| One Punch Man | 拳 fist | Halftone dots, speed lines from one point | Lines burst out, screen kicks 6 dp once | Halftone breathes |
| Solo Leveling | 影 shadow | Thin system-window frame, shadow flames rising from below | Frame draws itself, then text snaps in | Shadow flames lick, sparks rise |
| Mob Psycho 100 | 心 heart | Wavy psychedelic contour bands | Counter runs 0 → 100%, bands ripple out | Bands drift |
| Parasyte | 寄 from 寄生 | Organic cells with curved veins | A blob splits into cells, one opens an eye | Cells squash and stretch, the eye looks around and blinks |
| Jujutsu Kaisen | 呪 curse | Brushed ink circle and strokes, red and blue orbs | Ink circle brushes itself closed | Orbs orbit slowly |
| Demon Slayer | 刃 blade | Seigaiha waves and one brushed arc | Arc slashes across, waves follow | Waves roll |
| Naruto | 忍 endure | Large hand-drawn spiral, drifting leaves | Smoke puff, spiral unwinds | Leaves fall |
| One Piece | 海 sea | Layered waves with a small boat, sun rays, dotted map route | Wave rises, route draws itself | Waves bob |

All shapes are original. No logos, faces, or costume patterns (see plan.md, Copyright).

## Typography
Bundled, so nothing is fetched at runtime.

| Use | Font | Size / weight |
|---|---|---|
| Quote | Barlow Condensed | 40 / 600, line height 1.12; step down to 34, then 28, to fit |
| Character | Barlow Condensed | 24 / 600 |
| Anime name | Barlow Condensed | 16 / 500, uppercase |
| Button | Barlow Condensed | 20 / 600 |
| Kanji | Dela Gothic One, subset to the nine glyphs above | 1.02 × screen width |

Condensed letters recall title cards and fit big text on a narrow phone. Respect system text
scaling: if the quote still does not fit at 28, the text block scrolls; it is never cut off.

## Motion
### New Quote (2400 ms in total)
| Time | What happens |
|---|---|
| 0–330 ms | Button presses to 0.96, light haptic. Old text fades and lifts 12 dp |
| 180–1425 ms | Next world floods out of the button as a circle with a rough ink edge, `easeInOutCubic` |
| 975–2400 ms | The new world's entrance plays. Words rise 16 dp and fade in, up to 80 ms apart, `easeOutCubic` (stagger compressed so long quotes still finish on time) |
| 900–1650 ms | Portrait slides in from the left and fades in, `easeOutCubic` |
| 1650–2400 ms | Accent bar grows, then the character name fades in |

- Taps during the first 1425 ms are ignored; after that a tap starts the next quote at once.
- The first quote floods from the centre, under the last pieces of the logo intro.
- Entrances that reveal text (Death Note, Solo Leveling) replace the word stagger.

### Logo intro (4700 ms, once when the app opens)
The name stands in two rows, KOTO over DAMA, in Dela Gothic One on `#0D0D12`.

| Time | What happens |
|---|---|
| 0–300 ms | Thin outline of all eight letters |
| 300–2020 ms | Two letters at a time, KO, TO, DA, MA: each pair lands in its own colour with impact lines, then cools to white as the next one lights up |
| 2150–3700 ms | Five colours sweep across the whole name in turn, each from another side, ending in white; 言霊 appears below |
| 3800 ms | A blade crosses the screen and the two halves slip apart |
| 3960–4700 ms | The name bursts into coloured pieces; the first quote starts underneath |

A tap skips to the blade. With reduced motion the intro is left out. Only the letters change
colour, never the whole screen.

### Sound
Made from scratch by `tool/make_sounds.py`, so there is no licence to worry about.

| When | Sound |
|---|---|
| A tap on New Quote that is accepted | Wooden tick and an ink drop |
| Each letter pair lands | Drum hit, higher each time |
| Each colour sweeps across | Rush of air, higher each time |
| The blade, 3800 ms | Slash, then the name shattering |

Quiet when the phone is on silent or vibrate. Uses the media volume and does not stop the user's
own music. Skipping the intro leaves only the slash.

### Idle
One shared 10 s loop, small movement; it must join up where it restarts. Pause when the app is in the background.

### Reduced motion
When `MediaQuery.disableAnimations` is true: 200 ms cross-fade, no flood, kick, counter or idle.

### Flashing
No full-screen flashing or strobing in any world. One kick or flood per tap only.

## Performance
- Target 60 fps on a mid-range phone, in profile mode.
- Separate layers, each in its own `RepaintBoundary`: still pattern, moving shapes, text.
- Painters take the animation through `repaint:`, so frames do not rebuild widgets.
- Build paths when the size or world changes, not inside `paint` on every frame.
- Start with `CustomPainter`. Move halftone to a fragment shader only if profiling shows a need.

## Accessibility
- Screen readers read the quote as one sentence: "{quote}. {character}, {anime}." Announce it on change.
- Background and kanji are excluded from semantics.
- Button label is always "New Quote". Touch target 56 dp.

## Icon and splash
- Icon: a speech bubble that rises into a spirit flame, cream brush ink with a pink core, on
  `#0D0D12`. Made from `assets/icon/icon.png` by `tool/make_icons.py`. App label: KOTODAMA.
- Splash: plain `#0D0D12` with no icon, so the logo intro follows without a visible cut.
