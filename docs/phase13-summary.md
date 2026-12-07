# Phase 13 summary: basketball intelligence (the new CPU brain)

Version stays 1.0.0. The web link and the release files in `build/release/` (not in git) are rebuilt from this commit
by the publish step (P13-22): the web ZIP and the debug APK (the signed APK needs the owner's key,
`docs/release/ANDROID.md`). The `/preview/` page you played at check 1 is an older build; the main game now has
everything it had, plus the retune.

## What is new
- **A smarter CPU, for everyone the computer plays.** That is the other crew, your two CPU teammates, Quick Game, the
  era teams and Legends. It never steers you, and CALL works as before.
  - **On offense** it looks at how good a shot is before it takes it. It passes up bad jumpers (about 7 bad shots a
    game before, under 1 now), unless the shot clock is nearly out. It finds the open teammate through a clear lane,
    and resets the play when a big man waits at the rim.
  - **Off the ball** it moves to open spots and keeps space. It drifts to the open side on a drive and cuts back door
    when its man watches the ball. On the break it fills the lanes, and it only pushes the ball when it has the
    numbers.
  - **On defense** it helps on drives, rotates, closes out on shooters and gets back on the break.
- **Six player types.** SLASHER, SHOOTER, PLAYMAKER, POST, LOCKDOWN and ALL-AROUND, set from each player's role and
  stats and kept for good. A type trades one habit for another, it never only adds. SHOOTER takes more 2s from deep
  but is a weak defender, as you asked. A legend's type comes from his rating shape, and he keeps his signature move.
- **Eight boss playstyles**, style only (no new move, art or stat):
  - Mayor, COMMISSIONER: walks it up and works the clock.
  - Big Lou, NO FLY ZONE: guards the rim, and guards tighter whoever scores on him.
  - Smoke, LOW AND SLOW: posts up and uses the clock.
  - Gator, SECOND LINE: runs every play.
  - Ridge, HIGH ALTITUDE: shoots from deep and never stops moving.
  - Downpour, STORM FRONT: picks you up in the backcourt.
  - Sunset, RIPTIDE: waits, then makes one all-out drive.
  - King, THE CLOSER: sets his crew up, then takes over near 21.
  A drafted boss plays his style for you too.
- **Style tags on the player cards.** They show on the lineup, draft, recruit, CREW and Hall cards. A boss shows his
  playstyle in gold, and a legend's type is in his chapter's color.
- **BALL!** (your pick, look A). While you hold the ball, your most open CPU teammate shows a BALL! bubble over his
  head in the team color. It is a hint only: no sound, and it changes nothing in play.
- **The levels, retuned to how hard they were before** (smarter, not harder). This is every change you took at check
  2: a softer LEGEND row, a new Normal row, and Legends games on Hard and LEGEND reading plain Hard. Firewall is back
  to "score 5", and the Present's challenges are a step tougher on Normal (`challenge_avg` 74).
- **No save change.** Trip, Legends and settings files are as before. A Phase 12 build still opens Phase 13 saves.

## How to try it on the tablet
Play at https://kirmalo.github.io/road-trip-hoops/, or download the repo ZIP and re-import it in the Godot editor.
Saves, stars and Legends progress carry over. Then:
1. **A Quick Game on your usual level.** Watch the CPU pass to the open man and help on your drives. Hold the ball and
   look for the BALL! bubble on your teammate, then pass to him.
2. **A few boss games** (replays from the trip map, any level). Each boss should feel different, for example Mayor
   working the clock, Downpour picking you up in the backcourt, or King taking over near 21.
3. **The cards.** Look at the style tags on the lineup, the draft, the CREW list and the Hall.
4. **For the questions below:**
   - a late boss game on Normal (Denver, Seattle, Los Angeles or New York, a replay from the map);
   - two or three Chapter 3 challenges on Hard (Stretch and Deep End are the easiest);
   - Freight on Hard (Chapter 2);
   - Firewall on Normal (Chapter 4).

## QA
The reports are `docs/qa/phase13-*.md`, and the final one is `docs/qa/phase13.md`: release-ready, with three WATCH
items and no new bugs. The final build played 736 games with 0 script errors and 0 shot-clock violations, and every
game ended. All test drivers pass: the whole trip, the four Legends chapters (84/84), the animation check on all 352
sheets (P13-B5 fixed), the screens and the BALL! bubble (P13-B6 fixed).
- **A normal game now:** about 55 shots at 55% made, about 9 minutes, the loser at about 16, 2-3 fouls, about 1 out
  of bounds, offensive rebounds 26%, and under 1 interception a game (Phase 12: about 3). The CPU throws fewer risky
  passes, so steals of passes are rarer. Team balance shows no lean.
- **Levels** (the share the CPU crew wins against a stand-in for you, which plays the Phase 12 way; target in
  brackets):
  - Easy 22% (23);
  - Normal 36% (35);
  - Hard 47% (about 45-50);
  - LEGEND about 70% (67; 71% on the final build, 68% before).
- **Legends on Hard:**
  - the 24 challenges are met 42% of the time (Phase 12: 40%), the finales 46%;
  - Chapter 1 42%, Chapter 2 46%, Chapter 3 **53%** (Phase 12: 40%), Chapter 4 27%;
  - Chapter 3 on Normal 50%, on target;
  - the three "hardest on purpose" ones hold: Lockbox 8%, Switch 19%, Firewall 8% (Hard and Normal together).
- **The trip ramp** (boss games):
  - your strongest possible crew on Hard loses 47% (Phase 12: 50%);
  - the weakest crew a trip can field, on Normal, loses 56% overall (Phase 12: 41%). That is on the old number in
    Hometown to New Orleans, but it loses **79%** from Denver to New York (Phase 12: 50%).
- **Types:** all within about 6 points of ALL-AROUND. SHOOTER is a little below, as a weak defender should be (48%
  against 54%), and about 39% of his shots are 2s from deep.

## Known issues and notes
- **WATCH: the last four cities on Normal with a weak crew.** In the test, the weakest crew lost 79% of the Denver to
  New York boss games (24 games; Phase 12 50%). The first four cities are unchanged. It may partly be chance. (Q1)
- **WATCH: Chapter 3 on Hard** plays about as easy as Chapter 3 on Normal (53% met against 50%). Stretch is met 85% on
  Hard and 77% on Normal (Phase 12: 48% and 60%). (Q2)
- **WATCH: Freight on Hard** was met 83% (10 of 12) against 30% in Phase 12. It was high in all three Phase 13
  measurements. Freight on Normal was not measured on the final build. (Q3)
- **Firewall on Normal: 0 of 13 met.** The test's "you" is a CPU player who scores about 2 points a game. You, with
  the ball in your hands, will likely score more. Firewall stays the hardest of Chapter 4, as planned. (Q4)
- Some numbers were not measured again on the final build, so they are from the preview build:
  - Legends on Normal for Chapters 1, 2 and 4 (54.8% together). They may now play a little easier, since the new
    Normal row is in.
  - The era teams in Quick Game: the Present about 51% against the crews, the Grandfathers about 59% on OLD GYM. You
    kept these at check 2.
  - The Fathers and New Generation era teams were not measured in Phase 13.
- The CPU-against-CPU check of each level was not run. The levels were tuned against the stand-in human only, which is
  what you took at check 2.
- Screens:
  - The Fathers' mint chip is low in contrast (still readable thanks to its outline).
  - COMMISSIONER is small text on the CREW list.
  - Four of the six New Generation legends read as SLASHER, which follows their rating shapes.
- Test output only (no effect on play): P13-B1 and P13-B2, still on the board.
- Next, from your plan (VISION "Monetization"): the free demo and the $2.99 full game come after this phase.

## Open for the owner
- Q1. The last four trip cities (Denver to New York) on Normal, with a weak crew: in the test they lose 79% of the boss
  games (Phase 12: 50%). How do they feel?
  - a) Fine or unsure: measure 32 more games first, and only then change anything (recommended)
  - b) Too hard: lower the opponents of the last three cities (Seattle, Los Angeles, New York) 2 points each now (this
    also makes them easier for a strong crew on Hard, which is on target today)
  - c) Keep it: the end of the trip should be tough
- Q2. Chapter 3 (the Present) on Hard plays about as easy as on Normal (53% met against 50%; Phase 12: 40% on Hard):
  - a) Make Stretch's race harder (it is the easiest, met 85% on Hard and 77% on Normal), on both levels, then measure
    again (recommended: a data change only)
  - b) Make only Chapter 3's Hard harder (needs a small code change)
  - c) Keep it as it is
- Q3. Freight on Hard is met 83% of the time (Phase 12: 30%):
  - a) "Hold Freight under 6" instead of 7, on both levels, with Normal measured too, and his story line updated
    (recommended)
  - b) Keep it as it is
  - c) Change Hard only (needs a small code change)
- Q4. Firewall on Normal (score 5 yourself, and win): the test's CPU "you" never met it (0 of 13). How is it in your
  hands?
  - a) Keep it: it is the hardest of Chapter 4 on purpose (recommended)
  - b) Too hard on Normal: hand "you" the ball more often in that challenge (needs a small code change)
  - c) Back to "score 4" (in the test, 4 gave the same result)

Still open from Phase 12 (`docs/phase12-summary.md`). Answer these too, if you have a moment:
- Phase 12 Q1. Chapter 4 on the tablet. It now measures 27% on Hard (Phase 12: 33%):
  - a) About right
  - b) Too hard (say which ones)
  - c) Too easy (say which ones)
- Phase 12 Q2. Overclock's leg braces in his own kit:
  - a) Keep them as they are
  - b) A brighter chrome strut
  - c) The light line in white or violet instead of lime
- Phase 12 Q4. The test `--legends-test-four` only swaps the real Chapter 4 for stand-ins:
  - a) Keep it, marked "stand-in only"
  - b) Retire it (and `-three` / `-two`)

(Phase 12 Q3, what comes after Legends, was answered by Phase 13 itself, and the two music loops were fine.)
