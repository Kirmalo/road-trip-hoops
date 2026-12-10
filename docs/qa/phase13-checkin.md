# P13-25: the owner's Phase 13 check-in answers, applied and measured

- **Builds tested:** `35eadea` (on `6243cef`, the VISION row "Phase 13 check-in (answers)"): Freight `limit` 7 -> 6,
  Stretch `their_target` 10 -> 9, their lines and unlock scenes; then `70305ca`: Stretch 13 before 11 (the pick). Data
  and story text only, nothing else in `scripts/` changed. Godot 4.3 stable, Linux.
- **Method:** as P13-20 (`docs/qa/phase13.md`): two `git archive` copies, each imported once (exit 0, no errors), a
  fresh `XDG_DATA_HOME` per game, at most 2 Godot processes. Challenges: `--autoplay --no-countdown --challenge <id>
  --difficulty hard|normal --expected-roster`. Ramp: `--autoplay --no-countdown --city <id> --cgame 3
  --expected-roster --difficulty normal --ai-legacy 0`. Between the Stretch steps only the two data files in the
  copies were swapped (each log's goal line was checked).
- **Runs:** 387 games (Freight 48, Stretch 192, Chapter 3 Hard 115, ramp 32), all `FINAL`, exit 0, 0 `SCRIPT ERROR`,
  0 shot-clock violations, one side switch each; plus `--legendtest` and 2 `--legends-test` runs. About 1.5 hours.
  SE is sqrt(p(1-p)/n).

**Verdict:** Stretch is now 13 before 11 (Hard 43.8%, Normal 45.8%) and Chapter 3 Hard is back near its baseline
(43.4% against 40.0). Freight under 6 brought Hard from 83% to 58% but it stays over its Phase 12 30% (WATCH). The trip's
late lower bound reads 57.1% over 56 games against 50%: no `STAGE_AVG` change.

## 1. Freight (Q3 a): hold him under 6

`lg_freight` challenge `limit` 7 -> 6, line "HOLD FREIGHT UNDER 6 POINTS AND WIN (TO 15)"; his unlock scene says "Under
six" (story_text.gd, the scene's comment too). Every log printed `CHALLENGE GOAL lg_freight: HOLD FREIGHT UNDER 6: 0`.
Build `35eadea`.

| Level | Met (SE) | P13-20 at limit 7 | Phase 12 baseline | Shots | FG% | Length | Fails |
|---|---|---|---|---|---|---|---|
| Hard | **14/24 = 58.3%** (10.1) | 10/12 = 83% | 30 | 39.4 (30-62) | 52.2 | 6.6 min | 7 lost to 15, 3 "FREIGHT SCORED 6" |
| Normal | **19/24 = 79.2%** (8.3) | not measured | 65 | 37.0 (28-47) | 55.8 | 6.1 min | 4 lost to 15, 1 "FREIGHT SCORED 6" |

- Hard came down 25 points from P13-20 (1.7 SE of the difference) and now fails mostly on the score, not on
  Freight: he reached 6 in only 3 of 24 Hard games and 1 of 24 Normal games.
- It is still well over its Phase 12 baseline on both levels (Hard +2.8 SE, Normal +1.7 SE). The hold is nearly met
  every game; what decides the challenge is winning to 15. A tighter hold (`limit` 5) is the next data step if the
  owner wants Hard near 40; it was not asked for, so it is not applied.
- Health: 48 / 48 games FINAL, exit 0, 0 script errors, 0 shot clock, 0.3-0.4 interceptions a game.

## 2. Stretch (Q2 a): the race made harder

Baseline (P13-20, 11 before 10): Hard 11/13 = 85%, Normal 10/13 = 77%. Phase 12: Normal 60, Hard 47.5.

### Step 1: `their_target` 9 ("REACH 11 BEFORE STRETCH'S CREW GETS 9"), build `35eadea`

| Level | Met | Shots | FG% | Length | Fails |
|---|---|---|---|---|---|
| Hard | **7/24 = 29.2%** (SE 9.3) | 23.6 (16-31) | 50.4 | 3.4 min | 17 x "STRETCH'S CREW GOT 9" |
| Normal | **17/24 = 70.8%** (SE 9.3) | 25.2 (16-33) | 48.3 | 3.6 min | 7 x "STRETCH'S CREW GOT 9" |

Hard lands 2.4 SE under the 45-60 aim (middle 52): an overshoot. Normal moved only a little (77 -> 71). Ten of the 17
Hard fails were close (the crew at 9 with BLUE on 8-10). So step 2 is a smaller handicap: the same lead of about one
basket over a longer race, **13 before 11** (target 13, `their_target` 11; the crew needs 85% of your points, between
91% at 11/10 and 82% at 11/9; a straight line between the two Hard readings puts it near 46%).

### Step 2: 13 before 11 ("REACH 13 BEFORE STRETCH'S CREW GETS 11"), build `70305ca`, first 24 a level

| Level | Met | Shots | FG% | Length | Fails |
|---|---|---|---|---|---|
| Hard | **11/24 = 45.8%** (SE 10.2) | 28.9 (19-41) | 53.3 | 4.3 min | 13 x "STRETCH'S CREW GOT 11" |
| Normal | **7/24 = 29.2%** (SE 9.3) | 28.8 (22-38) | 50.1 | 4.2 min | 17 x "STRETCH'S CREW GOT 11" |

Hard is on the aim, but Normal now reads under Hard, and pooled over both levels 13/11 (37.5%, 48) reads no easier than
11/9 (50.0%, 48). With SE about 10 per cell that is noise-sized, and Chapter 3 hardly tells Hard from Normal (P13-20:
52.6 / 50.0). So both steps get 24 more games a level before the pick (below).

### Both steps at 48 games a level

The second 24 of 11/9 ran on copies put back to `35eadea`'s two data files (every log printed its own goal line: 96 x
"GETS 9", 96 x "GETS 11").

| Race | Hard met (SE) | Normal met (SE) | Hard shots / length | Normal shots / length |
|---|---|---|---|---|
| 11 before 10 (P13-20, 13 a level) | 11/13 = 85% (10.0) | 10/13 = 77% (11.7) | | |
| 11 before 9 | **18/48 = 37.5%** (7.0) | **32/48 = 66.7%** (6.8) | 23.9 / 3.4 min | 25.8 / 3.7 min |
| **13 before 11 (chosen)** | **21/48 = 43.8%** (7.2) | **22/48 = 45.8%** (7.2) | 29.8 / 4.4 min | 29.2 / 4.2 min |
| Phase 12 baseline | 47.5 | 60 | | |

All 192 games FINAL, exit 0, 0 script errors, 0 shot clock, 0.1 interceptions a game, every fail "STRETCH'S CREW GOT n".

**Pick: 13 before 11** (committed: target 13, `their_target` 11, line "REACH 13 BEFORE STRETCH'S CREW GETS 11", unlock
scene "Thirteen before eleven ... already at thirteen."). Why:
- It is the one of the two on the Hard aim (43.8%, 0.2 SE under 45; 11/9 is 1.1 SE under) and near Phase 12's 47.5.
- It is harder than today on both levels (Hard 85 -> 44, Normal 77 -> 46), as asked.
- Its Normal (46%) sits by the Present's Normal target of about 50% (`challenge_avg` 74). 11/9 leaves Normal at 67%.
- Against it: Normal and Hard read the same on 13/11 (the whole of Chapter 3 hardly tells them apart, P13-20 52.6 /
  50.0), and Stretch's race is no longer "11 before 10/9" like the other three races. If the owner prefers the same race
  shape and Normal kept easier than Hard, 11 before 9 is the fallback (Hard 37.5%, Normal 66.7%).

### Chapter 3 on Hard with the new Stretch

The five unchanged challenges were remeasured on `70305ca` (23 more Hard games each, same method) and pooled with
P13-20's 13 each (recounted from its logs: the same 30/65).

| Challenge (goal) | New (23) | P13-20 (13) | Combined (36) | Phase 12 Hard |
|---|---|---|---|---|
| Deep End (fire) | 13/23 = 57% | 9/13 | **22/36 = 61.1%** (8.1) | 50 |
| Toolbox (comeback 0-1) | 10/23 = 43% | 7/13 | **17/36 = 47.2%** (8.3) | 35 |
| Stretch (race, **13 before 11**) | | | **21/48 = 43.8%** (7.2) | 47.5 |
| Switch (score 5; about 15%) | 0/23 = 0% | 3/13 | **3/36 = 8.3%** (4.6) | 15 |
| Skylight (stop x2) | 9/23 = 39% | 4/13 | **13/36 = 36.1%** (8.0) | 37.5 |
| Zigzag (hold < 6) | 16/23 = 70% | 7/13 | **23/36 = 63.9%** (8.0) | 55 |
| **Chapter 3 Hard** | | | **99/228 = 43.4%** (SE 3.3; mean of the six cells 43.4) | **40.0** |

- **Chapter 3 Hard is back near its baseline: 43.4% against 40.0 (+1.0 SE), from P13-20's 52.6%.** The new games alone
  read 42.3% (69/163). With 11 before 9 instead it would pool to 42.1%; the pick changes the chapter by about 1 point.
- Most of the drop is Stretch (85 -> 44); the other five read 41.7% new against 46.2% in P13-20, within noise.
- Switch, the chapter's "hardest on purpose" (`min` 5, about 15%), read 0/23 here and pools to 8.3% (3/36). Most fails
  were "YOU SCORED" short (14 of 23), the rest lost. It is still the hardest, a little under its 15%; P13-20 pooled it at
  19% with Normal. Watch, no change proposed.
- Chapter 3 Normal (not remeasured): P13-20's five Normal cells (29/65) with Stretch's new Normal (22/48) give
  **51/113 = 45.1%**, against the Present's Normal target of about 50% (it was 50.0% in P13-20).
- Health: 115 / 115 FINAL, exit 0, 0 script errors, 0 shot clock; 33.4 shots, 49.8%, 4.9 min, 0.1 interceptions.

## 3. Trip late stages (Q1 a): 32 more lower-bound games on Normal

`--city <denver|seattle|los_angeles|new_york> --cgame 3 --expected-roster --difficulty normal --ai-legacy 0`, 8 games a
city, build `35eadea` (no trip or ramp data changed since P13-20's `06c1fcd`; only Legends data and docs). RED's share:

| City (stage) | New (8 each) | P13-20 (6 each) | Combined |
|---|---|---|---|
| Denver (5) | 3/8 | 5/6 | 8/14 |
| Seattle (6) | 2/8 | 4/6 | 6/14 |
| Los Angeles (7) | 5/8 | 5/6 | 10/14 |
| New York (8) | 3/8 | 5/6 | 8/14 |
| **Stages 5-8** | **13/32 = 40.6%** (SE 8.7) | 19/24 = 79.2% (SE 8.3) | **32/56 = 57.1%** (SE 6.6) |

- Against Phase 12's 50%: combined **+1.1 SE**. The new 32 alone read 40.6% (-1.1 SE); the two samples differ by 38.6
  points (3.2 SE of the difference), so P13-20's 79% was mostly a high draw.
- With P13-20's stages 1-4 (8/24 = 33.3%) the whole lower bound is 40/80 = **50.0%** against Phase 12's 40.6%
  (32 games); the early / late split (33 / 57) keeps the shape of Phase 12's (31 / 50).
- **Recommendation: leave `Cities.STAGE_AVG` as it is.** The late stages sit about 7 points over the baseline, within
  noise, and the upper bound is on target (P13-20: 46.9%). A cut of `STAGE_AVG` 6-8 would also lower the upper bound.
- Per game (32): 53.3 shots (43-68), 58.6%, 8.8 min, loser 16.6, fouls 2.4, OOB 1.1, OREB 23.9%, interceptions 0.8,
  0 shot clock, every game one side switch, 32 / 32 FINAL exit 0.

## 4. Self tests on the final data (`70305ca`)

| Test | Result |
|---|---|
| `--legendtest` | **LEGENDTEST OK** (era teams grandfathers, fathers, present, new_generation OK), exit 0 |
| `--legends-test --stars 24 --target 3` (the level the chapter view picks: Normal) | **LEGENDS END**, Kings, 20 games (goal tests 4, retries 4), 49 screens, grand 14/21, fathers 14/21 (Normal's 14 tokens leave Chapter 3 shut, as designed), exit 0 |
| `--legends-test --stars 24 --target 3 --difficulty hard` (extra, to reach Stretch) | **LEGENDS END**, 40 games (goal tests 8, retries 8), 98 screens, every chapter 21/21, exit 0. Stretch's game read "to 13" and his unlock played |
| Import (both copies) | exit 0, no script errors or warnings |

0 `SCRIPT ERROR` lines in any of the 3 test logs or the 387 games.

## 5. Pass / fail

| Check | Result |
|---|---|
| Freight `limit` 6, line and unlock scene | DONE |
| Freight Hard measured (Q3) | 58.3% (24), was 83%; still over Phase 12's 30 (+2.8 SE). **WATCH** |
| Freight Normal measured | 79.2% (24); Phase 12 65 (+1.7 SE). **WATCH** |
| Stretch harder on both levels (Q2) | DONE: 13 before 11, Hard 43.8% (aim 45-60), Normal 45.8% (48 each) |
| Chapter 3 Hard | **PASS**: 43.4% (228) vs baseline 40.0 |
| Trip late stages, lower bound Normal (Q1) | **PASS**: 57.1% combined (56) vs 50 (+1.1 SE); keep `STAGE_AVG` |
| `--legendtest`, `--legends-test` | PASS |
| Games end, no stuck play, shot clock | PASS: 387 / 387 FINAL exit 0, 0 shot clock, one side switch each |

## 6. Suggested next steps (not applied)

- **Freight:** if the owner wants Hard near the Phase 12 30-40%, the hold is no longer the lever (Freight reached 6 in
  4 of 48 games); the challenge is decided by winning to 15. The data levers are `limit` 5 (makes the hold bite) or a
  Fathers-only `challenge_avg` step (moves all six Fathers challenges). Ask before changing.
- **Stretch:** 13 before 11 is committed; 11 before 9 is the measured fallback (Hard 37.5, Normal 66.7).
- **STAGE_AVG:** no change.
- Docs outside this task still name the old numbers: `CLAUDE.md` (Legends, "Freight hold under 7 (to 15)", "Stretch
  race to 11 before 10") and `docs/legends-plan.md` (the plan tables). Left for the coordinator.

## How to rerun

```
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --no-countdown \
    --challenge lg_freight|lg_stretch|lg_<id> --difficulty hard|normal --expected-roster
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --no-countdown \
    --city denver|seattle|los_angeles|new_york --cgame 3 --expected-roster --difficulty normal --ai-legacy 0
```
