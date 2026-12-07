# P13-16 Phase 13 QA: Legends challenges on the read brain

**Report only.** No change is committed in `scripts/`. Every candidate below ran in a scratch project copy. The
changes are **proposals** for the owner's check 2, each with its before and after numbers.

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at **`a5da216`**: the preview the owner played at check 1 (the read
brain, the types and boss playstyles, legends' signature moves), with P13-14's first-pass `READ_HARD` and `READ_EASY`
rows in `difficulty.gd`. **Every number here is on a5da216's level values.** P13-14 is retuning `difficulty.gd` /
`styles.gd` at the same time. If its final Hard row changes, the Hard columns below move with it (section 3).

Godot 4.3 stable (Linux), headless, `--fixed-fps 60 --quit-after 400000`.

**Setup:**
- Two project copies (`git archive HEAD`), one per process. A fresh `XDG_DATA_HOME` for every game.
- At most 2 Godot processes of mine at once, on a machine shared with two other agents (load 6-7 on 4 cores).
- Each game ran `--autoplay --challenge <id> --difficulty normal|hard --expected-roster --no-countdown`. This is the
  measure every earlier report used, and plan 6.2's "symmetric" measure: both sides on the new brain. BLUE plays Hard
  values in `--autoplay`, and the level changes RED only.
- The crew: ud_deuce 70/71/72/72/71 (YOU, typed SHOOTER), ud_jojo 71/71/73/71/72 (PLAYMAKER) and ud_tank
  69/68/68/70/69 (POST), the same as in P12-23 and P13-02.
- SE is sqrt(p(1-p)/n).
- The raw logs and scripts are in the scratchpad ZIP `p1316_logs.zip`. The copies were deleted.

## Health

| Check | Result |
|---|---|
| Import | PASS, clean |
| Games | **1,168** `--autoplay` games, all reached `FINAL` with a `CHALLENGE` line and exit 0: 728 on the build, 272 candidate, 168 no-`READ_HARD`. 4 more were killed by me when I stopped a batch, and are not counted. 0 `SCRIPT ERROR` / `ERROR` lines, 0 shot-clock violations |
| Side switch | One in every game but one (an early broken hold) |
| Longest game | 47,133 frames, well under `--quit-after`. No stuck players or balls |
| Per game (728 on the build) | 36.5 shots (11-83), FG 55.1%, fouls 1.44, loser 10.4 points, OREB 25.4% of misses |
| Interceptions | **0.27 a game** (max 4). P12-23 measured 1.31 on the legacy brain. The read brain's passes are much safer |
| Game time | challenges 5.3 min (1.9-9.4), finales 8.9 min (5.4-13.1). P13-02: 4.8 min for Chapter 4 |
| `--humantest` | 2 runs, exit 0. Firewall Normal: met 11-7, "you" 4 of 11. Switch Hard: failed 10-11, "you" 2 of 10. The HUD goal lines print as before |
| `--legendtest` | **LEGENDTEST OK** (worktree build, legends_data.gd unchanged) |
| Screenshots | Not taken. Nothing visual changed in this task, and the challenge HUD line is the same code as P12-23's shot |

## 1. The rates on the read brain (expected crew, 13 games a cell)

Rounds 1-13 of every cell (728 games), interleaved so that each cell got the same share of the machine. Baselines are
the latest tuned numbers per chapter:
- Chapter 1: P10-23 (P10-N2), 140 games a level.
- Chapter 2: P10-23 after the owner's Lockbox `min` 6, 120 games a level.
- Chapter 3: P11-23, 240 games a level; the finale 30.
- Chapter 4: P12-23's package, 180 games a level; the finale 20 (NEW FB). P13-02 re-read it at 47.2 / 30.6 on 36 games.

A cell is 13 games, so its SE is about 13 points. Read the pooled lines. At 13 games, a single cell 1 SE off happens
about a third of the time by chance.

### Pooled

| Chapter | Normal now (SE) | Normal base | Δ in SE | Hard now (SE) | Hard base | Δ in SE |
|---|---|---|---|---|---|---|
| 1 Grandfathers | **56.6** (5.4, 83) | 55.7 | +0.2 | **53.8** (5.6, 78) | 47.1 | **+1.2** |
| 2 Fathers | **51.9** (5.6, 81) | 55.8 | -0.7 | **57.7** (5.6, 78) | 40.8 | **+3.0** |
| 3 Present | **58.2** (5.5, 79) | 50.0 | **+1.5** | **50.0** (5.7, 78) | 40.0 | **+1.8** |
| 4 New Generation | **52.6** (5.7, 78) | 45.0 | **+1.3** | **34.6** (5.4, 78) | 33.3 | +0.2 |
| **All 24 challenges** | **54.8** (2.8, 321) | 51.6 (mean) | +1.1 | **49.0** (2.8, 312) | 40.3 (mean) | **+3.1** |
| Finales, 4 pooled | **64.2** (6.6, 53) | 57 (mean) | +1.1 | **55.8** (6.9, 52) | 37 (mean) | **+2.7** |

What this shows:
- **Normal holds.** It is +3 points over all chapters, about 1 SE. Chapters 3 and 4 sit about 8 points high
  (1.3-1.5 SE), and Chapter 2 sits 4 low.
- **Hard got easier by about 9 points on the challenges and 19 on the finales.** The Normal-Hard gap shrank from
  about 11 points to about 6. Section 3 shows that most of this comes from the `READ_HARD` row.
- **Chapter 2 on Hard is the big mover** (+17, 3 SE). It stays high without `READ_HARD` too (section 3).

### Per challenge, BLUE met % (13 games a cell, 14 in a few Normal cells)

**Δ** marks a cell more than about one cell-SE (13-14 points) from its baseline. The baseline is in brackets.

| Challenge (goal) | Normal now | Hard now |
|---|---|---|
| Steeple (hold < 7, to 15) | 71 [65] | 77 [65] |
| Gate (race 11 before 10) | 43 [40] | 46 [40] |
| Set Shot (fire, to 15) | 64 [60] | **69 [40] Δ** |
| Boxcar (stop x2, to 15) | **36 [65] Δ** | **31 [45] Δ** |
| Velvet (hold < 6, to 11) | **79 [55] Δ** | **85 [70] Δ** |
| Quarterback (comeback 0-2, to 15) | 46 [52.5] | **15 [35] Δ** |
| **Finale grand (to 21)** | 71 [60] | 69 [62.5; 50 pooled over 80] |
| Rooftop (stop x2, to 15) | **69 [55] Δ** | **85 [40] Δ** |
| Ankles (race 11 before 10) | **43 [60] Δ** | **54 [35] Δ** |
| Midrange (fire, to 15) | **46 [75] Δ** | 62 [55] |
| Freight (hold < 7, to 15) | 71 [65] | **77 [30] Δ** |
| Eyes Closed (comeback 0-1, to 15) | 77 [75] | 54 [60] |
| Lockbox (score 6, to 11; "hardest", about 17% or less) | 7 [0-17] | 15 [5-17] |
| **Finale fathers (to 21)** | **54 [70] Δ** | **62 [35] Δ** |
| Deep End (fire, to 15) | **79 [57.5] Δ** | 62 [50] |
| Toolbox (comeback 0-1, to 15) | **54 [77.5] Δ** | 38 [35] |
| Stretch (race 11 before 10) | **77 [60] Δ** | **69 [47.5] Δ** |
| Switch (score 5, to 11; "hardest", about 15%) | 23 [15] | 8 [15] |
| Skylight (stop x2, to 15) | 38 [37.5] | **54 [37.5] Δ** |
| Zigzag (hold < 6, to 11) | **77 [52.5] Δ** | **69 [55] Δ** |
| **Finale present (to 21)** | **69 [53] Δ** | 38 [33] |
| Overclock (race 11 before 10) | 69 [60] | **62 [23] Δ** |
| Long Shadow (comeback 0-1, to 15) | **62 [30] Δ** | 31 [30] |
| Glitch (stop x2, to 15) | **23 [37] Δ** | 23 [30] |
| Updraft (hold < 6, to 11) | 62 [60] | **23 [53] Δ** |
| Halfcourt (fire, cool 3, to 15) | **54 [73] Δ** | 46 [40] |
| Firewall (score 4, to 11; "hardest", about 14%) | **46 [10] Δ** | 23 [23] |
| **Finale next (to 21)** | **62 [45] Δ** | **54 [30] Δ** |

- With 56 cells, about 18 would be flagged by chance. 30 are, and 10 are more than 2 SE off: Boxcar N, Set Shot H,
  QB H, Midrange N, **Rooftop H (+45), Freight H (+47)**, Long Shadow N, Overclock H, Updraft H and **Firewall N
  (+36)**. So the brain did move single challenges, both ways. But 13 games can't tell which one moved by how much,
  except the largest.
- Every goal type was both met and failed. Every challenge is still winnable on both levels. The lowest cell is
  Lockbox Normal at 1/14.

### The "hardest on purpose" three

| Challenge | Target | Normal | Hard | Pooled | Verdict |
|---|---|---|---|---|---|
| Lockbox (`min` 6) | about 17% or less | 7% (1/14) | 15% (2/13) | **11.1%** (3/27, SE 6) | **holds** |
| Switch (`min` 5) | about 15% | 23% (3/13) | 8% (1/13) | **15.4%** (4/26, SE 7) | **holds** |
| Firewall (`min` 4) | about 14% | 46% (6/13) | 23% (3/13) | **34.6%** (9/26, SE 9) | **moved, +2.3 SE** |

"You" (ud_deuce) scores about what he used to:
- Lockbox: 3.4 of 10.8 points on Normal, 2.9 of 10.1 on Hard.
- Switch: 3.3 of 9.3 and 2.8 of 9.4. P11-23: 3.2 and 2.9.
- Firewall: 3.2 of 9.9 and 2.2 of 9.2.

The move on Firewall Normal comes from the crew winning more: Firewall's crew lost 77% of the games on Normal.

## 2. Candidates (scratch copies, before / after)

### a. Firewall `min` 4 -> 5 (re-judged on the same games: exact)

The score goal is judged only at the end. It never ends a game early, and nothing in the sim reads `min`. So the same
games re-judge at any `min`.

| Firewall, the build's 26 games | min 3 | **min 4 (now)** | **min 5** | min 6 |
|---|---|---|---|---|
| Normal (13) | 54 | **46** | **31** | 0 |
| Hard (13) | 38 | **23** | **15** | 0 |
| Pooled | 46 | **34.6** | **23.1** | 0 |

The candidate copy (challenge_avg 75, below) had 16 more Firewall games: at 4, N 0/8 and H 2/8; at 5, 0/8 and 0/8.
**Over all 42 games, `min` 5 reads 14.3% (6/42), the owner's "about 14%".** `min` 4 reads 26.2% (11/42).

### b. The Present `challenge_avg` 72 -> 74

Chapter 3's six challenges, 8 games a cell, 48 a level:

| | Normal | Hard |
|---|---|---|
| at 72 (now, 79 / 78 games) | 58.2 | 50.0 |
| **at 74** (48 / 48 games) | **50.0** (SE 7.2) | **45.8** (SE 7.2) |
| P11-23 baseline | 50.0 | 40.0 |

Normal comes back to its baseline exactly. Hard drops 4 points, and would drop more once section 3's Hard question is
settled. Per challenge at 74 (N / H): Deep End 38 / 50, Toolbox 88 / 38, Stretch 62 / 50, Switch 25 / 25, Skylight
25 / 25, Zigzag 62 / 88. Switch at 74 read 2/8 and 2/8, inside the noise of 15%.

### c. Tried, not proposed

| Candidate | Before -> after (games) | Why not |
|---|---|---|
| New Generation `challenge_avg` 74 -> 75 | N 52.6 -> 41.7, H 34.6 -> **41.7** (48 a level) | Hard went *up*. The two levels together moved -2 points, inside the noise. Chapter 4's Hard is on its baseline already, so a step that also lowers Normal under 45 isn't worth it. |
| Every `finale_stage_avg` +3 (`FINALE_STAGE_AVG` 55 -> 58, fathers 56 -> 59, present 63 -> 66, next 66 -> 69) | Finales pooled N 64.2 -> 62.5, H 55.8 -> 55.0 (40 a level). Per finale N / H: grand 80 / 60, fathers 70 / 50, present 40 / 40, next 60 / 70 | **No measurable effect.** The finale legends already have their top stats at the 95 cap. P9-26 saw the same. The Hard finales are high because of the level row (section 3), not the rating. |

## 3. Why Hard got easier: `READ_HARD` (a question for the lead and P13-14)

On the read brain, `difficulty.gd` gives RED on Hard (and LEGEND) the P13-14 row `READ_HARD`: jumpers x0.965, block
jumps a hair late, poke_on_time x0.86, help_side x0.86, and so on. BLUE in `--autoplay` keeps plain Hard values. So do
the human's CPU teammates in a real game, because `value()` gives `hard_value` to every team but `CPU_TEAM`. On Normal,
RED's row is the old Normal row on the plain Hard value. So `READ_HARD` softens only Hard, and Legends games are no
exception.

A scratch copy with `READ_HARD := {}` (everything else a5da216), Hard, 6 games a cell, 168 games:

| Hard | with `READ_HARD` (the build) | without it (scratch) | Baseline |
|---|---|---|---|
| Chapter 1 | 53.8 (78) | 41.7 (36) | 47.1 |
| Chapter 2 | 57.7 (78) | **55.6** (36) | 40.8 |
| Chapter 3 | 50.0 (78) | 47.2 (36) | 40.0 |
| Chapter 4 | 34.6 (78) | 27.8 (36) | 33.3 |
| **All 24 challenges** | **49.0** (312) | **43.1** (144, SE 4.1) | 40.3 |
| **Finales, 4 pooled** | **55.8** (52) | **41.7** (24, SE 10) | 37 |

- Without the row, Hard is back to within about 1 SE of its baseline: challenges 43.1 against 40.3, finales 41.7
  against 37.
- Most of the Hard rise (about 6 of 9 points on the challenges and most of the finales') is the `READ_HARD` row, not
  the reads themselves.
- **Chapter 2 is the exception.** It stays at 55.6 without the row, so on Hard the read brain itself makes the Fathers
  easier. Rooftop's stops and Freight's hold carry it; both read 67-85% in either copy.

This is a level-row question, so it isn't mine to change (`difficulty.gd` is P13-14's file):
- If P13-14's final Hard row stays about as soft as today's, Legends Hard will read about 49% on the challenges and
  about 55% on the finales, against 40 / 37 in Phase 12. The owner liked the preview's feel with this row in.
- If the lead wants Legends Hard back where it was without touching Quick Game, there are two ways. One is a code
  call: a Legends game skips `READ_HARD`, a `Flow.in_legends()` check in `_read_level_value()`. The other is a
  per-chapter `challenge_avg` +2 on top of (b), which moves Normal too.
- I'd re-measure the Hard columns once P13-14's row is final, before the owner picks any Chapter number.

## Proposals (for the lead and the owner, check 2)

| # | Where | Key | Now | Proposed | Before -> after | Note |
|---|---|---|---|---|---|---|
| 1 | `legends_data.gd`, `lg_firewall` challenge | `min` | 4 | **5** | Firewall 26.2% -> **14.3%** (42 games, exact re-judge) | Back to the owner's "about 14%" and the hardest of the chapter. It reverses P12-23's 5 -> 4, which was right on the legacy brain (5 read 8.9% there). Story lines in `story_text.gd` lines 769 and 775 ("Four points on me", "Four times") would go back to five; the HUD line follows the data. |
| 2 | `legends_data.gd`, `present` row | `challenge_avg` | 72 | **74** | Chapter 3 N 58.2 -> **50.0**, H 50.0 -> **45.8** (48 a level after) | Normal back on P11-23's 50. Hard is still 6 over 40 until section 3 is settled. |
| 3 | (lead / P13-14, not legends_data) | `READ_HARD` in Legends games | applied | the lead's call | Hard challenges 49.0 -> 43.1, finales 55.8 -> 41.7 without it | Section 3 |

Kept as they are, measured:
- Chapters 1 and 2 `challenge_avg` / `mate_drop`. Normal is on its baseline, and Hard is section 3's question.
  Chapter 2 Hard (+17) can't be fixed by a chapter number without pushing its Normal (already 4 under) further down.
- Chapter 4's `challenge_avg` (candidate c).
- Every `finale_stage_avg` (candidate c: no effect).
- Lockbox `min` 6 and Switch `min` 5 (both on target).

**Nothing is committed in `scripts/legends_data.gd`.** Proposals 1 and 2 are measured. But the Hard columns will move
with P13-14's final row, so I left the file alone for the owner's pick at check 2. Proposal 1 is exact, because the
re-judge is the same games, and can go in as is if the owner takes it.

## Watch items

- **Interceptions 0.27 a game** in challenges (P12-23: 1.31). That fits "few", but it may be too few if the owner wants
  passes to feel risky. It is the same in Quick Game (P13 reads).
- **Chapter 2 on Hard:** Rooftop 85% and Freight 77% (13 each), and 83% and 67% in the no-row copy. If they stay
  there after P13-14, Rooftop `count` 2 -> 3 or Freight `limit` 7 -> 6 are the levers. Both hit Normal too.
- Single cells that moved more than 2 SE are listed in section 1. A follow-up at 40 games a cell would be needed
  before touching any of their goal numbers.
- Not measured: Easy, LEGEND and the best crew (out of time on a shared machine; ~110 games an hour for two processes).

## How to rerun

```
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --challenge <lg_id | fin:<chapter>> \
    --difficulty normal|hard --expected-roster --no-countdown
```

Run each game in its own wiped `XDG_DATA_HOME`. The verdict is the `CHALLENGE <id> <level> met|failed` line. A score
challenge re-judges from its `score: you (...) n of m pts` summary.
