# P13-13 QA: the six player types

**Report only.** Nothing in `scripts/` changed in the repo. Any numbers to change are proposals for the lead.

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at **`278b1f5`**: types wired (P13-10), boss playstyles (P13-12) and
the ball call (P13-24). Godot 4.3 stable (Linux), headless, `--fixed-fps 60 --quit-after 400000`.

**Setup:**
- Two project copies (`git archive HEAD`), each with its own `XDG_DATA_HOME`, wiped before every game.
- At most 2 Godot processes at once, fed from one interleaved queue (round r = one game of each type, plus one
  natural game in rounds 1-100). The machine was shared: about 70 s of wall time per game, 13 h in all.
- **Scratch counters.** The copies (not the repo) had 3 extra `stat()` lines: `passes_t<team>` in `main.do_pass()`
  and `intercepts_t<team>` (the picker's team) at both of `ball.gd`'s pick-offs. They only count; they roll nothing.
  Today the repo has only the totals. Propose them for P13-14 (`passes_t` is the per-team pass count the plan's
  "PLAYMAKER leads in passes" check needs).
- The logs, the queue, the parse scripts and `summary.json` are in the scratchpad ZIP `p1313_logs.zip`. The copies
  were deleted.

Flags: type cells `--autoplay --style <type> --no-countdown` (all 3 BLUE players; `all_around` too); natural cell
`--autoplay --no-countdown`. Every cell is the Kings (BLUE, Hard) against the Bridge Runners (RED, Hard), gym, twist
none.
- **RED is today's Quick Game RED, not "an ALL-AROUND crew at even ratings"** (plan 6.2). The lead asked for this
  setup. Its STYLES are `ny_q1 POST, ny_q2 SLASHER, ny_q3 LOCKDOWN` with the `inside` crew lean.
- So the reference for "trades, not upgrades" is the ALL-AROUND cell, not 50%.
- Natural BLUE types: `ud_jojo PLAYMAKER, ud_tank POST, ud_deuce SHOOTER`.

SE: win share sqrt(p(1-p)/n); other means: sd/sqrt(n).

## Health

| Check | Result |
|---|---|
| Import | PASS, clean |
| 1,300 `--autoplay` games (6 x 200 types + 100 natural) | PASS: every one reached `FINAL`, exit 0, 0 `SCRIPT ERROR` / `ERROR` |
| Games end | PASS: longest 55,379 frames (cap 400,000); no stuck players or balls |
| Shot clock violations | PASS: 0 in 1,300 games |
| One side switch | PASS, every game |
| `--humantest` (Hard, Quick Game) | PASS: FINAL 17-21, 7:40, exit 0, no errors. `HUMANTEST steals timed 11/14 ... blocks timed 3/5 ...`; STYLES `0 ud_jojo PLAYMAKER human` |
| `--humantest --city chicago --cgame 1` | PASS: FINAL 4-11 (to 11, Normal, twist wind), 2:57, exit 0, no errors. STYLES `0 ud_deuce SHOOTER human` vs `chi_g1 SHOOTER, chi_a1 PLAYMAKER, chi_a2 LOCKDOWN` |
| `--style` flag | PASS: prints `STYLE TEST BLUE <i> <TYPE>` x3. STYLES marks them `test`; RED keeps its own types |
| Screenshots | not taken: a headless balance task, nothing drawn changed in P13-10 / P13-12 |

## 1. Per type: 200 games each (BLUE = the type, x3)

BLUE win share, with the gap to ALL-AROUND (SE of the difference about 5):

| Type | BLUE won (SE) | vs ALL-AROUND | Over 55%? |
|---|---|---|---|
| ALL-AROUND (reference) | **55.5%** (3.5) | | (the reference itself) |
| SLASHER | **48.0%** (3.5) | -7.5 (-1.5 SE) | no |
| SHOOTER | **40.0%** (3.5) | **-15.5 (-3.1 SE)** | no |
| PLAYMAKER | **54.0%** (3.5) | -1.5 (-0.3 SE) | no |
| POST | **40.5%** (3.5) | **-15.0 (-3.0 SE)** | no |
| LOCKDOWN | **55.0%** (3.5) | -0.5 (-0.1 SE) | no (on the line) |
| natural Kings (100 games) | **43.0%** (5.0) | -12.5 (-2.1 SE) | |

### Shot map

BLUE's own shots:
- rim = dunks + layups;
- mid = jumpers inside the arc;
- three = jumpers beyond the arc (worth 2).

Shares are of rim + mid + three. FG% is by zone. Per-game ranges are in brackets.

| Type | BLUE shots | FG% | rim % | mid % | three % | rim FG | mid FG | three FG | dunks | layups | threes a game |
|---|---|---|---|---|---|---|---|---|---|---|---|
| ALL-AROUND | 28.6 (16-42) | 53.5 | 63.9 | 5.5 | 30.6 | 60.7 | 49.8 | 39.1 | 7.3 | 11.0 | 8.75 (1-16, SE 0.18) |
| SLASHER | 28.8 (20-41) | 56.1 | **74.4** | 7.5 | **18.1** | 60.9 | 49.8 | 39.2 | 9.4 | 12.0 | 5.21 (SE 0.15) |
| SHOOTER | 27.9 (16-41) | 53.5 | 63.4 | 6.8 | **29.8** | 61.1 | 54.5 | 36.9 | **5.8** | 11.9 | 8.32 (2-19, SE 0.21) |
| PLAYMAKER | 28.3 (13-42) | 56.8 | 69.0 | 7.8 | 23.3 | 62.5 | 53.2 | 40.9 | 6.6 | 13.0 | 6.59 (SE 0.18) |
| POST | 27.9 (15-41) | 58.2 | **81.9** | 6.1 | **12.0** | 61.5 | 54.4 | 37.3 | 11.4 | 11.5 | 3.35 (SE 0.12) |
| LOCKDOWN | 28.4 (16-44) | 55.7 | 70.0 | 5.4 | 24.6 | 61.6 | 54.1 | 39.1 | 8.2 | 11.8 | 7.01 (SE 0.17) |
| natural | 27.7 (18-44) | 55.8 | 65.8 | 5.6 | 28.7 | 65.2 | 61.9 | 33.1 | 8.1 | 10.1 | 7.94 |

### Offense and the glass

All BLUE, per game. OREB % is of BLUE's own misses.

| Type | passes (SE) | read passes | kick-outs | lobs (alley-oops) | post-ups (shots) | crashes | leaks | crossovers | rim cuts | drifts | bar vetoes | OREB % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| ALL-AROUND | 36.8 (0.6) | 27.7 | 6.9 | 2.3 | 0 | 0 | 0 | 12.1 | 10.6 | 7.3 | 8.5 | 23.7 |
| SLASHER | 38.8 (0.6) | 25.1 | 10.5 | 3.3 | 0 | 1.8 | 5.8 | **20.7** | **20.2** | 9.3 | 8.4 | 26.8 |
| SHOOTER | **31.0** (0.5) | 24.1 | **5.3** | 1.6 | 0 | 0 | 0 | 10.0 | 5.0 | 10.3 | 10.4 | 22.9 |
| PLAYMAKER | **73.1** (1.2) | 53.2 | **17.6** | 2.4 | 0 | 0 | 3.2 | 17.8 | 10.0 | 12.2 | **15.9** | 24.1 |
| POST | 31.2 (0.5) | 23.9 | 4.0 | 3.3 | **1.96 (1.81)** | **9.3** | 0 | 5.5 | 11.3 | 2.7 | 6.2 | **34.3** |
| LOCKDOWN | 43.8 (0.8) | 32.4 | 8.7 | 2.8 | 0 | 1.7 | 0 | 10.5 | 11.7 | 8.3 | 10.3 | 25.6 |
| natural | 41.7 (1.0) | 31.1 | 8.0 | 2.8 | 1.35 (1.25) | 1.1 | 0.9 | 10.9 | 7.7 | 8.3 | 9.9 | 24.7 |

### Defense: what RED does against the type

| Type | RED shots | RED FG% | RED three % | **RED dunks** (SE) | RED layups | RED alley-oops (SE) | soft rim contests | BLUE steals | BLUE blocks | BLUE helps | BLUE closeouts | deny s/game |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| ALL-AROUND | 27.6 | 58.5 | 18.9 | 10.77 (0.22) | 9.80 | 3.54 (0.14) | 3.67 | 5.33 | 4.05 | 15.5 | 14.3 | 0 |
| SLASHER | 27.7 | 59.2 | 18.6 | 10.69 (0.21) | 9.87 | 3.50 (0.12) | 3.63 | 5.92 | 4.08 | 15.6 | 14.2 | 0 |
| SHOOTER | 28.1 | 58.8 | 20.7 | 10.85 (0.24) | 9.56 | 3.00 (0.14) | 3.78 | 4.87 | 3.62 | 15.9 | **8.3** | 0 |
| PLAYMAKER | 27.5 | 59.2 | 18.5 | 10.99 (0.24) | 8.96 | **4.68** (0.15) | 4.41 | 6.46 | 3.88 | 15.1 | 10.6 | 475 |
| POST | 28.7 | **55.9** | 22.2 | 10.82 (0.21) | 9.57 | 4.28 (0.14) | 3.54 | 3.90 | 4.65 | 12.9 | 12.6 | 0 |
| LOCKDOWN | **27.0** | 59.7 | **16.6** | **12.96** (0.23) | **6.82** | **5.60** (0.15) | **6.26** | **6.58** | 4.20 | **17.5** | 11.4 | 492 |
| natural | 28.2 | 57.1 | 23.3 | 10.25 (0.33) | 9.68 | 4.21 (0.18) | 3.95 | 4.41 | 4.45 | 11.9 | 9.2 | 162 |

### Fouls and interceptions

Per game.

| Type | BLUE fouls (SE) | block fouls | shield-poke fouls | RED fouls | all fouls | interceptions: by BLUE / by RED (of BLUE's passes) |
|---|---|---|---|---|---|---|
| ALL-AROUND | 1.25 (0.07) | 0.91 | 0.34 | 1.10 | 2.35 | 0.24 / 0.26 |
| SLASHER | 1.45 (0.09) | 1.09 | 0.35 | 1.59 | 3.04 | 0.21 / 0.33 |
| SHOOTER | 1.41 (0.08) | 1.05 | 0.35 | 1.19 | 2.60 | 0.20 / 0.24 |
| PLAYMAKER | 1.45 (0.10) | 0.97 | 0.48 | 1.15 | 2.60 | 0.20 / 0.54 |
| POST | 1.50 (0.08) | 1.21 | 0.30 | 1.66 | 3.17 | 0.25 / 0.15 |
| LOCKDOWN | 1.44 (0.08) | 0.96 | 0.47 | 1.40 | 2.83 | 0.23 / 0.28 |
| natural | 1.38 (0.12) | 0.99 | 0.39 | 1.32 | 2.70 | 0.18 / 0.26 |

### Game shape per cell

Game length (min): ALL-AROUND 10.1, SLASHER 10.4, SHOOTER 9.9, PLAYMAKER 10.6, POST 10.3, LOCKDOWN 10.7.
- Total shots: 55.4-56.5 in every cell. FG%: 56.0-58.0. The loser scores 16.0-16.8.
- Games over 11 min: 16% (SHOOTER) to 36.5% (PLAYMAKER).
- PLAYMAKER and LOCKDOWN run longest (10.6 / 10.7 min).

### Checks (plan 6.2, "each type shoots like its type" and "trades, not upgrades")

| Check | Result |
|---|---|
| No type over 55% BLUE wins | **PASS, with a caveat.** The best is LOCKDOWN at 55.0 (SE 3.5), so its 1-SE band reaches 58.5. Against this RED, ALL-AROUND itself wins 55.5. No type beats ALL-AROUND. |
| No type simply weaker (the other half of "trades") | **FAIL for SHOOTER and POST.** Both are about 15 points under ALL-AROUND (3 SE). SLASHER is -7.5 (1.5 SE, watch). The natural Kings (PLAYMAKER, POST, SHOOTER) win 43%. |
| Shot maps clearly different | **PASS for 4, FAIL for SHOOTER.** SLASHER (74% rim, 18% three), POST (82% rim, 12% three), PLAYMAKER (more mid, 23% three) and LOCKDOWN (25% three) each differ from ALL-AROUND by many SE. **SHOOTER's map is ALL-AROUND's:** 63 / 7 / 30 vs 64 / 6 / 31. |
| SHOOTER over 40% of his shots beyond the arc | **FAIL:** 29.8% (ALL-AROUND 30.6%) |
| POST over 70% inside 10 ft | **PASS:** 81.9% at the rim alone (jumpers inside 10 ft not counted per team, so this is a floor) |
| SLASHER most at the rim | **PASS:** 74.4% |
| PLAYMAKER leads his team in passes | **PASS on the team level:** 73.1 passes a game vs 36.8, kick-outs 17.6 vs 6.9. Per player there is no counter yet: in the natural games `ud_jojo` (PLAYMAKER) can't be split from his mates. |
| OREB about 25% with `crash` on | **PASS** overall: 25.5-27.8% per cell. POST is 31.2% (its own 34.3%, 9.3 crashes a game, as meant). |
| Interceptions still few (`deny`) | **PASS:** 0.40-0.74 a game (the baseline had 2.9). PLAYMAKER's passes are picked off 0.54 a game, the same rate per pass (0.74%) as ALL-AROUND's (0.71%). **`deny` produces no extra pick-offs:** by BLUE 0.23 (LOCKDOWN) and 0.20 (PLAYMAKER) vs 0.24. |
| Shot clock, stuck games, errors | PASS (0, 0, 0) |

## 2. The two open items from P13-10

### (a) "SHOOTER takes fewer 2s than ALL-AROUND": real in effect, not in count

- **Count:** 8.32 threes a game (SE 0.21) vs 8.75 (SE 0.18). That is -0.43, about 1.6 SE: "fewer" is not proven.
- **Share:** 29.8% vs 30.6%, the same. Total CPU off-the-dribble 2s (`cpu_threes`, both teams) are 14.3 vs 14.0;
  catch-and-shoot 2s are 4.3 vs 4.7.
- **The real finding:** the SHOOTER table does not make him shoot more 2s at all. Its three keys are spent:
  1. **`three_chance` saturates.** In `_read_decide()` the off-the-dribble 2 rolls `randf() < sv("three_chance",
     CPU_THREE_CHANCE 0.9)`. SHOOTER's 1.25 gives 1.125, so the roll always passes. The most the key can add is
     1/0.9 = **+11%** on that one branch, and the read bar (`_read_jumper()`) then vetoes some of those: SHOOTER has
     10.4 vetoes a game vs 8.5.
  2. **The same cap on `relocate`:** `READ_DRIFT_CHANCE` 0.7 x 1.6 = 1.12. The measured drifts are 10.32 vs 7.29 =
     x1.42, exactly the cap 1/0.7 = 1.43. This confirms that the code saturates as read.
  3. **The rest of the SHOOTER offense pulls the other way:**
     - `kick_chance` 0.8 (on the passer): kick-outs 5.3 vs 6.9, kick catches beyond the arc 12.4 vs 13.4. In an
       all-SHOOTER crew this cuts the catch-and-shoot 2s.
     - `drive` 0.7, `cut_chance` 0.5 (rim cuts 5.0 vs 10.6), `lob_chance` 0.8 (alley-oops 1.6 vs 2.3).
     - `layup_chance` 1.2 (dunks 5.8 vs 7.3).
- **Why SHOOTER loses (40%), as a trade:** BLUE scores 18.3 vs 18.8 and RED scores 19.2 vs 18.4.
  - Offense: no more 2s and fewer dunks.
  - Defense: `closeout` 0.9 raises the start distance (`READ_CLOSEOUT_START_FT / closeout`), so closeouts fall to
    8.3 vs 14.3 a game. RED shoots more 2s (20.7% vs 18.9%). `help` 0.8, `help_side` 0.8 and `jump_chance` 0.9 cost
    blocks (3.6 vs 4.1).
  - He gives up a lot and gains nothing.

**Proposed fix** (for the lead; not applied, not measured):
1. **Code (gameplay A, `player.gd`):** let an x key above the cap still act.
   - Recommended: give `three_chance` its room: the 2's `open_ft >= CPU_THREE_OPEN_FT` becomes
     `CPU_THREE_OPEN_FT / maxf(1.0, type_mult("three_chance"))`, so SHOOTER takes it at 2.4 ft of room instead of 3.0.
   - Or keep the roll and lower the read bar for his 2s by the same factor.
   - Every other type is <= 1.0 on `three_chance`, so only SHOOTER (and a boss's `clutch` x2) moves.
2. **Table (`scripts/styles.gd` `TYPE_TABLES[SHOOTER]`), either way:**
   - `kick_chance` 0.8 -> **1.1**: his crew feeds the arc.
   - `layup_chance` 1.2 -> **1.0**: gives back the dunks.
   - `closeout` 0.9 -> **1.0**: today's closeouts.
   - `relocate` 1.6 -> **1.4**: no change in play, it is capped at 1.43 anyway; this only makes the table honest.
   - Expect three share 35-40% and a win share back near ALL-AROUND. Recheck at 200 games.

### (b) "LOCKDOWN gives up more dunks and fouls": the dunks are real, the fouls are not LOCKDOWN's

- **Dunks: real.** RED dunks 12.96 a game (SE 0.23) vs 10.77 (0.22): +2.2, about 7 SE.
  - RED does not get more rim shots: dunks + layups are 19.8 vs 20.6, and RED shoots less (27.0 vs 27.6).
  - Its layups turn into dunks (6.8 vs 9.8).
  - The win share does not suffer (55.0%): LOCKDOWN steals more (6.6 vs 5.3) and RED's 2s fall (16.6% vs 18.9%).
- **Cause 1, `deny` (most of it):** RED alley-oops are 5.60 vs 3.54 (+2.1, about 10 SE). That is about all of the
  +2.2 dunks (`alleyoop_dunks`, both teams: 7.42 vs 5.12).
  - It follows the deny amount: ALL-AROUND (deny 0) 3.54, PLAYMAKER (0.15) 4.68, LOCKDOWN (0.30) 5.60.
  - `defense._deny()` lerps the off-ball defender toward the point `STYLE_DENY_FT` 6 ft from his man toward the
    ball, about 490 s of a game. His man is then open behind him for the lob.
  - It buys nothing: BLUE's pick-offs are 0.23 vs 0.24.
- **Cause 2, beaten defenders (the rest):** soft rim contests (`rim_soft_contests_t1`: the man on the shooter is
  beaten, trailing or coming down) are 6.26 vs 3.67.
  - `poke_chance` 1.25 means more pokes (85.5 vs 69.3) and more poke freeze (1,623 vs 1,314 frames a game).
  - `on_ball_gap` 0.85 adds to that. A frozen or trailing defender leaves the driver a dunk instead of a layup.
- **Fouls: not real as a LOCKDOWN problem.**
  - LOCKDOWN commits 1.44 (SE 0.08) vs ALL-AROUND 1.25 (0.07), +0.19, about 1.8 SE. But every type sits at
    1.41-1.50: SHOOTER 1.41, SLASHER 1.45, PLAYMAKER 1.45, POST 1.50. ALL-AROUND is simply the lowest.
  - LOCKDOWN's only own part is shield-poke fouls, 0.47 vs 0.34 (PLAYMAKER 0.48, both have `poke_chance` 1.2+).
  - That is +0.13 a game, which I wouldn't tune.

**Proposed fix** (not applied):
1. `styles.gd` LOCKDOWN `deny` 0.3 -> **0.1** and PLAYMAKER `deny` 0.15 -> **0.05**. Expect RED alley-oops near
   3.5-4.0 and RED dunks near 11.
2. Or, in code (`defense._deny()`): no deny while his man is inside `CPU_CUT_MIN_FT` of the rim or cutting
   (`alley_cut`), so the lean stays on the perimeter where a pick-off can happen.
3. This makes LOCKDOWN stronger, and it sits at 55.0 already. So pair it with `poke_chance` 1.25 -> **1.15**:
   fewer freezes, fewer soft contests. Recheck the 55% line at 200 games.

## 3. Natural types: 100 games, Hard

Vs the CLAUDE.md bands and the P13-02 baseline (Hard, 150 games, `96c33f2`). Mean (range).

| Stat | Natural (P13-13) | Baseline Hard (P13-02) | CLAUDE.md band | Verdict |
|---|---|---|---|---|
| RED won | **57.0%** (SE 5.0) | 45.3% (SE 4.1) | | **+11.7, about 1.8 SE**: see below |
| Shots | 55.8 (36-88) | 60.6 (38-95) | 55-90 | low edge: 47% of games under 55 (baseline 22%) |
| FG% | 56.5 | 54.7 | about 50 | high, as the baseline said |
| Length (min) | 9.9 (6.8-14.2) | 9.7 | 7-11 | PASS on the mean; 19% over 11 |
| Loser's points | 16.3 (8-20) | 16.4 | 12-20 | PASS; 11% under 12 |
| Fouls | 2.7 (0-6) | 2.05 | 1-5 | PASS (8% with 0, 5% over 5) |
| Out of bounds | 0.87 (0-4) | 1.11 | 1-2 | PASS |
| OREB % of misses | 27.0 | 26.4 | about 25 | PASS |
| Interceptions | **0.44** (0-3) | 2.90 (0-7) | few | PASS, and far fewer: the read layer's safe lanes |
| Shot clock / switches | 0 / 1 every game | 0 / 1 | | PASS |

- **The Hard RED share moved up** (45% -> 57%, about 1.8 SE: likely, not proven at 100 games).
  - The type cells explain it: the same Kings as all ALL-AROUND win 55.5% (= the baseline's 54.7% BLUE).
  - As their natural PLAYMAKER, POST and SHOOTER they win 43%, and two of those three types are the weak ones above.
  - For P13-14: fix SHOOTER and POST first, then measure the levels. Otherwise Quick Game Hard will look harder
    only because the Kings drew two weak types.
- Shots keep sliding (60.6 -> 55.8, about 5 SE) and FG% rises (54.7 -> 56.5).
  - This is the smarter shot bar, as P13-02 warned.
  - The 55-90 band no longer describes the game.
- **Proposed bands for the lead to confirm:** about 56 shots (40-80) at about 56%, 10 min (7-13), loser 16 (10-20),
  fouls about 2.5 (0-6), OOB about 1, OREB about 26%, interceptions under 1 (at most 4).

## 4. Suggested tuning (proposals only: constants and table values; recheck each at 200 games a type)

| Where | Now | Proposed | Why |
|---|---|---|---|
| `player.gd` 2's room (code, gameplay A) | `open_ft >= CPU_THREE_OPEN_FT` | `/ maxf(1.0, type_mult("three_chance"))` | SHOOTER's `three_chance` is dead above x1.11 (item a) |
| `styles.gd` SHOOTER `kick_chance` | 0.8 | 1.1 | catch-and-shoot 2s for a shooting crew |
| `styles.gd` SHOOTER `layup_chance` | 1.2 | 1.0 | dunks 5.8 vs 7.3 |
| `styles.gd` SHOOTER `closeout` | 0.9 | 1.0 | closeouts 8.3 vs 14.3; RED 2s up |
| `styles.gd` SHOOTER `relocate` | 1.6 | 1.4 | capped at 1.43 in play (no change; honest table) |
| `styles.gd` POST `three_chance` | 0.25 | 0.4 | POST wins 40.5%. 5.4 fewer 2s a game cost about 4 points; the extra rim shots give back about 3. That nets BLUE 18.2 vs 18.8 and RED 19.0 vs 18.4, with RED's 2s up to 22.2% (`help_side` 1.3, `sag` 1.2). He would still rarely take a 2 (about 5 a game) |
| `styles.gd` LOCKDOWN `deny` | 0.3 | 0.1 | +2.1 RED alley-oops, no pick-offs gained (item b) |
| `styles.gd` PLAYMAKER `deny` | 0.15 | 0.05 | +1.1 RED alley-oops, same reason |
| `styles.gd` LOCKDOWN `poke_chance` | 1.25 | 1.15 | soft rim contests 6.3 vs 3.7; keeps LOCKDOWN under 55% once `deny` stops leaking |
| test counters (`main.gd`, `ball.gd`) | totals only | `passes_t<team>`, `intercepts_t<team>` | the per-team pass and pick-off checks (used here in scratch copies) |

Other x keys that saturate the same way should get the same look in P13-14:
- `relocate` (above).
- A boss's `clutch` x2 on `three_chance` (0.9 x 2 = 1.8, P13-12).
- Any future x key above 1/today's chance.

## Bugs filed (BOARD)

- **P13-B3**: SHOOTER's `three_chance` 1.25 and `relocate` 1.6 are capped by the roll (0.9 x 1.25, 0.7 x 1.6 > 1).
  - Steps: `--autoplay --style shooter` vs `--style all_around`, 200 games each.
  - Expected: SHOOTER over 40% of his shots beyond the arc.
  - Actual: 29.8% vs 30.6%; drifts x1.42 = the cap.
- **P13-B4**: `deny` gives up alley-oops and gains no pick-offs.
  - Steps: `--style lockdown` / `playmaker` / `all_around`, 200 each.
  - Expected: more pick-offs, a few more cuts.
  - Actual: RED alley-oops 5.60 / 4.68 / 3.54, BLUE pick-offs 0.23 / 0.20 / 0.24.

## How to rerun

```
godot --headless --path <copy> --import
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --style <slasher|shooter|playmaker|post|lockdown|all_around> --no-countdown
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --no-countdown
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --humantest
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --humantest --city chicago --cgame 1
```
