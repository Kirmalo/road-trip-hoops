# P13-09: QA of the read layer alone (every player ALL-AROUND)

- **Build tested:** `7ccc338` (branch `ccr-f5c087b2-3ojk5f`: P13-04 handler reads, P13-05 defense reads, P13-07
  off-ball and transition reads, P13-08's level keys and crew lean in `difficulty.gd` / `ratings.gd`; player types not
  wired, so every player plays ALL-AROUND). Godot 4.3 stable, Linux, headless, `--fixed-fps 60`. Legacy reference:
  `96bb720` (the Phase 12 build of `docs/qa/phase12.md`).
- **Setup of every game cell:** `--autoplay --no-countdown --court gym --difficulty hard`, 100 games with
  `--quick-teams cornfield_kings,bridge_runners` and 100 with `bridge_runners,cornfield_kings` (the first ball is
  random anyway). Both teams Hard, so read keys at 1.0. The `QUICK TEAMS` line says "RED style inside" in every cell.
- **Isolation:** each Godot run got its own fresh copy of the project (from `git archive`, imported once, then untarred
  per run, `config/name="Hoops QA P1309"`) and its own `XDG_DATA_HOME`, all under the session scratchpad. At most 2 of
  my Godot processes at once. Every copy was deleted after its run. Nothing in the worktree's `scripts/` changed.
- **Scratch-only instrumentation** (in the copies only, never committed). (1) A `HOOPS_SEED` env read right after the
  How to Play seed in `main.gd` `_ready()`, used only for the seeded runs. (2) In `release_shot()`, right after
  `var pts`, counters `qa_val_sum_t<team>` (sum of make odds x points), `qa_low_t` (odds x points < 0.4), `qa_bad_t`
  (the same with more than 6 s on the shot clock), `qa_bad_jumper_t` and `qa_early_t`. It only adds stats keys and
  draws no roll. A seeded reads game with and without it printed the same output, apart from the `qa_` keys and the
  `AI COST` timings, so every game cell below ran on the instrumented copy.
- **Runs:** 660 game-cell games + 6 `--humantest` + 6 seeded runs + 6 `--ai-cost` runs + 4 xvfb `--shots` runs.
  Every run ended with its `FINAL` line and exit 0. **0 `SCRIPT ERROR` lines.** Import clean (exit 0, no
  warnings).

## 1. Headline: 200 games, reads vs legacy vs Phase 12

| Stat | **Reads, 200** | Legacy (`--ai-legacy both`), 200 | Phase 12 (P12-30), 200 | CLAUDE.md band | Reads |
|---|---|---|---|---|---|
| Shots | **54.3 (35-83)**; 102 of 200 games under 55 | 60.5 (36-93) | 61.1 (41-87) | about 55-90 | low edge |
| FG % | **55.7%** (games 41-75) | 52.4% (41-81) | 53.0% (38-73) | about 50% | high edge |
| Game length | **9:34 (5:59-14:27)**; 31 over 11:00, 6 under 7:00 | 9:33 (5:01-14:03); 28 over, 6 under | 9:38 (6:23-13:52); 41 over, 5 under | 7-11 min | pass |
| Loser's points | **15.8 (9-20)** | 15.9 (8-20) | 16.4 (4-20) | usually 12-20 | pass |
| Fouls | **2.3 (0-7)** | 2.1 (0-9) | 2.1 (0-8) | about 1-5 | pass |
| Out of bounds | **0.9 (0-5)**; 85 games with none | 1.2 (0-5); 53 with none | 1.1 (0-5) | 1-2 | low edge |
| Side switches | 1 in every game | 1 in every game | 1 | one | pass |
| Offensive rebounds | **23.2% of 4,732 misses** | 26.1% of 5,693 | 25.8% of 5,679 | about 25% | pass |
| Putbacks | **2.2 (0-8)** | 3.3 (0-10) | 3.3 (0-9) | | |
| Interceptions | **0.5 (0-3)** | 2.8 (0-9) | 2.9 (0-8) | few | pass (6x fewer) |
| Shot-clock violations | **0** | 0 | 0 | few | pass |
| Passes | 80.7 (46-122) | 91.9 (40-158) | | | |
| 2s (jumpers beyond the arc) | 15.6 (6-28) | 12.6 (3-27) | 12.4 | | |
| Jumpers inside the arc | 3.3 | 17.1 | | | see 3.3 |
| Dunks + layups | 35.5 (17-56) | 30.8 (15-48) | | | |
| Steals / blocks | 9.5 / 7.0 | 8.9 / 7.7 | | | |
| Possessions per team | 28.3 | 31.5 | | | |
| **Bad shots** (odds x points < 0.4, clock > 6 s) | **0.6 (0-3)** | 7.1 (0-17) | | halved | **PASS: -92%** |
| Mean shot value (points per field goal try) | **0.712** | 0.652 | | up | **PASS: +9%** |
| BLUE wins | **100/200 (50.0%, SE 3.5)** | 87/200 (43.5%, SE 3.5) | 97/200 (48.5%) | about even | pass |
| Kings wins | **96/200 (48.0%)** | 87/200 (43.5%) | 95/200 (47.5%) | about even | pass |
| Unfinished, stuck, script errors | **0** | 0 | 0 | 0 | pass |

By order (reads): Kings BLUE 54.6 shots, 55.4%, 9:35, interceptions 0.4; Runners BLUE 54.0 shots, 55.9%, 9:33, interceptions 0.5.
The legacy cell matches Phase 12 on every row within noise (shots 60.5 vs 61.1, FG 52.4 vs 53.0, 9:33 vs 9:38, OREB
26.1 vs 25.8, interceptions 2.8 vs 2.9), as it should with `--ai-legacy both` byte for byte (section 4).

**Verdict:** the read layer plays inside the bands. Two rows sit at the edge: shots (54.3, half the games under 55)
and FG% (55.7%). Out of bounds (0.9) is just under 1. Interceptions fell from 2.8 to 0.5 a game. No team or side lean
(BLUE 50.0%, the Kings 48.0%). The plan's main check passes clearly: **bad shots fell 92%** (7.1 to 0.6 a game).

## 2. READS counters per game (reads cell, 200 games; both teams together, about half each)

| Counter | Per game (range) | Per team | Note |
|---|---|---|---|
| `read_vetoes` (P13-04) | 16.6 (5-36) | 8.2 / 8.4 | jumpers under the bar skipped |
| `read_passes` | 62.2 (35-95) | 30.8 / 31.4 | lane-checked passes by pass value |
| `read_resets` | 15.7 (7-27) | 7.7 / 8.0 | back out against a waiting rim protector |
| **`read_helps`** (P13-05) | **22.3 (9-42)** | **11.3 / 11.0** | |
| `read_splits` | 22.3 (9-42) | 11.3 / 11.0 | equal to helps in every game (a help always brings a split) |
| **`read_closeouts`** | **30.1 (16-51)** | **14.9 / 15.1** | |
| `read_stops` | 7.3 (0-17) | | stop the ball in transition |
| `read_sprint_backs` | 60.0 (30-114) | | |
| `read_poke_safe` / `read_poke_cross` | 107.4 / 2.6 | | rolls that read moved (one per poke roll, not per poke) |
| `read_spots` (P13-07) | 225.6 (149-331) | | |
| `read_drifts` | 15.5 (5-32) | | |
| `read_backdoors` | 8.9 (1-20) | | |
| `read_pushes` / `read_pullouts` | 30.7 / 12.9 | | |
| `read_lanes` / `read_trails` | 55.1 / 57.2 | | counted per player run |
| `rim_cuts` | 22.5 (8-47) | | legacy 9.7 (back doors count here too) |
| `cpu_kickouts` | 13.9 (3-26) | | legacy 7.6 |
| `late_closeouts` (contests after `CLOSEOUT_GRACE`) | 7.7 (2-16) | | legacy 11.7: closeouts arrive sooner |

All counters are 0 in the legacy cell. In the mixed cell, BLUE's counters are 0 and RED's read counters are about half
of the reads cell's totals (helps 8.3, closeouts 17.4, vetoes 8.4, read passes 29.7), as expected. Every new mechanic
fires in every game; none is stuck at 0 (lowest: `read_stops` 0 in a few games, `read_backdoors` 1).

## 3. Bad shots and shot mix

**Definition (plan 6.2):** a field goal try whose make odds at the release x its points is under 0.4, with more than
6 s on the shot clock. The odds are `shot_probability(p, quality)` at the release, with the real release quality
(the plan's read uses `READ_QUALITY` 1.15, the middle of the same range). Free throws are not counted.

| | Reads | Legacy | Change |
|---|---|---|---|
| Bad shots per game | **0.6 (0-3)** | 7.1 (0-17) | **-92%** |
| Low-value shots, any clock | 0.7 | 7.2 | -90% (almost all legacy ones came early in the clock) |
| Bad shots that were jumpers | 100% | 100% | rim moves never fall under 0.4 |
| Mean shot value | 0.712 | 0.652 | +9% |
| Contested inside-the-arc jumpers (`shotq_jumper_cont`) per game | 2.2 (made 58%) | 14.5 (made 49%) | -85% |
| Contested 2s (`shotq_three_cont`) per game | 13.3 (made 39%) | 10.6 (made 40%) | +25% |

A second, simpler measure gives the same answer with stock counters only: contested jumpers inside the arc (about 0.38
x 1 point, under the bar) fell from 14.5 to 2.2 a game.

**3.3 The mid-range is almost gone.** Jumpers inside the arc fell from 17.1 a game to 3.3. By the game's own numbers
that is right: a jumper inside the arc with a man within 6 ft is worth about 0.45 and the bar is 0.55. A 2 with
3 ft of room is worth about 0.8 even when the closeout gets there in time. So the read brain plays 2s and rim moves
only. With types still off this is expected, but it is a variety risk for P13-10 (see proposals).

## 4. Legacy byte for byte (`--ai-legacy both` vs the Phase 12 build 96bb720)

Both copies were patched the same way with the scratch `HOOPS_SEED` read. The Phase 12 copy ignores `--ai-legacy`.

| Seed | Command | Result |
|---|---|---|
| 11 | `--autoplay --no-countdown` (Kings BLUE) | **identical** whole output (md5 `53e4b7a4...`), FINAL 21-18, 9:30 |
| 4242 | `--autoplay --no-countdown --quick-teams bridge_runners,cornfield_kings` | **identical** (md5 `c6dcde56...`), FINAL 21-15, 8:36 |

`--ai-legacy both` prints no `READS` line, so the output matches Phase 12 line for line. Also checked: a seeded reads
game (seed 11, `--ai-cost`) ran twice, from two different copies (one with the `qa_` counters), and played the same
game (identical output, apart from the `qa_` keys and the timing numbers). A seeded reads game repeats.

## 5. Is the read brain an upgrade? Mixed cells

| Cell (200 games unless noted) | Reads side wins | Reads side: FG / value / bad | Legacy side: FG / value / bad |
|---|---|---|---|
| `--ai-legacy blue` (reads RED vs legacy BLUE) | **142/200, 71.0% (SE 3.2)** | 57.2% / 0.725 / 0.21 | 50.7% / 0.646 / 3.17 |
| ... Runners on reads (Kings BLUE legacy) | 76/100 (76.0%, SE 4.3) | | |
| ... Kings on reads (Runners BLUE legacy) | 66/100 (66.0%, SE 4.7) | | |
| `--ai-legacy 0` (stand-in human: BLUE slot 0 legacy, all else reads), **60 games** | RED 37/60, **61.7% (SE 6.3)** | RED 56.6% / 0.720 | BLUE 52.6% / 0.691 |
| Symmetric reads, for reference | RED 50.0% | | |

In the mixed cell the reading team scores 19.7 points a game to 17.3. Stats otherwise in the bands (57.5 shots, 53.9%,
9:25, loser 15.9, interceptions 1.7, 0 shot-clock violations).

**Reads are a clear upgrade, not just a change of style:** a reading crew beats the same crew on today's brain 71% of
the time at even ratings, by shot selection mostly (mean shot value +0.08, FG +6.5 points, about 10 fewer bad shots per 100
tries). That is "harder" by the plan's yardstick. Symmetric play stays even, so the CPU-vs-CPU ramp cells will barely
move. The stand-in human cell is where it shows: RED 61.7% against a BLUE whose slot 0 plays today's brain (today
about 50%). That is 60 games only, so the error is wide (SE 6.3), but it points at roughly +10 points for RED against
a human on Hard. P13-14 should measure it on 200 games per level (plan 6.2). An extra 60 games, outside the brief.

## 6. `--ai-cost`

| Run | Reads time per frame (whole game) | Team plan | Notes |
|---|---|---|---|
| `--autoplay` Kings BLUE (machine load about 6 on 4 cores) | 22.0 us | about 7 us | 10:21 game |
| `--autoplay` Runners BLUE (same load) | 21.8 us | | 11:40 game |
| `--humantest` | 16.0 us | | 8:01 game |
| seeded reads game (seed 11, earlier, less load) | 15.7 us | 5.5 us | |
| scratch copy also timing `_read_decide()`, 2 games | 15.8 / 16.4 us | | of it the handler's decision reads 1.9 / 2.1 us |
| `--ai-legacy both` | 0.0 us | 0.0 | |

The mean is about 16-22 us a frame, about 0.1% of a 16.7 ms frame. P13-05 measured about 14 and P13-07 13.5. The
spread follows the machine load: two other agents ran Godot at the same time, load 5-12 on 4 cores. The per-30 s
`max` reached 4-14 ms on single frames in most windows. On a box this loaded that is very likely the process being
descheduled, not the reads (a team plan is 3 x 3 distances). Still, **check the web build's `--fps` on a quiet machine
or the tablet** before P13-22. The handler's decision reads cost about 82 us per decision (627 decisions in a 7:33
game), measured in a scratch copy because `--ai-cost` does not time them (P13-B1).

## 7. `--humantest` (5 reads, 1 legacy, Hard)

| Run | Final | Length | Shots | FG | Interceptions | OREB | Helps (BLUE / RED) | Closeouts | Vetoes (BLUE / RED) |
|---|---|---|---|---|---|---|---|---|---|
| reads 1 | 20-21 | 11:24 | 88 | 43% | 5 | 13/50 | 22 / 30 | 21 / 28 | 3 / 23 |
| reads 2 | 21-14 | 7:29 | 61 | 52% | 1 | 9/28 | 16 / 19 | 13 / 12 | 0 / 14 |
| reads 3 | 21-19 | 8:32 | 63 | 57% | 6 | 10/27 | 15 / 27 | 13 / 24 | 0 / 23 |
| reads 4 | 17-21 | 8:51 | 68 | 50% | 4 | 5/33 | 20 / 27 | 20 / 23 | 1 / 33 |
| reads 5 | 21-18 | 7:15 | 55 | 60% | 3 | 5/22 | 17 / 17 | 12 / 12 | 2 / 20 |
| legacy 1 | 21-14 | 6:00 | 53 | 62% | 0 | 5/20 | 0 / 0 | 0 / 0 | 0 / 0 |

Every run ended clean with its `HUMANTEST` line (steals timed 8-21, blocks, box-out assist all working). BLUE's
vetoes are 0-3: only the human's two CPU teammates read, and the human is never vetoed (he is never steered, as the
rules say). BLUE helps and closeouts come from his CPU teammates on defense. The scripted human throws more picks
(1-6), so interceptions are higher than in autoplay.

## 8. Screenshots (xvfb, 1280x720)

- `--shots` (human game) and `--shots --autoplay`: the HUD is readable, nothing is off screen, and the buttons cover
  neither rim. Same as Phase 12.
- A seeded pair (seed 11, reads vs `--ai-legacy both`, a scratch copy saving a frame every 450 frames, 30 frames
  each): I looked for players bunched, stuck or running in circles. **No stuck player and no circling in any frame.**
  The read brain spreads the floor a bit better off the ball: wide lane runners and a trailer in transition, a
  shooter drifting to the far wing on a drive. On a drive, help + split pull two defenders into the paint, so 4-5
  players sit within about 15 ft of the ball. The legacy frames show the same knots at the ball (and more of them in
  midcourt), so this is not new and nothing looks broken.

## 9. Pass / fail

| Check | Result |
|---|---|
| Import, no script errors | PASS |
| 200 reads games in the CLAUDE.md bands | PASS. Shots (54.3) and FG (55.7%) at the edge, OOB 0.9 just under |
| Bad shots at least halved | **PASS (-92%)** |
| Mean shot value up | PASS (+9%) |
| Helps and closeouts per game | 22.3 and 30.1 (about 11 and 15 per team); interceptions still few (0.5) |
| OREB about 25% | PASS (23.2%) |
| No team or side lean | PASS (BLUE 50.0%, Kings 48.0%) |
| Legacy byte for byte, 2 seeds | **PASS** |
| `--ai-cost` | PASS on the mean (16-22 us/frame); the tool misses the handler reads (P13-B1) |
| Smarter, not harder | **Not yet**: reads beat legacy 71% (SE 3.2); stand-in human cell RED 61.7% (60 games). For P13-14 |
| Games end, nothing stuck, every read fires | PASS |

## 10. Bugs

- **P13-B1 (minor, test output): `--ai-cost` misses the handler's decision reads and files the off-ball reads under
  "defense".** Steps: `--autoplay --ai-cost`. Expected: the `AI COST` line covers every read (plan 1.4), split by
  where the time goes. Actual: `handler_ai()` calls `_read_decide()` (P13-04: shot values, pass values, the reset)
  with no timing, so its time is never counted (about 1.9 us/frame, 82 us per decision, measured in a scratch copy).
  P13-07's `_read_cost()` calls (spots, lanes, back door, push) do go in, but through `main.ai_cost_add()`, which the
  line prints as "defense" (`defense = total - plan`). Fix: time the `_read_decide()` call in `handler_ai()` with
  `_read_cost()`, and give main.gd a third sum so the line reads "plan / defense / offense".
- **P13-B2 (minor, known): the `READS` line has only P13-05's counters.** `read_vetoes`, `read_passes`,
  `read_resets` (P13-04) and the P13-07 counters print only in the stats dict. P13-07's note says main.gd was not in
  its task. Fix: add an offense half to the `READS` line (vetoes, passes, resets, spots, drifts, back doors, pushes,
  pull-outs, lanes, trails).
- Board housekeeping (not a game bug): `docs/BOARD.md` lists **P13-08 twice** in Wave 3: the REVIEW row and a stale
  TODO row below P13-07's note.

No gameplay bugs: no stuck or endless game (longest 14:27), no shot-clock violation in 660 games, no script error.

## 11. Proposals (numbers for the lead; no code changed)

1. **Measure the human-facing edge before tuning (P13-14).** Run 200 games of `--ai-legacy 0` (or `b0`) per level.
   If Hard RED stays over 55% (today about 50%), the lightest knob is Hard's `read_strength` 1.0 -> 0.85 (the bar and
   the pass edge drift toward today's), not the reads' constants. Normal 0.75 and Easy 0.5 then follow the plan's
   per-level targets.
2. **Shots at the band's floor, FG at its top:** `Reads.READ_SHOOT_EV` 0.55 -> 0.50 would let back about a third of
   the 16.6 vetoes a game (the open mid-range jumper at about 0.56 and the lightly contested one at about 0.45-0.50).
   Aim: about 57 shots, about 54%. Or the lead keeps the bar and moves the band for the read brain (proposal below).
3. **The mid-range (3.3 inside-the-arc jumpers a game, from 17.1):** let P13-10's SHOOTER and POST `selectivity`
   below 1.0 bring it back for those types (e.g. SHOOTER 0.85: a 0.47 jumper clears). ALL-AROUND stays at 1.0.
   Otherwise every crew plays "2s and rim" only.
4. **Interceptions 0.5 a game (from 2.8):** if the lead wants the pick-off back as a defensive play the human sees,
   `player.READ_PASS_SAFE_MIN` 0.75 -> 0.65 (lets a few riskier read passes through; expect about 1 a game).
   Optional: "few" is met.
5. **Proposed bands for the read brain** (for the lead to confirm, Quick Game Hard vs Hard, types off): shots 50-85
   (mean about 54-60), FG about 53-57%, 7-11 min, loser 12-20, fouls 1-5, out of bounds 0-2, OREB 22-27%,
   interceptions 0-2, helps 15-30 and closeouts 20-40 a game, bad shots under 1.5 a game, mean shot value 0.70 or more.
