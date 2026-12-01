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

## 7. P13-14 first pass applied: the read brain's Hard row (and an Easy nudge)

**Gameplay change, read brain only.** Section 4's proposal, measured and tuned. Built on `77e0990`.

### What changed

- `scripts/difficulty.gd`: a new `READ_HARD` row. `value()`'s read branch now asks `_read_level_value()`: on HARD
  and LEGEND it applies `READ_HARD` to the Hard value (LEGEND keeps its `rating_bonus()` edge on top). Normal still
  reads its `LEVELS` row unchanged. The legacy branch still calls `_level_value()`, which is unchanged, so the legacy
  brain never sees either new row. `read_level_value()` is public for `--ratingtest`.
- `READ_HARD` (Phase 3 keys only; read_strength stays 1.0 and help_react stays +0 on Hard):
  shot_quality_min / _max x0.965, cross_react_min / _max +0.025, jump_react_min / _max +0.025, jump_chance /
  jumper_jump_chance / lob_jump_chance / poke_chance x0.94, poke_on_time x0.86, fake_bite x1.22, help_side x0.86.
  That is about 0.45 of Normal's step.
- `READ_EASY` (read brain, on top of Easy's `LEVELS` row): shot_quality_min / _max x0.96, poke_on_time x0.88,
  help_side x0.85.
  **Not a `LEVELS` change, unlike the brief.** Easy's `LEVELS` row is also read by the legacy brain, so a `LEVELS`
  number would have changed `--ai-legacy both --difficulty easy` from Phase 12. A read-only row keeps legacy Easy byte
  for byte (checked below). Lead: say if you'd rather have it in `LEVELS`.
- `scripts/ratings.gd` `_level_keys_test()`: the guard is relaxed and now reads `read_level_value()`. It still checks
  read_strength and help_react on every level: each within the full read; LEGEND equal to Hard; Normal no stronger
  than Hard; Easy no stronger than Normal. It prints the Hard / LEGEND row. Every `READ_HARD` key must sit between
  plain Hard and Normal, and LEGEND must match Hard. It prints the Easy row, and each `READ_EASY` key may only take
  Easy further the way its `LEVELS` rule already goes.

### Results (stand-in human, same setup as section 1, half the games with each team order)

| Cell | Row | Games | RED won (SE) | Kings BLUE / Runners BLUE | Shots | FG% | Length | Loser | Fouls | OOB | Int | OREB | FG BLUE / RED |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Hard v1 | the report's start (x0.97, +0.02, x0.95, x0.88, x1.2, x0.88) | 80 | 56.2% (5.5) | 62.5 / 50.0 | 56.0 | 53.6 | 9.5 | 15.2 | 2.6 | 1.1 | 0.8 | 26.2% | 50.8 / 55.0 |
| Hard v2 | x0.96, +0.03, x0.93, x0.84, x1.25, x0.84 | 80 | 35.0% (5.3) | 37.5 / 32.5 | 56.0 | 55.3 | 9.6 | 16.2 | 2.7 | 1.0 | 0.8 | 27.5% | 55.9 / 53.1 |
| **Hard v3 (committed)** | x0.965, +0.025, x0.94, x0.86, x1.22, x0.86 | 80 | **47.5% (5.6)** | 55.0 / 40.0 | 56.5 | 54.4 | 9.5 | 15.8 | 2.6 | 1.1 | 0.7 | 27.0% | 52.5 / 54.6 |
| **LEGEND** (`--stars 72`) | v3 | 60 | **60.0% (6.3)** | 70.0 / 50.0 | 57.4 | 54.1 | 9.6 | 16.2 | 2.7 | 1.1 | 0.7 | 26.4% | 51.7 / 55.4 |
| **Normal** | unchanged | 60 | **33.3% (6.1)** | 26.7 / 40.0 | 56.7 | 54.9 | 9.6 | 16.5 | 2.7 | 1.1 | 0.7 | 25.9% | 54.4 / 53.7 |
| Easy, no READ_EASY | unchanged | 44 (*) | 31.8% (7.0) | | 56.3 | 53.6 | 9.4 | 15.6 | 2.7 | 1.0 | 0.8 | 24.4% | 55.1 / 51.0 |
| Easy e4 | READ_EASY x0.95 / x0.85 / x0.8 | 60 | 15.0% (4.6) | 13.3 / 16.7 | 54.6 | 56.5 | 9.2 | 15.7 | 2.6 | 0.9 | 0.8 | 26.7% | 60.0 / 51.5 |
| Easy e5 | READ_EASY x0.975 / x0.92 / x0.9 | 60 | 33.3% (6.1) | 40.0 / 26.7 | 54.6 | 56.7 | 9.2 | 15.8 | 2.7 | 0.9 | 0.6 | 26.0% | 58.3 / 53.1 |
| **Easy (committed)** | READ_EASY x0.96 / x0.88 / x0.85 | - | **not measured** (between e4 and e5) | | | | | | | | | | |

(*) A container restart cut that cell at 44 of 60 games. The two half-run games were dropped.

Targets (Phase 12 baseline): Easy 22.7, Normal 35.3, Hard 45.3 (brief: about 50, accept 46-54), LEGEND 66.7.

- **Hard: 47.5%, inside 46-54**, down from about 60% (pooled 420 games before). The response is steep and noisy: a
  small step from v1 to v2 moved RED 21 points. The three Hard cells fall in order of the row's size. A straight-line
  fit through v1 and v2 put 50% at about 0.35 of the way, and v3 landed there.
- **LEGEND: 60.0%** (was 77.5% on 40 games). That is 1.1 SE under the 66.7 target. LEGEND shares the row, so it came
  down with Hard. The coordinator says it is fine for the preview.
- **Normal: 33.3%**, on target (35.3) with no change. The Hard - Normal gap is about 14 points (today 10).
- **Easy:** without a nudge it sat at Normal's level (31.8 vs 33.3). The two bracketing cells came in at 15.0% and
  33.3%. They are 18 points apart for a small change, which is mostly noise at 60 games (each cell is 1.7 SE from 23).
  The committed row is their midpoint and is **not measured on its own**. Expect about 20-28%.
- Stats are in the bands in every cell: shots 55-57, FG 54-57%, 9.2-9.6 min, loser about 16, fouls about 2.7, OOB
  about 1, OREB 24-28%, interceptions under 1, shot clock 0. 0 `SCRIPT ERROR`. Every game ended `FINAL` with exit 0.

### Checks on the committed code

| Check | Result |
|---|---|
| Import | exit 0, no errors |
| `--readtest` | READTEST OK |
| `--styletest` | STYLETEST OK (and READTEST OK) |
| `--ratingtest` | RATINGTEST OK; Easy 0.50 / +0.40, Normal 0.75 / +0.20, Hard and LEGEND 1.00 / +0; the Hard / LEGEND row and the Easy row (shot_quality x0.797, poke_on_time x0.484, help_side x0.425) printed |
| `--twisttest` | TWISTTEST OK |
| `--humantest --no-countdown` (Hard) | FINAL 18-21, 9:22, 67 shots / 35 makes, `HUMANTEST steals timed 17/19`, blocks timed 2/4, exit 0 |
| `--autoplay --no-countdown` (Hard, all read) | FINAL 21-17, 9:59, 60 shots at 50%, 5 fouls, 0 OOB, OREB 33%, exit 0 |
| `--ai-legacy both`, seeded, vs `77e0990` | **identical** whole output: seed 11 Hard (21-18, 9:30), seed 4242 Hard Runners BLUE (21-15, 8:36), seed 11 Easy (21-15, 6:45), seed 11 LEGEND `--stars 72` (20-21, 11:00). The same seed on the read brain (no `--ai-legacy`) differs, as it should (21-5 vs the base), so the row is live |

The seeded runs used a scratch `HOOPS_SEED` read in `main.gd`, in both project copies only. It was never committed.
Each Godot run used its own copy and `XDG_DATA_HOME`, with at most 2 at once, and the copies were deleted afterwards.

### Left for P13-14 proper

- 200+ games per level (plan 6.2), in both measures. The 60-80 game cells here cannot resolve 5 points.
- Measure the Easy row on its own (it is interpolated).
- LEGEND at 60%: if 200 games confirm it under 67, raise `LEGEND_BONUS` or give LEGEND a lighter row of its own.
- The Hard - Normal gap is now about 14 (today 10). Normal could come up a little once Hard is settled.
