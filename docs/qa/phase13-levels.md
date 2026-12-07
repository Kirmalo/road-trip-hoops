# P13-14 Retune the levels (and SHOOTER back to a weak defender)

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at `a5da216` (the preview's numbers, 70b6a45 + docs), plus scratch
variants of `scripts/styles.gd` / `scripts/difficulty.gd` (below). Godot 4.3 stable, Linux, headless,
`--fixed-fps 60 --quit-after 400000`. Each game in its own project copy with its own `XDG_DATA_HOME`, at most 2 Godot
processes at once.

**Short version.** The machine was shared by 3 agents (load about 7 on 4 cores), so a game took about 85-100 s of wall
time: about 70-85 games an hour. In about 8 hours I ran **689 games** (369 level games, 320 style games). The coordinator then asked me to wrap up from
the result files. So **no cell reached 200 games**, and **the symmetric CPU-vs-CPU measure was not run at all**. Every
number below says how many games it is based on. Treat the 20-70 game cells as direction, not proof.

Committed (each is a proposal for the owner at check 2):
1. `styles.gd` SHOOTER: a weak defender again, balanced on offense (section 2).
2. `difficulty.gd` `READ_EASY`: a small step back toward the light end (section 1).

Not committed, needs a lead call (code, not numbers): a `READ_LEGEND` row (LEGEND is low) and a `READ_NORMAL` row
(Normal is high). Section 3.

0 `SCRIPT ERROR`s in 689 games. Every game reached `FINAL` with exit 0, apart from the games I killed when I stopped
the queue. 0 shot-clock violations.

## 1. Levels: the stand-in human (`--ai-legacy 0`, plan 6.2 measure 2)

Setup: `--autoplay --no-countdown --court gym --difficulty <lv> --ai-legacy 0` (LEGEND adds `--stars 72`). Half the
games are Kings v Bridge Runners, half the other way round (`--quick-teams`). RED plays the level.
- Build **fin** = a5da216 + SHOOTER table sD + today's `READ_EASY`.
- Build **fin2** = a5da216 + the committed SHOOTER (sE) + the committed `READ_EASY`.

The two builds differ for Normal and Hard only by the Kings' Deuce (a SHOOTER) and his table.

| Level | Target (P12 baseline) | Build | Games | RED won (SE) | Shots | FG% | Length | Loser | Fouls | OOB | Int | OREB | FG BLUE / RED |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Easy (READ_EASY x0.96 / 0.88 / 0.85, the preview) | 23 | fin | 70 | **14.3% (4.2)** | 56.0 (36-74) | 55.4 | 9.4 | 15.8 | 2.8 | 0.9 | 1.0 | 27.5% | 57.7 / 51.7 |
| Easy (**committed**: x0.97 / 0.90 / 0.88) | 23 | fin2 | 24 | **16.7% (7.6)** | 56.3 (44-72) | 53.0 | 9.3 | 14.5 | 2.4 | 1.0 | 0.6 | 25.4% | 57.5 / 47.4 |
| Normal | 35 | fin | 69 | 46.4% (6.0) | 57.1 (41-91) | 54.8 | 9.6 | 16.0 | 2.3 | 0.9 | 0.8 | 27.1% | 53.3 / 54.4 |
| Normal | 35 | fin2 | 24 | 45.8% (10.2) | 58.2 (40-80) | 53.4 | 9.7 | 16.7 | 3.1 | 1.1 | 0.8 | 26.0% | 53.3 / 51.9 |
| **Normal pooled** | 35 | | 93 | **46.2% (5.2)** | | | | | | | | | |
| Hard | 50 | fin | 68 | 51.5% (6.1) | 57.7 (41-79) | 54.1 | 9.9 | 16.1 | 2.5 | 1.1 | 0.7 | 27.8% | 52.7 / 53.9 |
| Hard | 50 | fin2 | 24 | 41.7% (10.1) | 56.7 (42-81) | 54.6 | 9.5 | 16.5 | 2.6 | 0.8 | 0.5 | 27.9% | 52.8 / 54.7 |
| **Hard pooled** | 50 | | 92 | **48.9% (5.2)** | | | | | | | | | |
| LEGEND (READ_HARD, as committed) | 67 | fin | 68 | **52.9% (6.1)** | 56.4 (37-69) | 56.3 | 9.5 | 17.0 | 2.5 | 1.0 | 0.8 | 27.4% | 53.9 / 57.4 |
| LEGEND, scratch `READ_LEGEND` (half of READ_HARD's step) | 67 | lgx | 22 | **68.2% (9.9)** | 55.0 (40-67) | 54.8 | 9.2 | 15.6 | 2.4 | 1.4 | 0.7 | 29.1% | 50.3 / 58.2 |

Earlier cells (`phase13-quick-retune.md` section 7, the same setup on 70b6a45): Hard 47.5% (80), LEGEND 60.0% (60),
Normal 33.3% (60).

What it says:
- **Hard: on target.** Pooled 48.9% (92), and 47.5% (80) before. Together 47.9% over 172 games (SE 3.8). No change.
- **Easy: low.** The preview's row played 14.3% (70), against a target of 23: 2.1 SE low. With the old 60-game
  brackets (x0.95: 15.0%, x0.975: 33.3%), the response is steep. I moved the row about half way back toward the light
  bracket: x0.97 / 0.90 / 0.88. Its first 24 games came out at 16.7%, which is too few to judge. **Expect about 18-25%.
  It needs 200 games before check 2.** The `--ratingtest` guard still passes (Easy row x0.805 / 0.495 / 0.440).
- **Normal: high.** 46.2% over 93 games is 2.1 SE over 35. With the earlier 60 games (33.3%) it pools to 41.2% over 153
  (SE 4.0), 1.5 SE over. So Normal sits too close to Hard: the gap is about 3-7 points, where today's is 10.
  **Not fixed:** Normal's only table is `LEVELS`, which the legacy brain also reads. Any `LEVELS` number would break
  `--ai-legacy both --difficulty normal` = Phase 12. See section 3.
- **LEGEND: low.** 52.9% over 68 games, or 56.0% pooled with the earlier 60 (128 games, SE 4.4), against 67: 2.5 SE
  low. LEGEND shares `READ_HARD`, and its only number of its own, `LEGEND_BONUS`, also moves the legacy brain and the
  trip. A scratch `READ_LEGEND` row at half of READ_HARD's step played 68.2% over 22 games. That is on target but very
  thin. See section 3.

### Stat bands (all stand-in cells)

| Band (CLAUDE.md) | Measured | Note |
|---|---|---|
| 55-90 shots | 55.0-58.2 a game (min 36, max 91) | at the bottom edge, like the baseline (57-61). **The new normal is about 55-60 shots.** |
| about 50% FG | 53.0-56.3% | **about 55% is the new normal** (Phase 12 baseline 54.7-55.7%) |
| 7-11 min | 9.2-9.9 mean (5.8-14.9) | PASS |
| loser 12-20 | 14.5-17.0 | PASS |
| 1-5 fouls | 2.3-3.1 | PASS |
| 1-2 OOB | 0.8-1.4 | PASS |
| OREB about 25% | 25.4-29.1% | PASS |
| few interceptions | 0.5-1.0 a game | PASS. **Down from about 2.9 in the Phase 12 baseline**, the same as P13-15 saw (0.3-0.8) |
| shot clock | 0 in 689 games | PASS |

**Proposed band update for CLAUDE.md (lead):** "about 55-60 shots at about 55%, interceptions about 0.5-1 a game".

### The symmetric measure (plan 6.2 measure 1): not run

It was queued after the stand-in cells: 50 games per level and order, `--autoplay` without `--ai-legacy`, BLUE at
Hard. The wrap-up came before it started. P13-15's notes apply when someone does run it:
- `READ_HARD` and the level rows act on team 1 only, so a one-sided Hard autoplay cell reads about 25 points
  differently by side.
- Normal also cuts RED's `read_strength` and `help_react` while BLUE reads in full. Their symmetric Normal lower bound
  fell to 12.5%.

The stand-in measure is the one to judge the levels by.

## 2. SHOOTER: a weak defender again (owner decision after P13-B3)

Setup: `--autoplay --style <type> --no-countdown --court gym`. BLUE (the Kings, Hard) are all 3 of the type, against
the Bridge Runners (Hard, today's types). This is the same cell as P13-13 / P13-B3. The ALL-AROUND reference ran on
a5da216.

| Cell | SHOOTER defense | SHOOTER offense change | Games | BLUE won (SE) | Margin | Beyond-arc share (3s a game, FG) | BLUE closeouts | RED FG |
|---|---|---|---|---|---|---|---|---|
| ALL-AROUND (reference) | - | - | 88 | **52.3% (5.3)** | +1.08 | 31.6% (8.8, 37.2%) | 13.5 | 58.7% |
| sA | help / help_side 0.9, poke / jump 0.95; gap 0.95, closeout 1.3, jumper_jump 1.2 kept | none | 48 | 60.4% (7.1) | +1.17 | 36.9% (10.3, 39.2%) | 32.1 | 57.5% |
| sB | as sA | kick 1.6, selectivity 1.0, pullup 1.0 | 47 | 42.6% (7.2) | +0.17 | 38.5% (10.8, 37.3%) | 30.3 | 58.7% |
| sC | as sA | kick 1.6, selectivity 1.05, three_chance 1.45 | 47 | 55.3% (7.3) | +0.21 | 37.2% (10.4, 35.7%) | 31.1 | 57.9% |
| sD | help / help_side 0.85, poke / jump 0.9; gap 0.95, closeout 1.3, jumper_jump 1.2 kept | drive 0.4 | 68 | 64.7% (5.8) | +2.12 | 37.3% (10.7, 41.0%) | 31.5 | 56.7% |
| **sE (committed)** | help / help_side 0.85, poke / jump 0.9, **on_ball_gap and jumper_jump back to 1.0, closeout 1.1** | drive 0.4 | 22 | **63.6% (10.3)** | +1.32 | **40.2%** (11.7, 37.6%) | 16.6 | 58.6% |

Before (preview, P13-B3, neutral defense): 48.3% against ALL-AROUND 50.8% (120 games each, on dad1640).

What it says:
- **A weak help defense does not cost him here.** Every weak-help version (sA, sC, sD) won as much as ALL-AROUND or
  more. The cost P13-B3 saw ("every weak-defense version about 40%") came from the plan's `closeout` 0.9: his
  closeouts fall from about 30 to about 8 a game, and RED gets open 2s. `help`, `help_side`, `poke_chance` and
  `jump_chance` below 1 barely show against this RED crew (inside, POST / SLASHER / LOCKDOWN).
- So he did not need an offensive boost. The offensive levers I tried (sB: more kicks, pickier, fewer pull-ups; sC:
  more 2s) did nothing measurable, or cost a little.
- **sE** is the committed table. It is weak on everything defensive except a mild `closeout` 1.1 (he still
  contests shooters, a little):
  - `help` 0.85, `help_side` 0.85, `poke_chance` 0.9, `jump_chance` 0.9. That is lighter than the plan's 0.8 / 0.8 /
    0.9 / 0.9, as the owner asked.
  - `on_ball_gap` and `jumper_jump_chance` back to today.
  - `closeout` 1.3 -> 1.1, `drive` 0.5 -> 0.4.
  - Offense otherwise as in the preview.
  - His shot map is the most distinct yet: **40.2% beyond the arc** (target >= about 38%), 51% at the rim.
- **Risk:** sE measured 63.6% on only 22 games (SE 10). sD, close to it, played 64.7% on 68 games: +12 over ALL-AROUND,
  about 1.6 SE. So **SHOOTER may now sit above ALL-AROUND, not below**, and plan 6.2's "no type over 55%" could fail.
  The style cells need 200 games each before check 2. If SHOOTER stays over about 56%, the next step is the defense
  he still has:
  - `closeout` 1.1 -> 1.0;
  - then `help` / `help_side` 0.8 (the plan's values).

  Measured so far: closeout 0.9 is about 40% (P13-B3), closeout 1.3 is about 60-65%.
- The natural Kings (Deuce is a SHOOTER) are in every level cell, so the Normal and Hard fin and fin2 cells carry this
  change too. It moved nothing visible.

## 3. Proposals for the lead (code, so not applied)

1. **`READ_LEGEND`** (difficulty.gd), read on LEGEND instead of `READ_HARD`. It needs one line in
   `_read_level_value()` (`if lv == LEGEND: return _apply_rule(READ_LEGEND, ...)` before the Hard branch) and the
   `--ratingtest` guard (today it requires LEGEND == Hard).
   - Scratch row: half of READ_HARD's step. Shot quality x0.9825, cross / jump react +0.0125, jump / jumper / lob /
     poke chance x0.97, poke_on_time x0.93, fake_bite x1.11, help_side x0.93.
   - Measured: 68.2% (22 games), against 52.9% (68) with READ_HARD. The legacy brain and the trip's `LEGEND_BONUS`
     are untouched.
2. **`READ_NORMAL`** (difficulty.gd), on top of Normal's `LEVELS` on the read brain only, like `READ_EASY`. It needs
   one branch line. Normal is at about 41-46% against 35.
   - Suggested start, not measured: shot quality x0.98, poke_on_time x0.92, help_side x0.9. That is about a third of
     the Normal-to-Easy step.
   - The other route is to change `LEVELS` Normal, which also changes legacy Normal (`--ai-legacy both` would no
     longer be Phase 12 on Normal).
3. Run 200 games each of: Easy (the new row), SHOOTER (sE) and ALL-AROUND, and the symmetric measure, 100+ per level.
   About 12 hours of wall time at today's machine share.

## 4. Checks on the committed code (a5da216 + this change)

| Check | Result |
|---|---|
| Import | exit 0, no errors |
| `--readtest` | READTEST OK |
| `--styletest` | STYLETEST OK (SHOOTER still a trade: offense keys up, defense keys down) |
| `--ratingtest` | RATINGTEST OK. Hard / LEGEND row unchanged; Easy row x0.805 / 0.495 / 0.440 |
| `--twisttest` | TWISTTEST OK |
| `--humantest --no-countdown` (Hard) | FINAL 19-21, 7:56, 58 shots / 38 makes, `HUMANTEST steals timed 10/13`, blocks timed 1/4, 0 script errors, exit 0 |
| `--ai-legacy both`, seeded, against a5da216 | **identical** whole output, seed 11 Hard (21-18, 9:30), seed 11 Easy (21-15, 6:45), seed 4242 Normal with the Runners as BLUE (21-20, 9:26). The same seed on the read brain on Easy differs (21-19, 10:52 v the base), so the new row is live |

The seeded runs used a scratch `HOOPS_SEED` read in `main.gd`, in both project copies only. It was never committed.
The copies were deleted afterwards.
