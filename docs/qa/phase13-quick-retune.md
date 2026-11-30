# Phase 13 quick first-pass retune (before the preview): measured, not applied

**Report only. No gameplay change committed.** The brief was a small numbers-only retune that brings Hard against a
stand-in human back to about 50% (45-55). No numbers-only change moved it, so nothing was committed. One small
logic change would give Hard a knob (section 4). It needs the lead's call.

- **Build tested:** `dad1640` (branch `ccr-f5c087b2-3ojk5f`: P13-B3 / B4 types merged). Godot 4.3 stable, Linux,
  headless, `--fixed-fps 60 --quit-after 400000`.
- **Setup of every cell:** `--autoplay --no-countdown --court gym --ai-legacy 0 --difficulty <level>`. Half the games
  were `--quick-teams cornfield_kings,bridge_runners` and half were `bridge_runners,cornfield_kings`. `--ai-legacy 0`
  puts BLUE slot 0 on the Phase 12 brain as a human-like stand-in. His two teammates and all of RED read.
- **Isolation:** one `git archive` copy, imported once (clean, exit 0). Each run untarred its own copy with its own
  `XDG_DATA_HOME` in the scratchpad, and the copy was deleted after the run. At most 2 Godot processes ran at once.
  Candidate changes went into scratch copies only.
- **Runs:** 580 cell games, the tests below and 1 `--humantest`. Every game reached `FINAL` with exit 0.
  **0 `SCRIPT ERROR`**, 0 shot-clock violations, 1 side switch per game, nothing stuck.

## 1. Results (stand-in human, `--ai-legacy 0`)

SE = sqrt(p(1-p)/n), about 6.3 points at 60 games.

| Cell | Change (scratch copy unless "base") | Games | RED won (SE) | Shots | FG% | Length | Loser | Fouls | OOB | Intercepts | OREB | FG BLUE / RED |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Hard, base** | none | 60 | **56.7% (6.4)** | 57.2 (40-76) | 53.8 | 9.7 (7.3-12.3) | 15.9 (8-20) | 2.7 | 1.0 | 0.9 | 27.8% | 50.3 / 55.8 |
| Hard C1 | `Reads.READ_SHOOT_EV` 0.55 -> 0.50, `player.READ_PASS_SAFE_MIN` 0.75 -> 0.65 (both teams) | 60 | 65.0% (6.2) | 59.4 (39-87) | 53.3 | 10.0 | 16.4 | 2.6 | 1.3 | 0.8 | 25.7% | 49.6 / 55.0 |
| Hard C2 | read_strength 0.85 on every reader (the Hard value; BLUE's two readers too) | 60 | 55.0% (6.4) | 59.9 (42-82) | 52.9 | 10.2 (7.8-15.0) | 17.2 | 2.7 | 1.1 | 0.8 | 27.0% | 51.1 / 53.4 |
| Hard D1 | HARD row, RED only: read_strength x0.85 | 60 | 68.3% (6.0) | 58.1 (33-93) | 53.2 | 10.0 | 16.1 | 2.5 | 1.0 | 0.9 | 25.8% | 48.7 / 56.1 |
| Hard D2 | HARD row, RED only: read_strength x0.70 | 60 | 55.0% (6.4) | 57.5 (34-86) | 53.5 | 9.8 | 15.8 | 2.3 | 1.0 | 0.9 | 28.6% | 51.4 / 54.3 |
| Hard D3 | HARD row, RED only: read_strength x0.5, help_react +0.2 (Normal's read keys and more) | 60 | 60.0% (6.3) | 58.2 (43-76) | 53.8 | 9.8 | 16.6 | 1.9 | 1.1 | 0.9 | 27.5% | 52.5 / 53.8 |
| Hard Q | HARD row, RED only: shot_quality_min / _max x0.97 | 60 | 58.3% (6.4) | 55.8 (37-76) | 54.6 | 9.6 | 15.6 | 2.7 | 1.0 | 0.8 | 26.5% | 53.2 / 54.5 |
| **Normal, base** | none | 60 | **38.3% (6.3)** | 58.2 (42-73) | 54.4 | 9.8 | 16.5 | 2.7 | 1.1 | 0.9 | 26.3% | 54.3 / 52.9 |
| **Easy, base** | none | 60 | **30.0% (5.9)** | 55.0 (39-75) | 55.4 | 9.2 (6.6-12.4) | 15.6 | 2.5 | 0.9 | 0.7 | 26.1% | 56.7 / 52.7 |
| **LEGEND, base** (`--stars 72`) | none | 40 | **77.5% (6.6)** | 55.6 (41-73) | 55.4 | 9.4 | 16.0 | 2.6 | 0.8 | 0.6 | 28.6% | 49.9 / 59.6 |

Targets (baseline Quick Game RED, `phase13-baseline.md`, plan 6.2 within 5 points): Easy 22.7, Normal 35.3, Hard 45.3
(the brief: about 50, accept 45-55), LEGEND 66.7.

**Pooled Hard, all seven cells: 251/420 = 59.8% (SE 2.4).** P13-09 measured 61.7% before the type retune, and that
still holds. No cell differs from the others by more than about 1.5 SE. At 60 games a cell cannot resolve the 5-10
point step this pass needs, and none of the knobs tried came close to that.

Stats are in the bands in every cell: shots 55-60, FG 53-55%, 9.2-10.2 min, loser about 16, fouls about 2.5, OOB about 1,
OREB 26-29%, interceptions under 1, shot clock 0.

## 2. What the numbers say

1. **Changes on both teams are diluted.** In the stand-in setup BLUE has 2 readers and RED 3. A change to
   every reader (C1, C2) hits both teams, so the net edge barely moves. C1 even pointed the wrong way (+8, inside the noise).
2. **The read keys are weak knobs.** RED-only read_strength from 1.0 down to 0.5 with help_react +0.2 (D1-D3) left
   RED at 55-68%. A lower read_strength flattens the bar toward `READ_WEAK_BAR` 0.40. That makes RED less picky, and
   in practice it does not make RED much worse.
3. **Normal's and Easy's drop comes from the older keys.** D3 gives Hard Normal's read keys (and more), yet RED
   stays at 60%. Normal itself is at 38%. So most of the 22 points between Hard and Normal come from the Phase 3
   keys (shot_quality x0.94, the react delays, the jump and poke chances, fake_bite). shot_quality x0.97 alone
   (Q) gave 58.3%, inside the noise.
4. **Normal and Easy are close to today's.** Normal 38.3 vs 35.3 (+3, in the window). Easy 30.0 vs 22.7 (+7,
   1.2 SE). Their gaps to Hard stay about today's size: Hard - Normal 22 (today 10), Normal - Easy 8 (today 13). Only
   Hard is clearly high, and LEGEND too (77.5 vs 66.7, 40 games).

## 3. Why no numbers-only change can do it

`difficulty.gd` `_level_value()` returns the Hard value for HARD and LEGEND before it reads `LEVELS`. So no number in
`LEVELS` can touch Hard. `ratings.gd` `_level_keys_test()` (`--ratingtest`) also asserts that Hard and LEGEND play
read_strength 1.0 and help_react +0 (P13-08's design, plan 6.2: "LEGEND plays the Hard reads"). The only numbers
that do reach Hard are the reads.gd / player.gd constants, and those act on both teams (section 2.1). The D and Q
cells used a scratch patch of `_level_value()` (LEGEND maps to HARD, then the table is read).

## 4. Proposal for the lead (not applied)

- **A Hard row on the read brain only.** In `difficulty.gd` `value()`'s read branch, read an extra `READ_HARD`
  table (or a `HARD` row in `LEVELS` that only the read branch sees) for team 1 on Hard and LEGEND. The legacy branch
  stays untouched, so `--ai-legacy both` stays byte for byte. `--ratingtest`'s guard becomes "Hard at most the full
  read" and prints the row.
- **What to put in it:** the Phase 3 keys, not the read keys. Section 2.3 puts the Normal step at about -22 points on
  this setup. Hard needs about -10, so a starting point is about half of Normal's step:
  - shot_quality_min / _max x0.97
  - cross_react_min / _max +0.02
  - jump_react_min / _max +0.02
  - jump_chance / jumper_jump_chance / lob_jump_chance / poke_chance x0.95
  - poke_on_time x0.88
  - fake_bite x1.2
  - help_side x0.88

  These numbers are interpolated and untested. Measure them with 200 games.
- LEGEND shares the row (its edge stays `LEGEND_BONUS`). LEGEND at 77.5% would come down with Hard.
- Normal and Easy: leave them as they are until Hard is settled, then rescale to keep today's gaps.

## 5. Left for P13-14

- Decide section 4, then measure 200+ games per level, stand-in human and symmetric (plan 6.2). 60-game cells
  cannot resolve this pass's step.
- LEGEND on 200 games (40 here).
- Easy at 30.0 may need a little more off (today 22.7) once the Hard row has moved Hard.
- The P13-09 reads proposals (`READ_SHOOT_EV` 0.50, `READ_PASS_SAFE_MIN` 0.65) did not lower RED's edge (C1).
  Judge them on shot mix and interceptions only: in C1, shots 59.4 vs 57.2 and interceptions 0.8 vs 0.9.

## 6. Checks on HEAD (`dad1640`, unchanged)

| Check | Result |
|---|---|
| Import | PASS, exit 0, no errors |
| `--readtest` | READTEST OK |
| `--styletest` | STYLETEST OK (and READTEST OK) |
| `--ratingtest` | RATINGTEST OK (Easy 0.50 / +0.40 s, Normal 0.75 / +0.20 s, Hard and LEGEND 1.00 / +0) |
| `--humantest --no-countdown` (Hard) | FINAL 21-16, 7:10, `HUMANTEST steals timed 14/15`, blocks timed 3/5, exit 0 |
| `--ai-legacy both` byte for byte | not needed: nothing in `scripts/` changed |
| Screenshots | not taken: nothing visual changed |
