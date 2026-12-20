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
│ ╱▔▔▔▔▔▔▔▔╲               │  portrait, slanted, no frame
│ │portrait│   (signature) │  the world's one signature beside it
│ ╲________╱               │
│                          │
│ The quote, large,        │
│ left aligned, up to      │  vertically centred in its space
│ six lines.               │
│                          │
│ L Lawliet · Death Note   │  one line: who, and which anime
│                          │
│ [      New Quote       ] │  full width, 56 high, in thumb reach
└──────────────────────────┘
```
- 8 dp grid, 24 dp side padding, safe areas respected. Max content width 480 dp on tablets.
- Left aligned: long lines are easier to read, and it looks like a title card.
- Quiet zone: beside a portrait, patterns stay calm where the words are. Without one, the middle
  of the screen is washed 82% towards the background colour; with text above 130%, all of it.
- No cards, shadows, app bar or menu.
- Character portrait: a slanted manga panel above the quote, left aligned, without border or
  block. Left out when there is no image, the screen is too short, or system text is above 130%.
- Giant kanji, cropped by the right edge at 8% opacity: only where no portrait is shown.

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

Text uses only Text or Muted. Accent is for the button and shapes. Second is for the
pattern only. The anime name uses Muted; quote and character name use Text.

One signature per world. Before adding a shape, take one away.

| World | Kanji | Signature | Entrance (once) | Idle (slow) |
|---|---|---|---|---|
| Death Note | 死 death | Ink blot running down, on faintly ruled paper | Text writes in from left to right | The blot swells |
| One Punch Man | 拳 fist | Halftone in the top right corner, a few white speed lines | Lines burst out | Halftone breathes |
| Solo Leveling | 影 shadow | Thin system-window frame, low shadow flames | Frame draws itself, then text snaps in | Flames lick |
| Mob Psycho 100 | 心 heart | A few wide, faint psychic bands | Bands ripple out | Bands drift |
| Parasyte | 寄 from 寄生 | One cell with an eye | Cell swells in, the eye opens | Cell squashes, the eye looks around and blinks |
| Jujutsu Kaisen | 呪 curse | Brushed ink circle, one red orb | Circle brushes itself closed | Orb goes round |
| Demon Slayer | 刃 blade | One brushed arc | Arc slashes across | Arc sways |
| Naruto | 忍 endure | Large brushed spiral | Spiral unwinds | Spiral sways |
| One Piece | 海 sea | Calm sea with one small boat | Sea rises | Boat bobs |

All shapes are original. No logos, faces, or costume patterns (see plan.md, Copyright).

## Typography
Bundled, so nothing is fetched at runtime.

| Use | Font | Size / weight |
|---|---|---|
| Quote | Barlow Condensed | 40 / 600, line height 1.12; step down to 34, then 28, to fit |
| Character | Barlow Condensed | 24 / 600 |
| Anime name, same line | Barlow Condensed | 20 / 500 |
| Button | Barlow Condensed | 20 / 600 |
| Kanji | Dela Gothic One, subset to the nine glyphs above | 1.02 × screen width |

Condensed letters recall title cards and fit big text on a narrow phone. Respect system text
scaling: if the quote still does not fit at 28, the text block scrolls; it is never cut off.

## Motion
### New Quote (1800 ms in total)
| Time | What happens |
|---|---|
| 0–250 ms | Button presses to 0.96, light haptic. Old text fades and lifts 12 dp |
| 135–1070 ms | Next world floods out of the button as a circle with a rough ink edge, no rim or droplets, `easeInOutCubic` |
| 675–1240 ms | Portrait slides in from the left and fades in, `easeOutCubic` |
| 730–1800 ms | The signature plays its entrance. Words rise 16 dp and fade in, up to 60 ms apart, `easeOutCubic` (stagger compressed so long quotes still finish on time) |
| 1350–1800 ms | The name line fades in |

- Taps during the first 1070 ms are ignored; after that a tap starts the next quote at once.
- The first quote takes 2400 ms instead and has no ink flood: the logo intro fades into its
  plain colour, then the signature fades in with the portrait.
- Entrances that reveal text (Death Note, Solo Leveling) replace the word stagger.

### Logo intro (3250 ms, once when the app opens)
The name stands small (60% of the width) in two rows, KOTO over DAMA, in Dela Gothic One on `#0D0D12`. Only the
icon's colours: KOTO in pink `#FD2068`, DAMA in cream `#FDF1DE`.

| Time | What happens |
|---|---|
| 0–200 ms | Plain dark screen, the same as the splash |
| 200–900 ms | The name appears from left to right in one sweep with a soft edge, `easeInOutCubic` |
| 900–1400 ms | It holds still |
| 1400–2700 ms | Fire climbs the screen once and burns the name away: three smooth tongues, pink with a cream border. Everything below is solid pink |
| 2700–2800 ms | The pink holds still while the first quote is built, so that the fire does not stutter |
| 2800–3250 ms | The pink fades into the plain colour of the first world |

A tap skips to the fire. With reduced motion the intro is left out. Keep it to these
movements: no cuts, brush strokes, sparks, smoke, glow or extra text.

### Sound
Made from scratch by `tool/make_sounds.py`, so there is no licence to worry about.

| When | Sound |
|---|---|
| A tap on New Quote that is accepted | Wooden tick and an ink drop |
| The name sweeps in, 200 ms | Rush of air |
| The fire, 1400 ms | Soft whoosh with a few crackles |

Quiet when the phone is on silent or vibrate. Uses the media volume and does not stop the user's
own music. Skipping the intro leaves only the second one.

### Idle
One shared 10 s loop, small movement; it must join up where it restarts. Pause when the app is in the background.

### Reduced motion
When `MediaQuery.disableAnimations` is true: 200 ms cross-fade, no flood or idle.

### Flashing
No full-screen flashing or strobing in any world. One flood per tap only.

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
