# P13-14b Levels follow-up: READ_LEGEND, READ_NORMAL, SHOOTER closeout

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at `d8d6c30` (P13-14 merged) plus this task's changes. **v1** = d8d6c30 +
`READ_LEGEND` / `READ_NORMAL` (the start rows) + the `--ratingtest` guard. **v2** = v1 + SHOOTER `closeout` 1.0
(the committed state). Godot 4.3 stable, Linux, headless, `--fixed-fps 60 --quit-after 400000`. Each game ran in its
own `git archive` copy with its own `XDG_DATA_HOME`, at most 2 Godot processes at once.

**Short version.** I ran **830 games** plus 18 seeded comparison runs in about 4.3 hours. After the first hour the
machine was quiet (load about 2), so a game took about 40 s. The container restarted twice during the first queue. The
queue skips finished logs, so I resumed it and lost no results. 0 `SCRIPT ERROR`s, every game reached `FINAL` with
exit 0, and 0 shot-clock violations.

Committed (each one is a proposal for the owner at check 2):
1. `difficulty.gd` **`READ_LEGEND`**: LEGEND's read-brain row, used in place of `READ_HARD`, at half of READ_HARD's
   step. LEGEND went from 52.9% to **61.9%** (160 games, SE 3.8). The target is 67.
2. `difficulty.gd` **`READ_NORMAL`**: Normal's read-brain row, on top of `LEVELS` Normal: shot x0.98, poke_on_time x0.92,
   help_side x0.9. Normal went from 46.2% to **36.2%** (160 games, SE 3.8). The target is 35.
3. `styles.gd` SHOOTER **`closeout` 1.1 -> 1.0**. He went from 58.0% to **48.0%** (100 games each). ALL-AROUND plays
   54.3%. 38.5% of his shots come from beyond the arc.
4. `ratings.gd` `--ratingtest` guard: each LEGEND key must sit between plain Hard and READ_HARD, and each Normal key
   may only move Normal further its own way, never past Easy.

Not touched: `READ_HARD` (Hard played 46.7% on 60 more games, 47.4% pooled over 232 games), `READ_EASY` (22.0% on 100
games), `LEVELS`, `LEGEND_BONUS`. The legacy brain is byte for byte d8d6c30. The seeded `--ai-legacy both` runs are
identical on every level (section 4).

## 1. Levels against the stand-in human (`--ai-legacy 0`)

Setup (the P13-14 method): `--autoplay --no-countdown --court gym --difficulty <lv> --ai-legacy 0` (LEGEND adds
`--stars 72`). Half the games are Kings v Bridge Runners, half the other way round. RED plays the level. The k / r
columns give RED's share with the Kings as BLUE and with the Runners as BLUE.

| Level | Target | Row | Build | Games | RED won (SE) | k / r | Shots | FG% | Length | Loser | Fouls | OOB | Int | OREB | FG BLUE / RED |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Normal, before (P13-14) | 35 | LEVELS only | fin + fin2 | 93 | 46.2% (5.2) | | | | | | | | | | |
| Normal | 35 | READ_NORMAL start | v1 | 100 | 38.0% (4.9) | 46 / 30 | 57.3 (42-87) | 54.2 | 9.6 | 16.2 | 2.5 | 1.0 | 0.7 | 26.0% | 54.1 / 52.7 |
| Normal | 35 | READ_NORMAL start | v2 | 60 | 33.3% (6.1) | 40 / 27 | 56.6 (40-75) | 54.0 | 9.4 | 16.0 | 2.6 | 1.1 | 0.8 | 27.4% | 53.6 / 53.0 |
| **Normal pooled** | 35 | **committed** | | 160 | **36.2% (3.8)** | | | | | | | | | | |
| LEGEND, before (P13-14) | 67 | READ_HARD | fin | 68 | 52.9% (6.1) | | | | | | | | | | |
| LEGEND | 67 | READ_LEGEND, half step | v1 | 100 | 62.0% (4.9) | 66 / 58 | 54.0 (29-90) | 55.9 | 9.1 | 15.6 | 2.7 | 0.9 | 0.7 | 27.2% | 51.2 / 58.4 |
| LEGEND | 67 | READ_LEGEND, half step | v2 | 60 | 61.7% (6.3) | 57 / 67 | 56.9 (38-78) | 54.4 | 9.5 | 16.0 | 2.5 | 1.1 | 0.7 | 26.5% | 50.1 / 56.9 |
| **LEGEND pooled** | 67 | **committed** | | 160 | **61.9% (3.8)** | | | | | | | | | | |
| LEGEND, scratch | 67 | READ_LEGEND, **quarter step** | v2 + gq | 100 | **68.0% (4.7)** | 64 / 72 | 56.6 (39-79) | 54.8 | 9.5 | 16.2 | 2.6 | 0.9 | 0.8 | 26.4% | 50.2 / 57.9 |
| Hard | 50 | READ_HARD (unchanged) | v2 | 60 | 46.7% (6.4) | 43 / 50 | 56.6 (42-80) | 55.6 | 9.7 | 16.3 | 2.4 | 1.0 | 0.7 | 26.9% | 53.4 / 56.1 |
| **Hard pooled** (with P13-14's 172) | 50 | | | 232 | **47.4% (3.3)** | | | | | | | | | | |
| Easy | 23 | READ_EASY (P13-14 committed) | v1 | 60 | 25.0% (5.6) | 37 / 13 | 58.2 (41-80) | 53.6 | 9.7 | 15.8 | 2.7 | 1.1 | 0.8 | 24.6% | 55.8 / 49.9 |
| Easy | 23 | READ_EASY | v2 | 40 | 17.5% (6.0) | 20 / 15 | 57.1 (32-86) | 54.8 | 9.5 | 15.8 | 2.7 | 1.4 | 0.8 | 22.9% | 56.4 / 50.7 |
| **Easy pooled** | 23 | | | 100 | **22.0% (4.1)** | | | | | | | | | | |

Lengths are mean minutes (range 5.4-13.9 over all cells). Fouls, OOB and Int are per game.

What it says:
- **Normal: on target.** It is 36.2% over 160 games, 0.3 SE from 35. Before, it was 46.2% over 93. The row's third
  of the Normal-to-Easy step on three keys took off about 10 points. Hard to Normal is now about 11 points, where
  the Phase 12 gap was 15. No second adjustment.
- **LEGEND: closer, still a little low.** The half step plays 61.9% over 160 games, 1.3 SE under 67, so it is inside
  the "adjust once if off by more than ~2 SE" rule and I left it. Before, it played 52.9% (68) with READ_HARD.
  P13-14's 22-game 68.2% at the same half step was the high end of the noise.
  - **Option for the owner:** a scratch quarter step (shot x0.99125, cross / jump react +0.00625, jump / jumper / lob
    / poke chance x0.985, poke_on_time x0.965, fake_bite x1.055, help_side x0.965) played **68.0% over 100** (SE 4.7).
    That is right on target. The two cells are 6 points apart, about 1 SE of the difference, so either row is
    defensible.
  - If the owner wants LEGEND at 67 and not about 62, take the quarter step. It passes the new guard: every key is
    between plain Hard and READ_HARD.
  - Plain Hard values (no LEGEND row at all) played 77.5% on 40 games in `phase13-quick-retune.md`, so the response
    is steep near zero.
- **Hard:** 46.7% on 60 games with the SHOOTER change. Pooled over 232 games it is 47.4% (SE 3.3), 0.8 SE under 50.
  No change, as asked.
- **Easy (the committed row, step 4):** 22.0% over 100 games (SE 4.1). With P13-14's 24 games it is 21.0% over 124.
  On target, no change. One order is lopsided: with the Kings as BLUE, RED won 30% (27 / 50 over both builds), with
  the Runners as BLUE 14%. Normal leans the same way, and that is why the method plays both orders.
- The order spread, with the Kings as BLUE minus with the Runners as BLUE: Normal +15, Easy +16, LEGEND +1, Hard -7.
  It is noise-sized (SE of the difference about 9-12) and it averages out in the pooled cells.

### Stat bands (all level cells, 580 games)

| Band (CLAUDE.md) | Measured | Result |
|---|---|---|
| 55-90 shots | 54.0-58.2 a game (min 29, max 90) | at the bottom edge, as in P13-14 (the new normal is about 55-60) |
| about 50% FG | 53.6-55.9% | about 55%, as in P13-14 |
| 7-11 min | 9.1-9.7 mean | PASS |
| loser 12-20 | 15.6-16.3 | PASS |
| 1-5 fouls | 2.4-2.7 | PASS |
| 1-2 OOB | 0.9-1.4 | PASS |
| OREB about 25% | 22.9-27.4% | PASS |
| few interceptions | 0.7-0.8 a game | PASS |
| shot clock | 0 in 830 games | PASS |

P13-14's band proposal for CLAUDE.md still stands: "about 55-60 shots at about 55%, interceptions about 0.5-1 a game".

## 2. SHOOTER (step 3)

Setup (P13-13 / P13-14): `--autoplay --style <type> --no-countdown --court gym`. BLUE (the Kings, Hard) are all 3 of
the type, against the Bridge Runners (Hard, today's types). BLUE's win share.

| Cell | SHOOTER closeout | Build | Games | BLUE won (SE) | Margin (SE) | Beyond-arc share (3s a game, FG) | Rim / mid | BLUE closeouts | RED FG |
|---|---|---|---|---|---|---|---|---|---|
| ALL-AROUND (P13-14, a5da216) | - | | 88 | 52.3% (5.3) | +1.08 | 31.6% (8.8, 37.2%) | | 13.5 | 58.7% |
| ALL-AROUND | - | v1 | 50 | 58.0% (7.0) | +1.26 (0.78) | 30.5% (8.4, 39.7%) | 64.5 / 5.0% | 14.1 | 56.1% |
| **ALL-AROUND pooled** | | | 138 | **54.3% (4.2)** | | | | | |
| SHOOTER sE (P13-14) | 1.1 | fin2 | 22 | 63.6% (10.3) | +1.32 | 40.2% | | 16.6 | 58.6% |
| SHOOTER sE | 1.1 | v1 | 100 | **58.0% (4.9)** | +1.05 (0.50) | 36.9% (10.4, 38.8%) | 53.7 / 9.5% | 17.8 | 58.8% |
| **SHOOTER sF (committed)** | **1.0** | v2 | 100 | **48.0% (5.0)** | -0.07 (0.53) | **38.5%** (10.9, 36.6%) | 52.6 / 8.9% | 12.9 | 60.4% |

What it says:
- **sE was over the 57% line.** It played 58.0% over 100 games (59.0% with P13-14's 22), so I took the first step,
  `closeout` 1.1 -> 1.0.
- **sF: 48.0% over 100 games**, 6 points under ALL-AROUND (1.0 SE of the difference) and under plan 6.2's "no type
  over 55%". So I did not take the second step (`help` / `help_side` 0.8). The defensive cost shows where it should:
  his closeouts fall from 17.8 to 12.9 a game and RED's FG rises from 58.8% to 60.4%.
- **Shot map:** 38.5% of his shots are from beyond the arc, which meets the >= 38% bar. sE's 36.9% here missed it,
  against 40.2% on P13-14's 22 games. The closeout change does not touch his offense, so the share sits at about
  37-39% either way, right at the line.
- The step is steep: about 10 points for 0.1 of `closeout` here, 1.3 -> 0.9 about 25 (P13-B3 / P13-14). If the owner
  finds him too weak, 1.05 is the midpoint.
- SHOOTER is now neutral on `closeout` (1.0) and weak on help, help_side, poke and jump (0.85 / 0.85 / 0.9 / 0.9). The
  styletest still sees a trade.

## 3. The `--ratingtest` guard

- **LEGEND:** `rs[3] >= rs[2]`, `hr[3] <= hr[2]` (LEGEND reads no worse than Hard; before, it had to equal Hard). Each
  key of READ_LEGEND, and of READ_HARD, must sit between plain Hard and the READ_HARD value: the same sign, never
  further. A key that READ_HARD lacks must stay at plain Hard. Printed as `RATINGTEST read row legend`.
- **Normal:** each READ_NORMAL key, on top of `LEVELS` Normal, only goes further the same way and never past Easy's
  read value. Printed as `RATINGTEST read row normal`. The READ_HARD check (between plain Hard and Normal) now compares
  against Normal's read value.
- **Negative checks** (scratch copies):
  - READ_LEGEND help_side 0.80 (past READ_HARD's 0.86): FAILED.
  - READ_NORMAL help_side 1.5 (stronger than LEVELS): FAILED.
  - READ_NORMAL help_side 0.5 (0.375, past Easy's 0.44): FAILED.
  - The committed rows: OK.

## 4. Checks on the committed code (v2)

| Check | Result |
|---|---|
| Import | exit 0, no errors |
| `--readtest` | READTEST OK |
| `--styletest` | STYLETEST OK |
| `--ratingtest` | RATINGTEST OK. The rows: hard x0.965 / +0.025 / x0.94 / poke_on_time x0.86 / fake_bite x1.22 / help_side x0.86 (unchanged); legend x0.9825 / +0.0125 / x0.97 / x0.93 / x1.11 / x0.93; normal shot x0.921, poke_on_time x0.690, help_side x0.675; easy x0.805 / 0.495 / 0.440 (unchanged) |
| `--twisttest` | TWISTTEST OK |
| `--humantest --no-countdown` (Hard) | FINAL 14-21, 7:44, 52 shots / 33 makes, 4 interceptions, 0 fouls, `HUMANTEST steals timed 15/17`, blocks timed 0/2, 0 script errors, exit 0 |
| `--ai-legacy both`, seeded, against d8d6c30 | **identical** whole output. v1: Normal, LEGEND and Easy (seed 11), Hard (seed 4242, the Runners as BLUE). v2: Hard (seed 11, 21-18, 9:30), Normal (seed 4242, the Runners as BLUE, 21-20, 9:26), LEGEND (seed 11, 20-21, 11:00). The Hard and Normal games are the same as P13-14's. On the read brain (`--ai-legacy 0`) the same seed differs on Normal and LEGEND, so the new rows are live |

The seeded runs used a scratch `HOOPS_SEED` read in `main.gd`, in both project copies only. It was never committed,
and the copies were deleted afterwards.

## 5. Proposals and open items for the lead / owner

1. **LEGEND row: half step (committed, 61.9%) or quarter step (scratch, 68.0%).** The numbers are in section 1. It is
   a one-row swap in `READ_LEGEND`.
2. SHOOTER `closeout` 1.0 plays 48.0% against ALL-AROUND's 54.3%. If he should sit nearer ALL-AROUND, try `closeout`
   1.05.
3. Still not run: the symmetric CPU-vs-CPU measure (plan 6.2 measure 1). Every cell is under 200 games: the best are
   Hard 232, Normal and LEGEND 160, Easy 100-124, SHOOTER 100.
4. P13-15's ramp and era cells and P13-16's challenge cells ran before the LEGEND / Normal rows. The rows act only on
   Normal and LEGEND for team 1 on the read brain, so any trip, era or challenge cell played on Normal or LEGEND
   should be rerun.
