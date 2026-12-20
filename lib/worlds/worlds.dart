import 'package:flutter/painting.dart';

import 'anime_world.dart';
import 'painters/death_note.dart';
import 'painters/demon_slayer.dart';
import 'painters/jujutsu_kaisen.dart';
import 'painters/mob_psycho.dart';
import 'painters/naruto.dart';
import 'painters/one_piece.dart';
import 'painters/one_punch_man.dart';
import 'painters/parasyte.dart';
import 'painters/solo_leveling.dart';

/// Colours of the app icon and splash, shown before any world is chosen.
const Color brandInk = Color(0xFF0D0D12);
const Color brandPaper = Color(0xFFFDF1DE);
const Color brandFlame = Color(0xFFFD2068);

/// The nine worlds. Colours are explained in docs/design.md.
const List<AnimeWorld> worlds = [
  AnimeWorld(
    id: 'death_note',
    title: 'Death Note',
    kanji: '死',
    background: Color(0xFFECE6D8),
    text: Color(0xFF17130F),
    muted: Color(0xFF5C5348),
    accent: Color(0xFFA3121F),
    onAccent: Color(0xFFFFFFFF),
    second: Color(0xFF17130F),
    stillPattern: NotebookLines.new,
    movingPattern: InkBlots.new,
    textEntrance: TextEntrance.write,
  ),
  AnimeWorld(
    id: 'one_punch_man',
    title: 'One Punch Man',
    kanji: '拳',
    background: Color(0xFFFFD21F),
    text: Color(0xFF1A1405),
    muted: Color(0xFF574707),
    accent: Color(0xFFC4161C),
    onAccent: Color(0xFFFFFFFF),
    second: Color(0xFFFFFFFF),
    movingPattern: ImpactLines.new,
  ),
  AnimeWorld(
    id: 'solo_leveling',
    title: 'Solo Leveling',
    kanji: '影',
    background: Color(0xFF070B1C),
    text: Color(0xFFEAF2FF),
    muted: Color(0xFF93A6CF),
    accent: Color(0xFF4CC2FF),
    onAccent: Color(0xFF04101F),
    second: Color(0xFF7A4DFF),
    movingPattern: SystemWindow.new,
    textEntrance: TextEntrance.snap,
  ),
  AnimeWorld(
    id: 'mob_psycho',
    title: 'Mob Psycho 100',
    kanji: '心',
    background: Color(0xFF1B1036),
    text: Color(0xFFFFF6FB),
    muted: Color(0xFFC3B2E0),
    accent: Color(0xFFFF5FA8),
    onAccent: Color(0xFF1B0718),
    second: Color(0xFF35E0C2),
    movingPattern: PsychicBands.new,
  ),
  AnimeWorld(
    id: 'parasyte',
    title: 'Parasyte',
    kanji: '寄',
    background: Color(0xFFE3E8DC),
    text: Color(0xFF1B2418),
    muted: Color(0xFF4E5B48),
    accent: Color(0xFF8C1D3A),
    onAccent: Color(0xFFFFFFFF),
    second: Color(0xFF7E9A6C),
    movingPattern: LivingCell.new,
  ),
  AnimeWorld(
    id: 'jujutsu_kaisen',
    title: 'Jujutsu Kaisen',
    kanji: '呪',
    background: Color(0xFF0D0D12),
    text: Color(0xFFF4F1EC),
    muted: Color(0xFFA5A2AD),
    accent: Color(0xFFE5383B),
    onAccent: Color(0xFF120304),
    second: Color(0xFF3D5AFE),
    movingPattern: InkCircle.new,
  ),
  AnimeWorld(
    id: 'demon_slayer',
    title: 'Demon Slayer',
    kanji: '刃',
    background: Color(0xFF0E2F3A),
    text: Color(0xFFF2FAF8),
    muted: Color(0xFFA3C6CB),
    accent: Color(0xFFFF8A5B),
    onAccent: Color(0xFF2A0F04),
    second: Color(0xFF4FB6C4),
    movingPattern: BrushArc.new,
  ),
  AnimeWorld(
    id: 'naruto',
    title: 'Naruto',
    kanji: '忍',
    background: Color(0xFFF47B20),
    text: Color(0xFF1C0F04),
    muted: Color(0xFF3D2209),
    accent: Color(0xFF14213D),
    onAccent: Color(0xFFFFFFFF),
    second: Color(0xFFFFC85C),
    movingPattern: BrushSpiral.new,
  ),
  AnimeWorld(
    id: 'one_piece',
    title: 'One Piece',
    kanji: '海',
    background: Color(0xFF0F5E9C),
    text: Color(0xFFFFFFFF),
    muted: Color(0xFFDDEEFB),
    accent: Color(0xFFFFD166),
    onAccent: Color(0xFF2A1C00),
    second: Color(0xFFE63946),
    movingPattern: SeaAndBoat.new,
  ),
];

AnimeWorld worldFor(String animeId) =>
    worlds.firstWhere((world) => world.id == animeId);
