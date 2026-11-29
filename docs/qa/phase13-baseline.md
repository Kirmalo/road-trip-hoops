# P13-02 Phase 13 baseline: today's numbers, measured fresh

**Report only.** Nothing in `scripts/` changed. These are the numbers Phase 13 has to hold or retune back to
(`docs/ai-plan.md` 6.1 / 6.2).

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at **`96c33f2`**. The sim is Phase 12's: `scripts/reads.gd` exists, but
nothing calls it. Godot 4.3 stable (Linux), headless, `--fixed-fps 60 --quit-after 400000`.

**Setup:**
- Two project copies made with `git archive HEAD`, each with its own `XDG_DATA_HOME`. That folder was wiped before
  every game, except the first 6 level games, which wrote nothing but logs.
- At most 2 Godot processes of mine at once, fed from one job queue. The machine was shared with other agents' Godot
  jobs: load 4-12 on 4 cores, and my processes often got only 25-65% of a core.
- `--autoplay` plays BLUE on Hard; `--difficulty` changes RED only.
- The raw logs (750 games) and the scripts are in the scratchpad ZIP `p1302_logs.zip`. The copies were deleted.

**Health:**
- Import clean.
- 750 games: every one reached `FINAL` with exit 0.
- 0 `SCRIPT ERROR` or `ERROR` lines, and 0 shot-clock violations.
- Exactly one side switch in every game.
- The longest game was 51,857 frames, well under `--quit-after`. No stuck players or balls.
- 2 `--humantest` runs (Hard, Normal) passed, exit 0: FINAL 21-10 and 21-13, no errors. The Hard run printed
  `HUMANTEST steals timed 12/12 ...`.
- No screenshots: this is a headless balance task, and nothing visual changed since Phase 12's `phase12-screens.md`.

SE everywhere is sqrt(p(1-p)/n).

## What ran, and what I cut

The machine load made a game to 21 take about 55-70 s of wall time instead of 49 s. So the full set did not fit in
~6 hours. I followed the priority order and cut from the tail:

| Block | Asked | Ran | Status |
|---|---|---|---|
| Quick Game levels, `--autoplay` | 200 per level | **150 per level** (600) | cut to 150: 200 alone would have taken about 8 h at this load |
| `--humantest` | 2 | 2 | done |
| Ramp, boss games (game 3, NY final), 8 cities | the phase8-ramp cells per level | **lower bound (expected, Normal) and upper bound (best, Hard), 4 per city** (64) | partial |
| Legends Chapter 4, 6 challenges + finale, expected crew, Normal and Hard | enough for a stated SE | **6 per cell** (84) | partial |
| Ramp level row (Memphis, Denver, NY; Easy and LEGEND; both rosters) | | 0 (48 queued) | **cut** |
| Chapter 1-3 finales, Normal and Hard | | 0 (60 queued) | **cut** |
| Chapter 1-3 challenges | | 0 | **cut** |
| Era team cells (phase11 / phase12-quick-eras) | | 0 (40 queued, NG vs crews on gym) | **cut** |

Total wall time: about 7 h 15 min.

To top up later, each cut command is in the scratchpad (`queue_cut.txt`) and under "How to rerun" below. A top-up
batch can be pooled with these logs: same build, same flags.

## 1. Quick Game levels (RED plays the level, BLUE Hard; Kings vs Bridge Runners, gym, twist none)

Flags: `--autoplay --difficulty <easy|normal|hard>`; LEGEND `--autoplay --difficulty legend --stars 72`. 150 games
each, levels interleaved game by game. Cells are mean (min-max).

| Level | RED won (SE) | Shots | FG% | Length (min) | Loser's pts | Fouls | OOB | OREB % of misses (pooled) | Interceptions | Shot clock |
|---|---|---|---|---|---|---|---|---|---|---|
| Easy | **22.7%** (3.4) | 57.6 (30-80) | 55.7 (41.5-76.0) | 9.1 (5.5-12.7) | 15.4 (7-20) | 2.16 (0-9) | 0.99 (0-4) | 24.5 | 2.36 (0-7) | 0 |
| Normal | **35.3%** (3.9) | 59.4 (38-84) | 55.4 (40.5-70.6) | 9.5 (5.9-13.9) | 16.3 (8-20) | 2.14 (0-6) | 1.02 (0-7) | 25.4 | 2.79 (0-7) | 0 |
| Hard | **45.3%** (4.1) | 60.6 (38-95) | 54.7 (37.3-72.9) | 9.7 (6.9-14.4) | 16.4 (8-20) | 2.05 (0-8) | 1.11 (0-4) | 26.4 | 2.90 (0-7) | 0 |
| LEGEND | **66.7%** (3.8) | 59.8 (39-90) | 55.2 (40.0-75.6) | 9.6 (6.2-13.6) | 16.2 (6-20) | 1.92 (0-6) | 1.06 (0-4) | 25.6 | 3.05 (0-8) | 0 |

Every game: 1 side switch.

Share of games outside the CLAUDE.md bands:

| Level | shots < 55 | shots > 90 | length < 7 | length > 11 | loser < 12 | fouls 0 | fouls > 5 | OOB > 2 | interceptions >= 5 |
|---|---|---|---|---|---|---|---|---|---|
| Easy | 39% | 0% | 5% | 10% | 12% | 11% | 2% | 9% | 10% |
| Normal | 29% | 0% | 3% | 15% | 8% | 9% | 2% | 7% | 17% |
| Hard | 22% | 1% | 1% | 17% | 7% | 7% | 2% | 11% | 19% |
| LEGEND | 27% | 0% | 3% | 13% | 5% | 15% | 1% | 9% | 20% |

Per team (pooled over the level's games). Phase 13's level knobs should move these numbers:

| Level | BLUE FG% | RED FG% | BLUE shots | RED shots | BLUE steals | RED steals | BLUE blocks | RED blocks |
|---|---|---|---|---|---|---|---|---|
| Easy | 56.7 | 53.0 | 30.0 | 27.7 | 4.7 | 2.0 | 3.6 | 2.4 |
| Normal | 54.5 | 55.0 | 30.6 | 28.8 | 4.6 | 3.0 | 3.6 | 2.9 |
| Hard | 51.9 | 56.3 | 30.9 | 29.7 | 4.8 | 4.1 | 3.5 | 3.8 |
| LEGEND | 50.2 | 59.0 | 29.8 | 30.0 | 4.7 | 5.1 | 3.4 | 4.4 |

Per game, all players (mean):

| Level | steals | blocks | dunks | layups | CPU threes | passes | alley-oop makes | ankle-breakers | free throws |
|---|---|---|---|---|---|---|---|---|---|
| Easy | 6.6 | 6.1 | 13.6 | 17.1 | 10.7 | 85.8 | 2.3 | 3.1 | 1.4 |
| Normal | 7.6 | 6.6 | 14.4 | 17.8 | 11.2 | 90.0 | 2.9 | 2.7 | 1.4 |
| Hard | 8.9 | 7.3 | 14.7 | 18.1 | 11.4 | 94.3 | 2.7 | 2.2 | 1.3 |
| LEGEND | 9.8 | 7.8 | 14.5 | 17.5 | 11.4 | 93.0 | 2.6 | 2.4 | 1.4 |

### Checks

| Check | Result |
|---|---|
| Easy < Normal < Hard < LEGEND | **PASS:** 22.7 < 35.3 < 45.3 < 66.7. Each step is 2-5 SE. |
| Matches the plan's 6.1 row "Hard 62%, Normal 30%, Easy 20% (Phase 3)" | **FAIL for Hard, and the row is stale.** Easy fits (22.7, under 1 SE). Normal is 1.4 SE high (35.3). Hard is **45.3, about 4 SE under 62**. The 62% comes from a 40-game Phase 3 batch, before the P7-T1 shot retune and every later phase; Phase 6 measured Hard v Hard at 50% (`phase6-baseline.md`). Today's Hard is RED's crew and level against BLUE's, which is about even. |
| Shots 55-90 | **Low edge.** Means 57.6-60.6; 22-39% of games are under 55. None over 95. |
| FG about 50% | **High:** 54.7-55.7% on every level. |
| 7-11 min | PASS on the mean (9.1-9.7). 10-17% of games run past 11 min, and 1-5% finish under 7. |
| Loser 12-20 | PASS on the mean (15.4-16.4). 5-12% of games end under 12. |
| 1-5 fouls | PASS (1.9-2.2). 7-15% of games have 0. |
| 1-2 OOB | PASS (about 1.0). |
| One side switch | PASS, every game. |
| OREB about 25% of misses | PASS (24.5-26.4). |
| Few interceptions and shot-clock violations | Shot clock PASS (0). Interceptions 2.4-3.1 a game, max 8, 5+ in 10-20% of games. "Few" is fine, but it rises with the level: Phase 13's pass reads must not push it up. |

### Proposed level targets for Phase 13 (for the lead to confirm)

The plan says the stand-in-human measure (6.2, 2) has to match "today's per-level numbers within 5 points". Use
**these numbers**, not the Phase 3 row:

| Level | RED win target | SE at 150 games |
|---|---|---|
| Easy | **23%** (18-28) | 3.4 |
| Normal | **35%** (30-40) | 3.9 |
| Hard | **45%** (40-50) | 4.1 |
| LEGEND | **67%** (62-72) | 3.8 |

At these SEs, a ±5 point window is only about 1.3 SE. A Phase 13 check should run 200+ games per level, so that one
batch can fail the window by chance only rarely. If the owner wants Hard back at about 60%, that is a level-knob
change on its own (6.2: "the level knobs move"), not part of holding the baseline.

Stat bands: I propose keeping the CLAUDE.md text but reading it as today's game: **about 60 shots (45-80) at about
55%**, 9.5 min (7-12), loser 16 (10-20), fouls about 2, OOB about 1, OREB 25%, interceptions about 3 (at most 8).

## 2. The trip ramp, boss games (the phase8-ramp cells, reduced)

Flags: `--autoplay --city <id> --cgame 3 --expected-roster --difficulty normal --no-countdown` (the lower bound) and
`--autoplay --city <id> --cgame 3 --best-roster --difficulty hard --no-countdown` (the upper bound, no perks). Each
city's own target (21), court, twist and music. 4 games per city per cell (64).

**Today's `--best-roster` drafts a legend** (Grandfathers early, Quarterback from Denver, Eyes Closed in New York; the
RAMP lines below). Phase 8 measured it without one, so its best-roster numbers are not like for like.

| Boss game | Expected, Normal: RED won | avg BLUE v RED | Best, Hard: RED won | avg BLUE v RED | Best BLUE three |
|---|---|---|---|---|---|
| Hometown | 2/4 | 52.5 v 52.5 | 3/4 | 55.6 v 52.5 | lg_steeple, ud_jojo, ud_deuce |
| Chicago | 0/4 | 54.9 v 58.5 | 2/4 | 61.1 v 58.5 | lg_steeple, ht_boss, ud_jojo |
| Memphis | 2/4 | 57.3 v 64.5 | 2/4 | 65.9 v 64.5 | lg_steeple, chi_boss, ud_jojo |
| New Orleans | 1/4 | 59.7 v 70.5 | 2/4 | 70.7 v 70.5 | lg_velvet, mem_boss, ud_jojo |
| Denver | 1/4 | 62.1 v 75.5 | 2/4 | 76.3 v 75.5 | lg_quarterback, nol_boss, nol_g1 |
| Seattle | 3/4 | 64.5 v 80.5 | 3/4 | 81.3 v 80.5 | lg_quarterback, den_boss, den_g1 |
| Los Angeles | 2/4 | 66.9 v 85.5 | 2/4 | 85.8 v 85.5 | lg_quarterback, sea_boss, sea_g1 |
| New York final | 2/4 | 70.5 v 89.5 | 0/4 | 91.3 v 89.5 | lg_eyes_closed, la_boss, ny_q1 |

Pooled RED win share against today's reference:

| Line | Today (P13-02) | Reference |
|---|---|---|
| Lower bound, Normal, boss games, all 8 | **40.6%** (13/32, SE 8.7) | 41% (phase8-ramp, 96) |
| ... stages 1-4 | 31.3% (5/16, SE 11.6) | 35% (48) |
| ... stages 5-8 | 50.0% (8/16, SE 12.5) | 46% (48) |
| Upper bound, Hard, boss games, all 8 | **50.0%** (16/32, SE 8.8) | 61% (phase8, no legend, 96) |
| ... stages 5-8 | 43.8% (7/16, SE 12.4) | 41% (phase12-ramp: Seattle 3, LA 3, NY QF/SF/final, Glitch + 2 perks, 160) |

- Every line is inside 1.3 SE of its reference.
- The upper bound dropped from Phase 8's 61% to 50% (1 SE at this cell size). That is the drafted legend at work,
  as Phases 9-12 measured.
- Ramp games: 61.3 shots (40-89), FG 54.0%, 9.3 min (6.0-13.1), loser 16.6. 0 shot-clock violations, one switch each.

**Not measured (cut):** the level row (Memphis, Denver, New York boss games, both rosters, on Easy, Normal, Hard and
LEGEND +12). Phase 8 measured Easy 25, Normal 40, Hard 56, LEGEND 71. Also cut: expected on Hard, best on Normal, and
every game-1 cell. With 4-game cells, a single city can't be read (SE about 25); read only the pooled lines.

## 3. Legends Chapter 4 (expected crew, NEON DOME, FAST BREAK)

Flags: `--autoplay --challenge <id> --difficulty <normal|hard> --expected-roster --no-countdown`. Ids are
`lg_overclock` ... `lg_firewall`, plus `fin:next`. 6 games per cell (84). The opponents and the crew match P12-23's
package: Overclock 95/74/74/64/59 with Halfcourt and Firewall; BLUE ud_deuce, ud_jojo, ud_tank at 68-73.

| Challenge (goal) | Normal met | Hard met | P12-23 package (N / H, 30 each) |
|---|---|---|---|
| Overclock (race 11 before 10) | 2/6 | 3/6 | 60 / 23 |
| Long Shadow (comeback 0-1, to 15) | 4/6 | 2/6 | 30 / 30 |
| Glitch (stop x2, to 15) | 2/6 | 0/6 | 37 / 30 |
| Updraft (hold < 6, to 11) | 2/6 | 2/6 | 60 / 53 |
| Halfcourt (fire, cool 3, to 15) | 6/6 | 3/6 | 73 / 40 |
| Firewall (score 4, to 11) | 1/6 | 1/6 | 10 / 23 (re-judged at 4) |
| **Pooled, 6 challenges** | **47.2%** (17/36, SE 8.3) | **30.6%** (11/36, SE 7.7) | 45.0 / 33.3 (180 each) |
| **Finale (Overclock, Updraft, Halfcourt, to 21)** | **4/6** (67%, SE 19) | **1/6** (17%, SE 15) | 45 / 30 (20 each, NEW FB) |

- Both pooled levels are inside 1 SE of the owner's bands (Normal about 45, Hard about 33).
- Per-challenge cells (SE about 20) can't be read on their own.
- Every goal type (race, comeback, stop, hold, fire, score, finale) was both met and failed somewhere. Two single
  cells went one way only: Halfcourt Normal 6/6 met and Glitch Hard 0/6.
- Firewall, 12 games: "you" (ud_deuce) scored 0-6 points.
  - 2 met.
  - 1 won with only 3 of the 4 points.
  - 2 lost with the 4 points made.
  - 7 lost and short of 4.
- Game time: 4.8 min (2.7-8.1). 36 shots, FG 57.8%.

**Not measured (cut):** Chapters 1-3 (challenges and finales); Easy and LEGEND; the best crew. The references to
hold are the tuned numbers: Chapter 1 (Normal 70, Hard 47, `phase9-challenges.md`), Chapter 2 (63 / 44,
`phase10-challenges.md`), Chapter 3 (50 / 40, finale 53 / 33, `phase11-challenges.md`), all expected crew.

## 4. Era teams in Quick Game

**Not measured (cut).** The references are 54.5% for the New Generation against the 4 crews on the gym, Hard (200
games), 58.5% on NEON DOME, the Present 58.5% (200 pooled) and the Grandfathers about 38-41% on OLD GYM
(`phase12-quick-eras.md`, `phase11-quick-eras.md`). Today's era teams are untouched since those runs, so those numbers
stand as the baseline until a Phase 13 rerun.

## Findings and watch items for Phase 13

1. **The 6.1 Quick Game level row is stale.** Use Easy 23 / Normal 35 / Hard 45 / LEGEND 67 (section 1). With the
   Phase 3 row, "within 5 points" would ask Hard to gain 17 points, which today's game never had.
2. **FG% sits at about 55%** on every level and in every mode, not "about 50%". **Shots at about 60**, the low edge of
   55-90. These are today's numbers, not a regression in this build. But the CLAUDE.md band is out of date:
   a smarter shot bar (fewer bad shots) will push FG% up and shots down further, so set the new band before P13-08.
3. **The level spread comes from defense and shooting, not offense volume.** RED's steals go 2.0 / 3.0 / 4.1 / 5.1
   and its FG% 53.0 / 55.0 / 56.3 / 59.0 from Easy to LEGEND. Shots barely move (27.7-30.0). Phase 13's
   `read_strength` / `help_react` should stay at about this spread.
4. **Interceptions rise with the level** (2.4 -> 3.1 a game, 5+ in up to 20% of games). Watch them when the pass reads
   land.
5. **The ramp cells are small** (4 games per city). Pooled they match Phase 8 and Phase 12. For the 6.2 "within one
   SE" check, Phase 13 should run at least the same cells plus the cut level row, and compare pooled lines only.

No bugs found.

## How to rerun

```
godot --headless --path <copy> --import
# levels (150 each here)
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --difficulty easy|normal|hard
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --difficulty legend --stars 72
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --humantest --difficulty hard|normal
# ramp boss games (city ids from cities.gd ROUTE)
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --city <id> --cgame 3 \
    --expected-roster --difficulty normal --no-countdown
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --city <id> --cgame 3 \
    --best-roster --difficulty hard --no-countdown
# Chapter 4 (and fin:grand / fin:fathers / fin:present for the cut finales)
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --challenge lg_overclock \
    --difficulty normal --expected-roster --no-countdown
# the cut era cell
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --difficulty hard \
    --legends-unlock-all --unlock-all --quick-teams new_generation,<crew> --court gym --no-countdown
```

Run each game in its own wiped `XDG_DATA_HOME`. RED's win share is its share of `FINAL` lines. A challenge's verdict is
its `CHALLENGE <id> <level> met|failed` line.
