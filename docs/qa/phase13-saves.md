# P13-17: saves and regression (every test driver, Phase 12 saves, `--ai-legacy both` byte for byte)

- **Build tested:** `d58f5b2` ("Owner check 2: quarter-step LEGEND row, Hard rows off in Legends, Firewall min 5,
  Present challenge_avg 74"), branch `ccr-f5c087b2-3ojk5f`. Godot 4.3 stable, Linux, headless unless noted.
- **Phase 12 tip:** `b6e087f` ("BOARD: P12-31 done, P12-32 published"). Its `scripts/` and `project.godot` are the same
  as every commit up to `f74d68e`; the first Phase 13 script change is `16bae09` (P13-03).
- **Isolation:** two `git archive` copies (`HEAD` and `b6e087f`) in my scratch folder, each with its own
  `config/name` ("RTH QA P1317 new" / "... p12"), imported once (both exit 0, no errors or warnings). Each run was a
  fresh copy of one of them with its own new `XDG_DATA_HOME`, and the copy was deleted after the run. I ran at most 2
  Godot processes at once. No file in `scripts/` changed in the worktree.
- **Scratch-only changes, in the copies only, never committed:** a `HOOPS_SEED` env read in `main.gd` `_ready()`,
  right after the How to Play seed (sets `rng.seed` and `seed()`), for the seeded runs only. In one copy I also
  disabled the Legends guard in `difficulty.gd` (`if false and ...`) to show that the guard is live (section 3).
- **Result: PASS.** Every driver ended clean, I found 0 `SCRIPT ERROR` lines in 120+ runs, the Phase 12 saves load
  with nothing lost, and `--ai-legacy both` matches the Phase 12 tip on all four levels. One bug is filed:
  **P13-B5**, a test tool only. `--anim-test` holds every painted page in memory. Run on all 352 sheets, it reached
  12.5 GB and the container's memory limit killed it twice. In 4 sheet groups it passes (section 2).

## 1. Trip tests (`--headless --fixed-fps 60 --quit-after 2000000 -- --trip-test --target 3 ...`)

| Flags | Result line | Games | Screens | Record | Stars at the end | Drafts | Replay at another level | Exit |
|---|---|---|---|---|---|---|---|---|
| `--difficulty easy` | TRIP END, complete | 39 | 144 | 24-14 | paid 24/24, every game >= 1, total 26 (the replay's 3) | `ht_boss` | memphis:1 at HARD, won, trip unchanged | 0 |
| `--difficulty normal` | TRIP END, complete | 38 | 146 | 24-13 | 24/24, >= 2, total 49 | `ht_boss` | memphis:1 at HARD, won | 0 |
| `--difficulty hard` | TRIP END, complete | 41 | 148 | 24-16 | 24/24, 3 each, 72 | `ht_boss` (4 slots) | memphis:1 at EASY, won | 0 |
| `--difficulty legend --stars 72` | TRIP END, complete | 56 | 180 | 24-31 | 24/24, 3 each, 72 | `ht_boss` (4 slots) | memphis:1 at EASY, lost | 0 |
| `--trip-stop-after chicago` | TRIP STOP after chicago, saved: memphis game 1, map | 10 | | 6-4 | | | | 0 |
| then `--trip-resume` (same user dir) | "TRIP resume \| city memphis game 1 phase map ... record 6-4", TRIP END, complete | 36 | 128 | 24-21 | 24/24, >= 2, 49 | `ht_boss` | memphis:1 at HARD, won | 0 |
| `--legends-unlock-all --stars 48` (normal) | TRIP END, complete | 42 | 158 | 24-17 | 24/24, >= 2 | `lg_overclock`, `lg_deep_end`, `lg_rooftop`, `lg_steeple` | memphis:1 at HARD, won | 0 |

- The four-era run printed: "TRIP legend eras at the end | rows offered grand, fathers, present, next | drafted next,
  present, fathers, grand (wanted the same) | one legend tried grand, next | legend + boss". Every legend draft's
  hint said "<NAME> joins at these stats. ONLY ONE LEGEND CAN START.". The lineup refused Overclock while Steeple
  started.
- Every run visited the LOCKER and came back ("locker ok"). Each also drafted through the OPEN SLOT card and played
  one replay ("trip unchanged | saved ok"). These are CPU vs CPU games to 3, so the records are noise.

## 2. The other drivers and self tests

| Command (after `--`) | Result line | Exit | PASS/FAIL |
|---|---|---|---|
| `--triptest-data` | TRIPDATA OK | 0 | PASS |
| `--triptest-data --load` (second process, same user dir) | TRIPDATA OK, "round trip across a restart: same state" | 0 | PASS |
| `--backtest` | BACKTEST OK (Chapters 1-4 steps and the LEGENDS COMPLETE banner) | 0 | PASS |
| `--backtest --stars 72` | BACKTEST OK | 0 | PASS |
| `--titletest` (`--quit-after 20000`) | TITLE TEST DONE, "settings.cfg put back as it was: true" | 0 | PASS |
| `--titletest --legends-unlock-all --stars 72` | TITLE TEST DONE; "era order: 4 era teams grandfathers, fathers, present, new_generation, courts era_grand, era_fathers, era_present, era_next (want the same)"; settings put back | 0 | PASS |
| `--startest` | STARTEST OK | 0 | PASS |
| `--cosmetictest` | COSMETICTEST OK | 0 | PASS |
| `--legendtest` | LEGENDTEST OK ("era teams grandfathers, fathers, present, new_generation: OK") | 0 | PASS |
| `--viewtest` | VIEWTEST OK | 0 | PASS |
| `--twisttest` | TWISTTEST OK | 0 | PASS |
| `--ratingtest` | RATINGTEST OK | 0 | PASS |
| `--readtest` | READTEST OK | 0 | PASS |
| `--styletest` | STYLETEST OK (it runs the read self test too: READTEST OK) | 0 | PASS |
| `--anim-test` (all sheets) | **killed by the memory limit** at `ud_tank_j1` (about 340 of 352 sheets, RSS 12.5 GB), twice; no ANIM line | 137 | see P13-B5 |
| `--anim-test --anim-sheet <group>`, 4 groups of 99 / 71 / 82 / 100 sheets (all 352) | ANIM OK each (sheets.gd self test, the extra section and every extra page in each) | 0 | PASS |
| `--anim-test --anim-sheet ud_deuce --anim-fake-v2` | ANIM OK (the fake extra and the broken sheets fail as they should) | 0 | PASS |
| `--legends-test --stars 24 --target 3 --difficulty normal` | LEGENDS END, 20 games, 49 screens, grand 14/21, fathers 14/21; Fathers "met by tokens" (14), Present "tokens 28 -> not met" (as designed); complete false (as designed) | 0 | PASS |
| `--legends-test --stars 24 --target 3 --difficulty hard` | LEGENDS END, 40 games, 98 screens, 21/21 in all four chapters; "next is the last chapter"; "LEGENDS complete true, ending after the last finale 1, from the Hall 1, timeline true" | 0 | PASS |
| `--legends-test --stars 72 --target 3 --legends-test-four` | LEGENDS END, 40 games, 89 screens, 14/21 each; the stand-ins `lg_zz_next_1..6`; "next is the last chapter"; complete true | 0 | PASS |
| `--shots` (xvfb, 1280x720) | 3 game shots: HUD, pause button and touch buttons clear of the play | 0 | PASS |

`--anim-test`: `scripts/anim_test.gd`, `scripts/sheets.gd` and `assets/players2/` have not changed since `b6e087f`.
P12-30 ran the same test in one piece (253 s), so the memory need is old. What changed is this container's memory
limit, not the build. Cause: `_painted` (every page painted in every palette as an RGBA image, about 3.9 MB per page)
and `_images` are filled for each sheet and never emptied until the end. Filed as P13-B5.

## 3. Hard in Legends games plays plain Hard (owner check 2)

- **Probe** (a scratch `-s` script, HEAD copy): `Difficulty.read_level_value()` for the 13 READ_HARD keys, with
  `Flow.match` empty and with `{"mode": "legends"}`. On HARD and LEGEND, outside Legends 13 of 13 keys take the read
  row (e.g. Hard `shot_quality_min` 0.965, LEGEND `poke_on_time` 0.965). Inside Legends, 0 of 13 differ from the plain
  Hard value (1.000). Easy and Normal are the same inside and outside Legends. **PROBE OK.**
- **Played games** (HEAD, `--autoplay --no-countdown --challenge ...`, read brain). Each is one game, so the results
  are not a rate:

| Run | Result | Length |
|---|---|---|
| `--challenge steeple --difficulty hard`, HOOPS_SEED 11 | CHALLENGE lg_steeple hard failed 7-13, "STEEPLE SCORED 7" | 7:06 |
| the same seed in a copy with the Legends guard turned off (so READ_HARD applies) | failed 10-15, LOST | 7:38 |
| `--challenge lg_overclock --difficulty hard` | failed 5-10, "OVERCLOCK'S CREW GOT 10" | 3:44 |
| `--challenge fin:next --difficulty hard` | failed 15-21, finale | 9:00 |
| `--challenge lg_firewall --difficulty legend --stars 72` | failed 8-11, "you (ud_jojo) 2 of 8 pts (min 5)": the owner's `min` 5 is live | 3:55 |

  With the same seed, the guard-off copy plays a different game, so the guard is live in played games. All 5 exit 0
  with 0 script errors.

## 4. Phase 12 saves in the Phase 13 build

**The Phase 12 files.** I rebuilt them with P12-27's method: `make_fixtures_v6_p12.gd` in the `b6e087f` copy, from
P12-01's story F files, ending "FIXTURE DONE". All five came out **byte for byte the same** as the committed
`docs/qa/fixtures/*_p12.*`:
`legends_v1_ch4_mid_p12.json`, `legends_v1_ch4_done_p12.json`, `trip_v2_next_p12.json`, `trip_v2_next_you_p12.json`,
`settings_v2_72_next_p12.cfg`. These files use the owner's real file names.

| Check (scratch `-s` scripts from `docs/qa/fixtures/`, real file names) | Build | Result |
|---|---|---|
| `check_fixtures_v6_p12.gd`, fresh Phase 12 files | Phase 13 | **P12CHECK OK**, 31 ok, 0 FAIL (Chapter 4 gate over 6 settings/legends pairs, each file loads as saved and loading writes nothing, LEGENDS COMPLETE through two save/load rounds, NEW TRIP keeps legends.json byte for byte) |
| the same, committed fixtures | Phase 13 | P12CHECK OK, 31 / 0 |
| the same, fresh files (reference) | Phase 12 | P12CHECK OK, 31 / 0 |
| `check_fixtures_v5.gd` (P12-01's Phase 11 fixtures) | Phase 13 | CHECK OK |

**What each build sees** (`probe_p12.gd`, with `legends.json`, `trip.json` and `settings.cfg` as the owner's names).
The Phase 13 output matches the Phase 12 output **line for line** in every case:

| Files | Phase 12 build = Phase 13 build |
|---|---|
| mid (`legends_v1_ch4_mid_p12`, `trip_v2_next_p12`, settings 72) | 70/84 tokens, 21 unlocked, Chapter 4 7/21; mentors Deuce `block_timing`, MAYOR `handle`, NICO `extra_pass`, JOJO `fresh_legs`; trip -> map, Chicago 1, 6 players, OVERCLOCK + LONG SHADOW drafted, OVERCLOCK starts (Deuce you), 2 open, no repair; "OVERCLOCK SITS: TANK PLAYS"; four LEGENDS rows; files unchanged after loading |
| done (`legends_v1_ch4_done_p12`, `trip_v2_next_you_p12`) | 84/84, 24 unlocked, four finales, LEGENDS COMPLETE; OVERCLOCK is YOU; files unchanged |

**Phase 13 writes, Phase 12 reads.** The Phase 13 build ran `Legends.save()` + `Trip.save()` once on each set. The
files it writes keep the same keys with only `serial` changed: version 1 and 2 as before, and no new key in either
file. Read back, the Phase 12 build's probe of these files matches its probe of the originals line for line, and so
does the Phase 13 build's. A search of the Phase 13 script changes found no new `set_value`, file write or
`ConfigFile` use, so `settings.cfg` gets nothing new either.

**NEW TRIP** (`Trip.new_trip("normal")`, the title's call) in the Phase 13 build on both Legends files: "legends.json
same bytes true", 4 open slots, 4 LEGENDS rows.

**Play-on:** `--trip-test --target 3 --trip-resume` in the Phase 13 build, with the Phase 12 files copied in under
the test names: `trip_v2_next_you_p12.json` as `trip_test.json`, `legends_v1_ch4_mid_p12.json` as
`legends_test.json`, and `settings_v2_72_next_p12.cfg` as `settings_test.cfg`. Results:
- "TRIP resume: the save's YOU is the drafted legend lg_overclock (the save's pick: allowed)".
- `PERK fresh_legs JOJO` lines appeared in play.
- TRIP END complete: 39 games, 142 screens, record 24-17, paid 24/24, total 72 stars.
- Drafts: OVERCLOCK, LONG SHADOW, then GLITCH and DEEP END.
- Exit 0, 0 script errors, and `legends_test.json` has the same md5 before and after.

## 5. Legacy brain: `--ai-legacy both` vs the Phase 12 tip (seeded)

`--headless --fixed-fps 60 --quit-after 120000 -- --autoplay --no-countdown --difficulty <lv>` with `HOOPS_SEED`. I ran
the Phase 12 copy as is and the Phase 13 copy with `--ai-legacy both`. I compared the whole output. The only line the
Phase 13 build adds is its `STYLES | ... legacy` info line. Every other line matches exactly: the FINAL, the length,
the fouls, the TEAMS and REBOUNDS lines and the whole stats dictionary.

| Seed, level | Phase 12 `b6e087f` | Phase 13 `--ai-legacy both` | Same? |
|---|---|---|---|
| 11, easy | 21-15, 6:45 | 21-15, 6:45 | **identical** |
| 11, normal | 18-21, 11:02 | 18-21, 11:02 | **identical** |
| 11, hard | 21-18, 9:30 | 21-18, 9:30 | **identical** |
| 11, legend `--stars 72` | 20-21, 11:00 | 20-21, 11:00 | **identical** |
| 4242, hard, `--quick-teams bridge_runners,cornfield_kings` | 21-15, 8:36 | 21-15, 8:36 | **identical** |
| 11, hard, read brain (no `--ai-legacy`) | | 21-18, 10:25 | differs from legacy, as it should |

The Hard and LEGEND results match P13-14b / P13-15's seeded runs (21-18 9:30, 20-21 11:00, 21-15 8:36, Easy 21-15 6:45).

## 6. General pass: 10 `--autoplay` games on Hard (Kings vs Bridge Runners, gym, read brain)

| Run | Final | Length | Shots (made) | FG% | Fouls | FT | OOB | Intercepts | Shot clock | Switches | OREB |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 21-18 | 8:33 | 53 (32) | 60% | 3 | 2/3 | 1 | 1 | 0 | 1 | 24% |
| 2 | 21-19 | 11:13 | 62 (37) | 60% | 2 | 0/1 | 3 | 2 | 0 | 1 | 32% |
| 3 | 16-21 | 9:03 | 49 (30) | 61% | 1 | 1/1 | 0 | 0 | 0 | 1 | 16% |
| 4 | 20-21 | 11:51 | 72 (31) | 43% | 5 | 4/4 | 2 | 1 | 0 | 1 | 32% |
| 5 | 15-21 | 10:32 | 52 (31) | 60% | 2 | 1/1 | 0 | 1 | 0 | 1 | 19% |
| 6 | 21-10 | 9:53 | 53 (25) | 47% | 2 | 0/0 | 1 | 1 | 0 | 1 | 25% |
| 7 | 21-11 | 8:14 | 45 (24) | 53% | 3 | 2/2 | 2 | 1 | 0 | 1 | 14% |
| 8 | 17-21 | 8:14 | 47 (29) | 62% | 3 | 2/3 | 1 | 1 | 0 | 1 | 17% |
| 9 | 19-21 | 10:28 | 65 (36) | 55% | 2 | 1/2 | 0 | 1 | 0 | 1 | 45% |
| 10 | 21-18 | 8:24 | 45 (31) | 69% | 1 | 1/1 | 1 | 1 | 0 | 1 | 29% |
| **mean (range)** | loser 16.3 (10-20), BLUE 5 of 10 | 9:38 (8:14-11:51) | 54.3 (45-72) | 57% (43-69) | 2.4 (1-5) | | 1.1 (0-3) | 1.0 (0-2) | 0 | 1 | 25% (14-45) |
| humantest 1 | 21-20 | 7:06 | 52 (35) | 67% | 3 | 2/2 | 0 | 4 | 0 | 1 | 35% |
| humantest 2 | 21-12 | 8:05 | 58 (31) | 53% | 8 | 1/3 | 0 | 2 | 0 | 1 | 19% |

`HUMANTEST steals timed 13/15 and 11/14, blocks timed 3/3 and 3/4.`

| Check (CLAUDE.md bands) | Result |
|---|---|
| Shots 55-90 a game | **edge**: 54.3, with 6 of 10 under 55. This is the same as P13-09's 200 read-brain games (54.3, `phase13-reads.md`), which proposed 50-85 for the read brain. PASS against that proposal |
| FG about 50% | **high edge**: 57%. P13-09 measured 55.7%. The read brain takes better shots on purpose |
| Length 7-11 min | PASS: 9:38 (two games at 11:13 and 11:51) |
| Loser 12-20 | PASS: 16.3 (two blowouts, 10 and 11) |
| Fouls 1-5 | PASS on autoplay, 2.4. Humantest 2 had 8 (one scripted game) |
| OOB 1-2 | PASS: 1.1 |
| Offensive rebounds about 25% | PASS: 25% |
| Few interceptions / shot-clock violations | PASS: 1.0 a game, 0 violations |
| One side switch, every game ends, nothing stuck | PASS: 1 each, 12 of 12 ended with FINAL, exit 0 |
| Team balance | 5 of 10 BLUE. 10 games can't show a lean |

No tuning is proposed: this task changed no gameplay, and the numbers match P13-09 / P13-15.

## 7. Bugs

- **P13-B5** (test tool, minor): `--anim-test` on every sheet runs out of memory on a smaller machine.
  - Steps: `godot --headless --path . -- --anim-test` in a container capped at about 12.6 GB.
  - Expected: ANIM OK.
  - Actual: the kernel's memory limit kills it at about the 340th of 352 sheets (`ud_tank_j1`, RSS 12.5 GB, exit
    137). The run prints no ANIM line.
  - Cause: `scripts/anim_test.gd` `_painted` (every page painted in every palette, an RGBA copy) and `_images` keep
    every sheet's images until the end of the run.
  - Fix idea: clear `_painted` (and `_images`) after each sheet in `_check_set()`.
  - Workaround: run `--anim-sheet` in groups. 4 groups covered all 352 sheets, ANIM OK in each.

No gameplay or save bug found.

## Commands, short form
```
# per run: a fresh copy of the HEAD (or b6e087f) archive, its own XDG_DATA_HOME
godot --headless --path . --fixed-fps 60 --quit-after 2000000 -- --trip-test --target 3 --difficulty easy|normal|hard
godot --headless --path . --fixed-fps 60 --quit-after 2000000 -- --trip-test --target 3 --difficulty legend --stars 72
godot ... -- --trip-test --target 3 --trip-stop-after chicago ; godot ... -- --trip-test --target 3 --trip-resume
godot ... -- --trip-test --target 3 --legends-unlock-all --stars 48
godot ... -- --legends-test --stars 24 --target 3 --difficulty normal|hard ; ... --legends-test --stars 72 --target 3 --legends-test-four
godot --headless --path . -- --triptest-data ; ... --triptest-data --load ; --startest --cosmetictest --legendtest
    --viewtest --twisttest --ratingtest --readtest --styletest ; --anim-test [--anim-sheet <group>] [--anim-fake-v2]
godot --headless --path . --fixed-fps 60 --quit-after 2000000 -- --backtest [--stars 72]
godot --headless --path . --fixed-fps 60 --quit-after 20000 -- --titletest [--legends-unlock-all --stars 72]
HOOPS_SEED=11 godot --headless --path . --fixed-fps 60 --quit-after 120000 -- --autoplay --no-countdown --difficulty <lv> [--ai-legacy both]
FX=<dir> FIX=<dir> godot --headless --path . -s res://check_fixtures_v6_p12.gd   (and v5, make_fixtures_v6_p12, probe_p12)
godot --headless --path . --fixed-fps 60 --quit-after 120000 -- --autoplay --difficulty hard   (x10) ; -- --humantest (x2)
```
