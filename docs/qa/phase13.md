# P13-20: final Phase 13 QA (the CPU brain)

- **Build tested:** `06c1fcd` (branch `ccr-f5c087b2-3ojk5f` head: all of Phase 13 with the owner's check 2 numbers:
  `READ_LEGEND` the quarter step, `READ_HARD` / `READ_LEGEND` off in Legends games, Firewall `min` 5, the Present
  `challenge_avg` 74, `READ_NORMAL`, SHOOTER `closeout` 1.0, P13-B5 and P13-B6 fixed). Godot 4.3 stable, Linux. Version
  1.0.0.
- **Isolation:** two project copies from `git archive HEAD`, each imported once. Every run had its own fresh
  `XDG_DATA_HOME`. At most 2 Godot processes at once, from a queue that skips finished logs. The machine was quiet
  (load about 2). Nothing in `scripts/` changed. The copies and data folders were deleted at the end.
- **Import:** exit 0 on both copies, no script errors or warnings.
- **Runs:** **736 games** (20 Hard bands, 200 levels, 434 Legends challenges and finales, 80 ramp, 2 humantests), plus
  the self tests, the trip and legends drivers, `--anim-test` and 2 xvfb runs. That was about 3.7 hours of wall time on
  2 processes. Every game reached `FINAL` and exited 0. There were **0 `SCRIPT ERROR` lines** and **0 shot-clock
  violations**. Every game had exactly one side switch, except one early broken hold (Zigzag Normal, 0-6). The longest
  game was 47,221 frames (13:07 game time), well under `--quit-after`. No player or ball got stuck. The only `ERROR`
  line is the xvfb audio driver (`ERR_CANT_OPEN`, no sound card).
- SE is sqrt(p(1-p)/n). A gap marked "k SE" uses the SE of the difference when both sides were measured.

**Verdict: release-ready, with three WATCH items for the owner.**
- Both levels the owner retuned at check 2 land on their numbers: LEGEND 71.0% and Normal 36.0%.
- Legends Hard on plain Hard is back on its Phase 12 baseline: challenges 42.0% against 40.3%.
- The ramp's upper bound no longer runs high.
- The WATCH items are: the trip's late-stage lower bound now runs high (79% RED, +1.9 SE), Chapter 3 Hard sits 12
  points over its baseline, and Freight Hard plays 83%.
- No new bugs.

## 1. Self tests and drivers

| Test | Result |
|---|---|
| `--ratingtest` | RATINGTEST OK, including "level keys: ok" and the read row guards |
| `--readtest` | READTEST OK |
| `--styletest` | STYLETEST OK. 47 crew players (SHOOTER 9, POST 9, SLASHER 8, LOCKDOWN 5, PLAYMAKER 4, ALL-AROUND 4, 8 boss playstyles 1 each). 24 legends (SLASHER 9, SHOOTER 5, LOCKDOWN 4, POST 3, PLAYMAKER 2, ALL-AROUND 1). Then READTEST OK |
| `--legendtest` | LEGENDTEST OK. Progress OK, era teams grandfathers, fathers, present, new_generation OK |
| `--trip-test --target 3 --difficulty hard` | **TRIP END**, complete, record 24-16, 41 games, 149 screens, results checked 41, 1 replay. Exit 0 (233 s) |
| `--legends-test --stars 24 --target 3 --difficulty hard` | **LEGENDS END**, Kings, 40 games (goal tests 8, retries 8), 98 screens. Every chapter 21/21: grand, fathers, present, next. Exit 0 |
| `--anim-test` (full, one process) | **ANIM OK**, exit 0, 238 s, RSS about 0.43 GB when sampled at 3:34. 352 v2 sheets, 0 v1. Extras hook (6 sheets), fadeaway, stepback, eurostep, cradle, combo, combo_l. The only warnings are the self test's planted ones (`bad_v2`, `test_badx`, `test_nox`, `test_rgba`, `test_gray`). P13-B5 is fixed: the whole set fits in memory |
| `--humantest` (Hard) | FINAL 21-15, 6:54, 43 shots, 4 interceptions, 7 fouls. `HUMANTEST steals timed 9/13`, blocks timed 1/4, `ball_calls` 10. Exit 0 |
| `--humantest --difficulty normal`, the Runners as BLUE | FINAL 21-13, 6:47, `steals timed 9/12`, `ball_calls` 16. Exit 0 |
| xvfb `--humantest --ballcall-shots` | 3 frames, exit 0. Look below |
| xvfb `--shots` | 3 frames, exit 0. Look below |

**Screens.** The frames are in `docs/qa/shots/phase13/p13-20_ballcall_1..3.png` and `p13-20_hud_1800.png`, all at
1280 x 720.
- In frames 1 and 3 the caller is at the far sideline, so the BALL! bubble sits beside him over the crowd, with the
  tail on his head. In frame 2 the bubble sits over him.
- The bubble is in the team color, readable, and clear of SHOOT / PASS and the score bar. That is P13-B6's fix, as
  designed.
- The HUD (score bar, shot clock, pause button, STEAL / SWITCH, the joystick) is readable and on screen. Nothing
  covers the play.

## 2. Stat bands: 20 Hard `--autoplay` games, gym, 10 in each team order

| Cell | Games | Shots | FG% | Length (min) | Loser | Fouls | OOB | OREB | Interceptions | Shot clock |
|---|---|---|---|---|---|---|---|---|---|---|
| Kings BLUE | 10 | 53.2 (37-66) | 57.7 | 9.4 (7-12) | 16.1 (10-20) | 2.6 (0-7) | 0.7 (0-2) | 29.6% | 0.4 (0-1) | 0 |
| Runners BLUE | 10 | 49.5 (42-62) | 59.2 | 8.7 (7-10) | 15.8 (13-20) | 2.8 (1-7) | 0.5 (0-2) | 25.6% | 0.2 (0-1) | 0 |
| **All 20 Hard** | 20 | **51.4** (37-66) | **58.4** | **9.0** | **15.9** | **2.7** | **0.6** | **27.7%** | **0.3** | **0** |
| Every Quick Game here (Hard 20 + LEGEND 100 + Normal 100) | 220 | **55.3** (34-77) | **55.0** | 9.3 (6-13) | 15.9 (7-20) | 2.7 (0-7) | 1.0 (0-4) | 26.5% | **0.8** (0-4) | 0 |
| Ramp games (section 5) | 80 | 55.6 (41-87) | 55.4 | 9.3 (7-13) | 16.4 (9-20) | 2.7 (0-7) | 0.9 (0-5) | 26.9% | 0.8 (0-4) | 0 |

Team balance on Hard: the Kings won 12 of 20 (6 as BLUE, 6 as RED); BLUE won 10 of 20. No lean.

| Band (CLAUDE.md, Phase 13) | 20 Hard | 220 Quick | Result |
|---|---|---|---|
| 55-60 shots | 51.4 | 55.3 | **PASS** on 220. The 20 Hard games sit 4 under, which is in the noise of 20 games (range 37-66) |
| about 55% FG | 58.4% | 55.0% | **PASS** |
| 7-11 min | 9.0 | 9.3 | **PASS** |
| loser usually 12-20 | 15.9 | 15.9 | **PASS** |
| 1-5 fouls | 2.7 | 2.7 | **PASS** |
| 1-2 OOB | 0.6 | 1.0 | **PASS** on 220 (the Hard 20 run low) |
| OREB about 25% | 27.7% | 26.5% | **PASS** |
| about 0.5-1 interceptions | 0.3 | 0.8 | **PASS** on 220. The Hard 20 run under it |
| one side switch | 20 / 20 | 220 / 220 | **PASS** |
| few shot-clock violations | 0 | 0 | **PASS** |

## 3. Levels against the stand-in human

Setup: `--autoplay --no-countdown --court gym --ai-legacy 0 --difficulty legend --stars 72` or `--difficulty normal`.
Half the games are Kings v Runners, half the other way round. The table gives RED's share.

| Level | Target (VISION check 2) | Games | RED won (SE) | Kings BLUE / Runners BLUE | Reference (phase13-levels-b.md) | Off | Result |
|---|---|---|---|---|---|---|---|
| LEGEND (quarter step `READ_LEGEND`) | about 67 | 100 | **71.0%** (4.5) | 80 / 62 | 68.0% (100, SE 4.7) | +0.5 SE (+0.9 SE vs 67) | **PASS** |
| Normal (`READ_NORMAL`) | about 35 | 100 | **36.0%** (4.8) | 42 / 30 | 36.2% (160, SE 3.8) | -0.0 SE | **PASS** |

Pooled with levels-b, LEGEND is **69.5%** over 200 games and Normal **36.2%** over 260.

The order spread is +18 on LEGEND and +12 on Normal, with the Kings as BLUE minus the Runners as BLUE. That is the
same lean levels-b saw on Normal and Easy (SE of the difference about 9). It averages out in the pooled cells.

Per-game stats for LEGEND: 55.1 shots, 54.8%, 9.3 min, loser 15.7, fouls 2.5, OOB 1.1, interceptions 0.8. For Normal:
56.3, 54.5%, 9.5, 16.1, 2.9, 1.0, 0.8.

## 4. Legends challenges on the final build (plain Hard in Legends)

The P13-16 method: `--autoplay --challenge <id> --difficulty hard|normal --expected-roster --no-countdown`. BLUE is the
expected end-of-trip crew (ud_deuce YOU, ud_jojo, ud_tank). Hard was played on all 24 challenges and the 4 finales, at
12 games a cell. The 7 cells (the 6 Present challenges and Firewall) got 13 games, on both Normal and Hard. That is 434
games.
- Health: 434 / 434 games reached `FINAL` with a `CHALLENGE` line.
- Per game: 35.1 shots, 53.8% FG, 0.3 interceptions. Game time was 5.5 min for a challenge and 8.5 min for a finale.

### Pooled

| | Now (SE, n) | Phase 12 baseline | Off | P13-16 at a5da216 with `READ_HARD` | P13-16 scratch without it | Result |
|---|---|---|---|---|---|---|
| **Hard, all 24 challenges** | **42.0%** (2.9, 295) | 40.3 | +0.6 SE | 49.0 | 43.1 | **PASS**: the owner's change did what it was meant to |
| Hard, Chapter 1 | 41.7% (5.8, 72) | 47.1 | -0.9 SE | 53.8 | 41.7 | PASS |
| Hard, Chapter 2 | 45.8% (5.9, 72) | 40.8 | +0.8 SE | 57.7 | 55.6 | PASS (P13-16's +17 is gone) |
| Hard, Chapter 3 | **52.6%** (5.7, 78) | 40.0 | **+2.2 SE** | 50.0 | 47.2 (at 72) | **WATCH** |
| Hard, Chapter 4 | 27.4% (5.2, 73) | 33.3 | -1.1 SE | 34.6 | 27.8 | PASS |
| **Hard, 4 finales** | **45.8%** (7.2, 48) | 37 (mean) | +1.2 SE | 55.8 | 41.7 | PASS |
| **Normal, Chapter 3** (`challenge_avg` 74) | **50.0%** (5.7, 78) | 50.0 | 0 | 58.2 (at 72) | P13-16 at 74: 50.0 | **PASS**, on target |

Hard rounds 0-5 alone (6 games in every cell, as asked) read 45.1% (144). By chapter that is 50.0 / 52.8 / 52.8 /
25.0. Rounds 6-11 brought it to 42.0%.

### Per cell, BLUE met (Phase 12 baseline in brackets; Δ = more than about 2 cell SE off)

| Challenge (goal) | Hard now | Normal now | P12 base N / H |
|---|---|---|---|
| Steeple (hold < 7) | 4/12 = 33 **Δ-** | | 65 / 65 |
| Gate (race 11 before 10) | 4/12 = 33 | | 40 / 40 |
| Set Shot (fire) | 5/12 = 42 | | 60 / 40 |
| Boxcar (stop x2) | 7/12 = 58 | | 65 / 45 |
| Velvet (hold < 6) | 7/12 = 58 | | 55 / 70 |
| Quarterback (comeback 0-2) | 3/12 = 25 | | 52.5 / 35 |
| Finale grand | 6/12 = 50 | | 60 / 62.5 |
| Rooftop (stop x2) | 5/12 = 42 | | 55 / 40 |
| Ankles (race) | 7/12 = 58 | | 60 / 35 |
| Midrange (fire) | 5/12 = 42 | | 75 / 55 |
| Freight (hold < 7) | **10/12 = 83 Δ+** | | 65 / 30 |
| Eyes Closed (comeback 0-1) | 5/12 = 42 | | 75 / 60 |
| Lockbox (score 6; about 17% or less) | 1/12 = 8 | | 0-17 |
| Finale fathers | 9/12 = 75 | | 70 / 35 |
| Deep End (fire) | 9/13 = 69 | 9/13 = 69 | 57.5 / 50 |
| Toolbox (comeback 0-1) | 7/13 = 54 | 4/13 = 31 | 77.5 / 35 |
| Stretch (race) | **11/13 = 85 Δ+** | 10/13 = 77 | 60 / 47.5 |
| Switch (score 5; about 15%) | 3/13 = 23 | 2/13 = 15 | 15 / 15 |
| Skylight (stop x2) | 4/13 = 31 | 8/13 = 62 | 37.5 / 37.5 |
| Zigzag (hold < 6) | 7/13 = 54 | 6/13 = 46 | 52.5 / 55 |
| Finale present | 5/12 = 42 | | 53 / 33 |
| Overclock (race) | 5/12 = 42 | | 60 / 23 |
| Long Shadow (comeback 0-1) | 3/12 = 25 | | 30 / 30 |
| Glitch (stop x2) | 2/12 = 17 | | 37 / 30 |
| Updraft (hold < 6) | 4/12 = 33 | | 60 / 53 |
| Halfcourt (fire, cool 3) | 4/12 = 33 | | 73 / 40 |
| Firewall (score **5**; about 14%) | 2/13 = 15 | 0/13 = 0 | 10 / 23 |
| Finale next | 2/12 = 17 | | 45 / 30 |

- Every challenge but Firewall Normal was met at least once on the levels played. Every goal type was both met and
  failed.
- Three Hard cells are more than 2 cell SE off: Steeple (-2.3), Freight (+3.9) and Stretch (+2.8). With 25 Hard cells
  of 12-13 games, one or two that far off happen by chance.
- **Freight Hard is not chance:** it read 77% (P13-16, with `READ_HARD`), 67% (without it) and 83% now, against a 30%
  baseline. It is the one cell that is high in every measurement.

### The "hardest on purpose" three

| Challenge | Target | Hard | Normal | Pooled | Result |
|---|---|---|---|---|---|
| Lockbox (`min` 6) | about 17% or less | 1/12 | | 8% | **PASS** |
| Switch (`min` 5) | about 15% | 3/13 | 2/13 | **19.2%** (5/26, SE 7.7) | **PASS** |
| Firewall (`min` 5, check 2) | about 14% | 2/13 | 0/13 | **7.7%** (2/26, SE 5.2) | **PASS** (-1.2 SE; still the chapter's hardest) |

On Firewall, "you" (ud_deuce) scored 2.2-2.3 points a game. Re-judged on the same games, `min` 4 gives the same 2/26.
Every game the crew won with you under 5 points also had you under 4. So on this build the goal fails on the crew's
win (9 of 26) and on your low scoring alike. `min` is no longer the lever that decides it.

## 5. The ramp (boss games, stand-in human, `--ai-legacy 0`)

The P13-15 commands: `--autoplay --city <id> --cgame 3 --no-countdown --ai-legacy 0`, with `--expected-roster
--difficulty normal` for the lower bound and `--best-roster --difficulty hard` for the upper. The table gives RED's
share.

| Bound | Games | Now (SE) | Stages 1-4 | Stages 5-8 | P13-15 stand-in (a5da216) | Phase 12 baseline (P13-02) | Result |
|---|---|---|---|---|---|---|---|
| Lower, expected, Normal | 48 (6 a city) | **56.2%** (7.2) | 33.3% (8/24) | **79.2%** (19/24, SE 8.3) | 37.5% (32); 25 / 50 | 40.6% (32); 31 / 50 | **WATCH**: +1.4 SE overall, the late stages +1.9 SE vs the baseline |
| Upper, best, Hard | 32 (4 a city) | **46.9%** (8.8) | 50.0% (8/16) | **43.8%** (7/16, SE 12.4) | 62.5% (32); 56 / 69 | 50.0% (32); 56 / 44 | **PASS**: the late upper bound no longer runs high (68.8% -> 43.8%) |

RED wins per city:
- Lower bound (of 6): hometown 2, chicago 1, memphis 2, new_orleans 3, denver 5, seattle 4, los_angeles 5,
  new_york 5.
- Upper bound (of 4): hometown 2, chicago 3, memphis 1, new_orleans 2, denver 3, seattle 0, los_angeles 1,
  new_york 3.

The rosters are the baseline's, line for line. The New York final is ud_deuce / ud_jojo / ud_tank at avg 70.5 against
ny_f1, ny_f2 and ny_boss at avg 89.5.

What it says:
- **The upper bound came down.** P13-15's watch item, a late upper bound of 68.8%, is gone. It is at the baseline now,
  because `READ_HARD` / `READ_LEGEND` and the rest of check 2 are in.
- **The lower bound went the other way.** I first had 16 games, then added 32 more to be sure. The early stages are
  on the baseline: 33 against 31. But Denver to New York lose 79% for the weakest crew a trip can field on Normal,
  against 50% in Phase 12.
  - This is odd, because `READ_NORMAL` made Quick Game Normal easier (46 -> 36).
  - It is 1.9 SE, so it can still be partly noise. The early / late split is the same shape as P13-15's (25 / 50).
- If the owner wants it confirmed, the next step is 8 games a city on stages 5-8 (32 games).
  - Measured levers: `Cities.STAGE_AVG` 6-8 (68 / 73 / 78) down 2 each.
  - That also lowers the upper bound, which is on target now, so I don't propose it yet.

## 6. Pass / fail summary

| Check | Result |
|---|---|
| Import, no script errors | PASS |
| Self tests (rating, read, style, legend, anim full) | PASS |
| `--trip-test` hard, `--legends-test` hard | PASS (TRIP END, LEGENDS END 4 x 21/21) |
| Humantests (2 headless, 1 xvfb ball call) | PASS |
| Screens (HUD, ball call bubble, buttons) | PASS |
| Stat bands (220 Quick Game games) | PASS. The 20 Hard games are a little under on shots, OOB and interceptions, which is noise-sized |
| Games end, no stuck players or ball, 0 shot clock | PASS (736 / 736) |
| LEGEND about 67 | PASS (71.0, SE 4.5) |
| Normal about 35 | PASS (36.0, SE 4.8) |
| Legends Hard on plain Hard back near Phase 12 | PASS (42.0 vs 40.3); Chapter 3 Hard WATCH (+2.2 SE) |
| Present Normal at `challenge_avg` 74 about 50 | PASS (50.0) |
| Firewall `min` 5 about 14% | PASS (7.7%, -1.2 SE) |
| Ramp upper bound within 1 SE | PASS (46.9 vs 50.0) |
| Ramp lower bound within 1 SE | **WATCH** (+1.4 SE; stages 5-8 +1.9 SE) |

## 7. Known issues (for the phase summary)

1. **Trip lower bound, late stages (WATCH):** the expected crew on Normal loses 79% of the Denver to New York boss
   games (24 games), against 50% in Phase 12. The early stages are on the baseline. Confirm on 32 more games before
   touching `STAGE_AVG`.
2. **Chapter 3 on Hard (WATCH):** 52.6% against the Phase 12 baseline of 40.0%. That is now no harder than its Normal
   (50.0%). Stretch Hard is 85% and Deep End 69%. A per-chapter `challenge_avg` step moves Normal too, and Normal is on
   target.
3. **Freight Hard (WATCH):** 83% (10/12), high in all three Phase 13 measurements, against a 30% baseline. The P13-16
   lever is Freight's `limit` 7 -> 6, which hits Normal too. Freight Normal was not measured on this build.
4. **Firewall Normal:** 0 of 13 met, because "you" scores about 2 points a game. With Hard it pools to 7.7%, within
   1.2 SE of 14%. If it should feel winnable on Normal, look at "you" touches rather than `min` (`min` 4 met the same 0).
5. Interceptions are rare: 0.8 a game in Quick Game and 0.3 in challenges (Phase 12: about 3). They are inside the new
   band, so no action. This is already in CLAUDE.md.
6. Old minor items still open on the board: P13-B1 and P13-B2 (test output only).

## 8. Questions for the owner (proposed, not applied)

- Confirm the trip's late lower bound with 32 more games? Or take `STAGE_AVG` 6-8 down 2 now?
- Chapter 3 Hard plays about as easy as its Normal. Accept it, or tune Hard only? Hard-only would need a code change,
  not a data number.
- Freight `limit` 7 -> 6 (Hard 83%)?

## How to rerun

```
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --no-countdown --court gym \
    --difficulty legend --stars 72 --ai-legacy 0 [--quick-teams bridge_runners,cornfield_kings]
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --no-countdown \
    --challenge <lg_id | fin:<chapter>> --difficulty hard|normal --expected-roster
godot --headless --path <copy> --fixed-fps 60 --quit-after 400000 -- --autoplay --no-countdown --city <id> --cgame 3 \
    --expected-roster --difficulty normal --ai-legacy 0      # or --best-roster --difficulty hard
```
