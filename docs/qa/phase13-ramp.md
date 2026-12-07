# P13-15 Phase 13 QA: the trip ramp on the read brain

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at **`a5da216`** (the owner's check 1 preview build: the read brain,
types, boss playstyles, P13-14's first-pass `READ_HARD` and `READ_EASY`). **The numbers are on a5da216's level
values.** P13-14 is retuning `difficulty.gd` / `styles.gd` at the same time, so any change there moves these cells.
Godot 4.3 stable (Linux), headless, `--fixed-fps 60 --quit-after 400000`.

**Setup:**
- Two project copies made with `git archive a5da216` and imported once. Each game ran in a fresh `XDG_DATA_HOME`
  (no trip save, no Legends file).
- At most 2 of my Godot processes at once. The machine was shared with two other QA agents (load 6-7 on 4 cores),
  so a game took about 2 min of wall time.
- SE everywhere is sqrt(p(1-p)/n). "Off by k SE" uses the SE of the difference of two shares.

**Result: no `STAGE_AVG` change proposed.** `scripts/cities.gd` is untouched (reasons in "Proposal" below).

## What ran

| Cell | Flags (all `--autoplay --city <id> --cgame 3 --no-countdown`) | Games |
|---|---|---|
| Lower bound, symmetric (the baseline's command) | `--expected-roster --difficulty normal` | 32 (4 per city) |
| Upper bound, symmetric (the baseline's command) | `--best-roster --difficulty hard` | 32 (4 per city) |
| Lower bound, stand-in human (plan 6.2, 2) | the same plus `--ai-legacy 0` | 32 (4 per city) |
| Upper bound, stand-in human | the same plus `--ai-legacy 0` | 32 (4 per city) |

Cities: hometown, chicago, memphis, new_orleans, denver, seattle, los_angeles, new_york (game 3: the boss game, the New
York final). Sample sizes are the baseline's (`phase13-baseline.md` section 2). Plus 1 `--humantest` on the New York
final (best roster, Hard). The stand-in cells are new: the baseline's legacy brain has no such split, so they compare
with the same baseline numbers.

Health: 128 + 1 games, every one reached `FINAL` with exit 0 (4 games were cut by my own queue restart and replayed in
full; the cut logs were dropped). 0 `SCRIPT ERROR`, 0 shot-clock violations, exactly one side switch in every game.
Humantest NY final: 21-12, 5:15, `HUMANTEST steals timed 10/11`, exit 0.

The rosters are the baseline's, line for line (RAMP lines): expected = the 3 underdogs at 52.5 ... 70.5; best = Steeple
(Hometown to Memphis), Velvet (New Orleans), Quarterback (Denver to LA), Eyes Closed (NY) with the best boss and one more.

## Bounds against the baseline (RED's win share, boss games)

| Line | Phase 12 baseline (P13-02) | Phase 13, symmetric | off | Phase 13, stand-in human | off |
|---|---|---|---|---|---|
| Lower bound, Normal, all 8 | 40.6% (13/32, SE 8.7) | **12.5%** (4/32, SE 5.8) | **-2.7 SE** | **37.5%** (12/32, SE 8.6) | -0.3 SE |
| ... stages 1-4 | 31.3% (5/16, SE 11.6) | 12.5% (2/16, SE 8.3) | -1.3 SE | 25.0% (4/16, SE 10.8) | -0.4 SE |
| ... stages 5-8 | 50.0% (8/16, SE 12.5) | 12.5% (2/16, SE 8.3) | -2.5 SE | 50.0% (8/16, SE 12.5) | 0 |
| Upper bound, Hard, all 8 | 50.0% (16/32, SE 8.8) | **46.9%** (15/32, SE 8.8) | -0.3 SE | **62.5%** (20/32, SE 8.6) | +1.0 SE |
| ... stages 1-4 | 56.3% (9/16) | 56.3% (9/16, SE 12.4) | 0 | 56.3% (9/16, SE 12.4) | 0 |
| ... stages 5-8 | 43.8% (7/16, SE 12.4) | 37.5% (6/16, SE 12.1) | -0.4 SE | 68.8% (11/16, SE 11.6) | +1.5 SE |

Per city (RED wins of 4):

| Boss game | Lower sym | Lower stand-in | Upper sym | Upper stand-in | Baseline lower / upper |
|---|---|---|---|---|---|
| Hometown | 0 | 2 | 3 | 3 | 2 / 3 |
| Chicago | 0 | 1 | 2 | 3 | 0 / 2 |
| Memphis | 2 | 0 | 2 | 1 | 2 / 2 |
| New Orleans | 0 | 1 | 2 | 2 | 1 / 2 |
| Denver | 2 | 1 | 2 | 3 | 1 / 2 |
| Seattle | 0 | 2 | 2 | 1 | 3 / 3 |
| Los Angeles | 0 | 2 | 2 | 3 | 2 / 2 |
| New York final | 0 | 3 | 0 | 4 | 2 / 0 |

Single cities (SE about 25) can't be read; only the pooled lines.

Reading it:
- **Upper bound, symmetric: holds** (46.9 vs 50.0), and so does its stage split.
- **Lower bound, stand-in human: holds** (37.5 vs 40.6, split 25 / 50 vs 31 / 50).
- **Upper bound, stand-in human: 62.5%, +1.0 SE**, the late stages +1.5 SE. At the edge of "within one SE", not clearly
  off. It sits on `READ_HARD`, the P13-14 row still being tuned: Hard's stand-in Quick Game number is the same story.
- **Lower bound, symmetric: clearly off** (12.5% vs 40.6%, -2.7 SE; the late stages 2/16). This is not the ramp.

## Why the symmetric lower bound fell (and why `STAGE_AVG` is the wrong lever)

In `--autoplay` BLUE plays the full Hard read brain and RED plays the level (`Difficulty.value()`: the level rule
acts on team 1 only). On the legacy brain the Hard - Normal gap was the Phase 3 keys alone. On the read brain Normal
also gets `read_strength` x0.75 and `help_react` +0.2 s, while BLUE keeps the full read. So, CPU against CPU, a Normal
RED meets a much sharper BLUE than in Phase 12. In the stand-in cells BLUE's slot 0 plays today's brain (the closest
proxy for a real player, plan 6.2), and the bound comes back to 37.5%.

A `STAGE_AVG` fix for the symmetric line would have to add several points to every stage. That would lift the
stand-in lower bound (now on target) and both upper bounds (one already at +1 SE) by the same amount. The gap is the
level's (`difficulty.gd`, P13-14), not the ramp's. Same as P13-14's Quick Game note: "the Hard - Normal gap is now
about 14 (today 10)".

## Proposal (for the owner at check 2)

- **`Cities.STAGE_AVG`: no change.** Keep `{1: 40, 2: 46, 3: 52, 4: 58, 5: 63, 6: 68, 7: 73, 8: 78}`. Before = after:
  lower bound 37.5% stand-in (baseline 40.6), upper bound 46.9% symmetric (baseline 50.0).
- **For P13-14 / the lead:** judge the ramp on the stand-in human, as plan 6.2 does for the levels. The symmetric
  lower bound (12.5%) is a Normal-row effect. If Normal is raised, as P13-14's report suggests ("Normal could come up
  a little once Hard is settled"), the symmetric bound comes back up with it. Rerun these four cells after P13-14
  lands; the commands are below.
- Watch item: the stand-in upper bound in the late stages (68.8%, 16 games). If P13-14's final Hard row stays where
  it is and a rerun with 8 per city still shows 60%+, the late `STAGE_AVG` (6-8) could come down 1-2. That is not
  proposed now: at 16 games it is +1.5 SE.

## Game stats (mean, range)

| Cell | Shots | FG% | Length (min) | Loser | Fouls | OOB | Interceptions | OREB | Shot clock |
|---|---|---|---|---|---|---|---|---|---|
| Lower sym | 57.5 (39-77) | 52.8 | 9.5 (6.7-13.2) | 16.9 (7-20) | 3.2 (0-7) | 0.8 (0-3) | 0.4 (0-2) | 26.3% | 0 |
| Upper sym | 55.5 (43-77) | 56.2 | 9.7 (6.4-14.5) | 16.8 (12-20) | 2.5 (0-7) | 0.8 (0-2) | 0.5 (0-2) | 29.6% | 0 |
| Lower stand-in | 53.2 (41-72) | 59.3 | 8.8 (6.5-11.8) | 17.3 (11-20) | 2.6 (0-4) | 0.8 (0-4) | 0.8 (0-3) | 25.3% | 0 |
| Upper stand-in | 53.6 (35-76) | 54.5 | 9.0 (5.7-12.5) | 14.8 (5-20) | 3.2 (0-6) | 1.0 (0-3) | 0.8 (0-4) | 24.0% | 0 |
| Baseline ramp (P13-02) | 61.3 (40-89) | 54.0 | 9.3 (6.0-13.1) | 16.6 | | | | | 0 |

- Shots are down about 5 a game against the baseline and FG% is up (up to 59% in the stand-in lower cell): the read
  brain's shot bar takes fewer, better shots. The shot band (55-90) is low; plan's new band question is the lead's.
- **Interceptions fell to 0.4-0.8 a game** (baseline Quick Game about 2.9). "Few" passes; noted for the lead, since
  the pass reads were meant not to push them up, and they now nearly never happen.
- Fouls, OOB, OREB, side switches, game length inside the bands.

## Checks

| Check | Result |
|---|---|
| Import, no script errors | PASS |
| Every game ends, no stuck ball or players, no shot-clock violations | PASS (128 / 128 FINAL, one switch each) |
| Lower bound within one SE | symmetric **FAIL** (-2.7 SE, a level effect); stand-in **PASS** (-0.3 SE) |
| Upper bound within one SE | symmetric **PASS** (-0.3 SE); stand-in **EDGE** (+1.0 SE) |
| Boss game split (stages 1-4 / 5-8) | PASS on stand-in lower and symmetric upper; late stand-in upper +1.5 SE |
| Stat bands | shots low (53-58), FG high (53-59%), the rest PASS |
| Humantest | PASS (NY final 21-12) |

No bugs found.

## How to rerun

```
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --city <id> --cgame 3 \
    --expected-roster --difficulty normal --no-countdown [--ai-legacy 0]
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --city <id> --cgame 3 \
    --best-roster --difficulty hard --no-countdown [--ai-legacy 0]
```
