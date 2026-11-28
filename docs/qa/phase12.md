# P12-30: final Phase 12 QA (Legends Chapter 4, "the New Generation")

- **Build tested:** `96bb720` (branch `ccr-f5c087b2-3ojk5f` head: all of Phase 12 through P12-29's docs, P12-23's
  challenge values (`challenge_avg` 74, Long Shadow 0-1, Halfcourt `cool_misses` 3, Firewall `min` 4), P12-26's perk
  sizes, P12-21's FAST BREAK (`speed_mult` 1.08, `break_mult` 1.20) and P12-B1's fix in `hall.gd`). Godot 4.3 stable,
  Linux. Version 1.0.0.
- **Isolation:** every native run used its own copy of the project (from `git archive`, imported once into a scratch
  tar, `config/name="Hoops QA P1230 <run>"`) and its own fresh `XDG_DATA_HOME`. Only `--triptest-data` and its
  `--load` shared a copy and data folder (they must). One Godot process at a time (a serial queue). The web build came
  from a separate copy with the real name. Nothing in `scripts/` changed. All copies, data folders and the web build
  were deleted at the end. The owner's `user://` files were never touched.
- **Import:** `godot --headless --import` exit 0, no script errors or warnings (24 s).
- **Runs:** 270 Godot runs plus the web export, and 6 Playwright sessions. Every run reached its end line and exited 0.
  0 `SCRIPT ERROR` lines anywhere. The only `ERROR` lines are the xvfb runs' audio driver (ALSA, `ERR_CANT_OPEN`, no
  sound card). The only warnings are xvfb's V-Sync and dummy audio lines and the ones the self tests plant on purpose
  (`bad_v2`, `test_rgba`, `test_gray`, `test_nox`, `test_badx`, "save version 99").

**Verdict: release-ready.** Every test mode passes. All four chapters play through on every level, and Hard and LEGEND
reach LEGENDS COMPLETE (84/84 tokens, the ending after the last finale and again from the Hall). The New Generation's
six challenges and the finale play to the end on NEON DOME with FAST BREAK and `legends_next` music, and every goal
line reads right. All six New Generation signature moves fire. Quick Game stats are where Phase 11 left them (200
games), and there is **no BLUE/RED lean** (BLUE 48.5%, SE 3.5). The web build loads by touch, opens LEGENDS and starts
a Chapter 4 challenge with no console errors. P12-B1 is fixed: both perk lines fit. **No new bugs.**

## 1. Self tests

| Test | Result |
|---|---|
| `--viewtest` | VIEWTEST OK |
| `--twisttest` | TWISTTEST OK |
| `--anim-test` (alone) | ANIM OK, exit 0 (253 s). 352 v2 sheets and recolors (120 `lg_*`: 24 legends x 5), 0 empty frames. `format.json` extras: hook (6 sheets), fadeaway, stepback, eurostep, cradle, combo (cols 0..11) and combo_l (cols 12..23), 1 sheet each; "combo_l pairs with combo (hand_end R / L, alias cross_l)"; `lg_glitch` and its 4 recolors "loaded combo, combo_l (9 pages)" |
| `--anim-test --anim-fake-v2` | ANIM OK, exit 0 (the planted broken sheets fail as they should) |
| `--startest` / `--cosmetictest` / `--ratingtest` | STARTEST OK / COSMETICTEST OK / RATINGTEST OK |
| `--triptest-data`, then `--load` | TRIPDATA OK, then TRIPDATA OK across the restart (one LEGENDS row per chapter grand, fathers, present, next; two legends of any eras refused) |
| `--legendtest` | LEGENDTEST OK: legends 24, 4 of 4 chapters built, max tokens 84; save OK; progress OK; era teams grandfathers, fathers, present, new_generation OK |
| `--titletest` (plain, and `--stars 0`) | TITLE TEST DONE; LEGENDS locked with the 24 STARS tab and its line; no era team or court; `settings.cfg put back as it was: true` |
| `--titletest --legends-unlock-all --stars 72` | TITLE TEST DONE; YOUR TEAM ends grandfathers, fathers, present, new_generation; COURT gym, blacktop, era_grand, era_fathers, era_present, era_next, midnight, gold_hall; "era order: 4 era teams ..., courts [era_grand, era_fathers, era_present, era_next] (want the same)"; settings put back |
| `--titletest --legends-unlock-none` | TITLE TEST DONE; era teams [] and courts [] (want []); settings put back |
| `--backtest` and `--backtest --stars 72` | BACKTEST OK both, with the Chapter 4 steps (chapter `next` view to the timeline, the Hall on `lg_overclock` back to the chapter view, the challenge's pause and QUIT) and the LEGENDS COMPLETE Hall banner |
| `--howto-shots` (xvfb) | HOWTO SHOTS 8/9, "missing: trip (from --trip-test --screens)" as designed; every page clean |

## 2. Trip tests (`--trip-test --target 3`)

| Run | Result | Games | Screens | Record | Star checks | Drafts | Replay (other level) | Errors |
|---|---|---|---|---|---|---|---|---|
| `--difficulty easy` | TRIP END, complete | 44 | 158 | 24-19 | 24/24 paid, every game >= 1, total 24 | `ht_boss` | memphis:1 at HARD, lost, trip unchanged | 0 |
| `--difficulty normal` | TRIP END | 50 | 170 | 24-25 | 24/24 paid, >= 2, total 49 | `ht_boss` | memphis:1 at HARD, won, unchanged | 0 |
| `--difficulty hard` | TRIP END | 46 | 160 | 24-21 | 24/24 paid, 3 each, total 72 | `ht_boss` | memphis:1 at EASY, won, unchanged | 0 |
| `--difficulty legend --stars 72` | TRIP END | 67 | 200 | 24-42 | 24/24 paid, 3 each, total 72 | `ht_boss` (4 slots) | memphis:1 at EASY, lost, unchanged | 0 |
| `--legends-unlock-all --stars 48` (normal) | TRIP END | 33 | 138 | 24-8 | 24/24 paid, >= 2 | `lg_overclock`, `lg_deep_end`, `lg_rooftop`, `lg_steeple` (4 slots) | memphis:1 at HARD, won | 0 |

The four-era run: "rows offered grand, fathers, present, next | drafted next, present, fathers, grand (wanted the same)
| one legend tried grand, next | legend + boss next | ok". Each legend draft's hint said "<NAME> joins at these stats.
ONLY ONE LEGEND CAN START.", and the lineup refused Overclock while Steeple started. Every run visited the LOCKER and
back. These are CPU vs CPU games to 3, so the records are noise.

## 3. `--legends-test --target 3` (four chapters)

| Run | Crew | Level | Games | Screens | Tokens per chapter | Gates and ending |
|---|---|---|---|---|---|---|
| `--stars 24 --difficulty easy` | Kings | easy | 10 | 26 | grand 9 | Fathers "tokens 9 -> not met, timeline locked, ok" (as designed); no ending |
| `--stars 24 --difficulty normal` | Kings | normal | 20 | 49 | 14 / 14 | Fathers met by tokens (14); Present "tokens 28 -> not met" (as designed); no ending |
| `--stars 24 --difficulty hard` | Kings | hard | 40 | 98 | 21 / 21 / 21 / 21 | Fathers, Present and Chapter 4 all met by tokens (21, 42, 63); "next is the last chapter"; **LEGENDS complete true, ending after the last finale 1, from the Hall 1, timeline true** |
| `--stars 72 --difficulty easy` | Kings | easy | 40 | 98 | 9 each | all met by stars; LEGENDS complete true |
| `--stars 72 --difficulty normal` | Kings | normal | 40 | 98 | 14 each | all met by stars; LEGENDS complete true |
| `--stars 72 --difficulty legend` | Kings | legend | 40 | 98 | 21 each, 84/84 | met by stars and tokens; LEGENDS complete true |
| `--stars 72 --legends-test-four` | Kings | normal | 40 | 89 | 14 each | the stand-in `lg_zz_next_1..6` replace the real row; "next is the last chapter"; complete true |
| `--stars 24 --legends-chapter next` | Kings | normal | 10 | 26 | next only | gate "72 STARS OR 48 TOKENS forced open: tokens 48 this run"; no ending (as designed) |
| `--stars 72 --difficulty normal --legends-force-loss 2,9` | Kings | normal | 48 | 106 | 14 each | 8 forced losses (2 per chapter), 16 retries; complete true |

Each run ended in LEGENDS END, exit 0. In every chapter of every run the goal tests ran (the first hold try broken, the
first stop try won with no stops, no tokens, both retried), the best tokens were kept after the replay at another
level, HALL was ok, each chapter closed with its finale and "trip save unchanged" was ok after every game.

## 4. `--challenge` games (Chapter 4, `--autoplay --expected-roster`, real targets)

Every game printed `LEGENDS MATCH ... | twist era_next | look era_next | music legends_next` (the stats count
`music_legends_next` 1 in all 15). Crew: ud_deuce, ud_jojo, ud_tank at about 70.

| Challenge | Goal line at the start | Normal | Hard |
|---|---|---|---|
| Overclock (race, to 11) | "REACH 11 BEFORE OVERCLOCK'S CREW GETS 10" | met 12-9 | failed 4-10 "OVERCLOCK'S CREW GOT 10" |
| Long Shadow (comeback, to 15) | "COME BACK FROM 0-1: WIN TO 15" | failed 13-15; met 16-11; failed 12-15 | |
| Glitch (2 stops, to 15) | "BLOCK OR STEAL ON GLITCH: 0/2" | failed 11-15 (2/2 stops, "LOST 11-15") | |
| Updraft (hold under 6, to 11) | "HOLD UPDRAFT UNDER 6: 0" | met 12-7 (he scored 2) | |
| Halfcourt (fire, to 15) | "HALFCOURT IS ON FIRE: WIN TO 15" | failed 11-15, failed 14-15 (not cooled); met 15-8 ("cooled true (after 3 misses in a row)") | |
| Firewall (score 4, to 11) | "SCORE 4 ON FIREWALL: 0" | failed 11-10 "YOU SCORED 1 OF 4" (a win, goal not met); failed 7-11; failed 5-11 (you 4 of 5, met the 4 but lost) | |
| Finale (to 21) | no line (as designed) | met 21-13 | failed 16-21 |

The three goals the coordinator named read right: Long Shadow starts 0-1, Firewall asks for 4, and Halfcourt's verdict
says "after 3 misses in a row". One game a cell is not a balance measure (P12-23 has 1,854 games). Every game ended
with one side switch, 0 shot-clock violations and 0-2 interceptions. Game lengths: to 11, 2:38-4:38; to 15,
4:30-6:36; the finale 5:43 and 6:52.

**Signature moves** (SIGNATURE lines in these 15 games): top gear (Overclock, 40 lines, 641 counted), rim run (Long
Shadow, 28 lines, 168), hesitation (Glitch, 9 freezes; `anim_combo` 13 and `anim_combo_l` 8 frames played), swat
(Firewall, 9 tries, 8 blocks), hot hand (Halfcourt, on fire 2 times), putback (Updraft, 1, a high tip). All six fired.
With `--humantest --signature hesitation,putback,swat` and `top_gear,rim_run,hot_hand` each move fired for the human's
side too (hesitation 1 freeze, putback 1 dunk, swat 3 blocks, top gear 171, rim run 38, hot hand 1).

## 5. `--humantest` and the six New Generation perks

**`--humantest`, 2 runs:** Hard 22-19 (8:36, 73 shots, 5 fouls, FT 0/1), Normal 18-21 (7:39, 60 shots, 2 fouls, FT
1/1). Timed steals 10/14 and 12/15, random 2/19 and 2/24. Countdown presses ignored 3/3 both times. Box-out assist 23
and 26 rebounds. No errors. Phase 11: 21-18 (57 shots) and 21-16 (60 shots).

**`--humantest --perk <id>`** (all three BLUE players), plus 3 `--autoplay --perk` games for the three that did not
log in the human game. Each run printed `PERK TEST BLUE i <id>` for 0, 1 and 2 with the tuned text:

| Perk | Value | Human game | Extra autoplay games | Example line |
|---|---|---|---|---|
| fresh_legs | `sprint_drain_mult` 0.93 | 3 lines, 167 counted, 6,529 frames | | |
| head_start | `break_speed_mult` 1.04 | 3 lines, 90 counted, 21,512 frames | | |
| early_shot | `early_shot_bonus` 0.010 | 3 lines, 13 counted | | |
| pump_fake | `fake_bite_mult` 1.20 | 0 lines (10 tries) | 2 of 3 games, 1 line each | "pump fake got ACE up (chance 0.46, was 0.39)" |
| second_chance | `putback_bonus` 0.06 | 0 lines (no tries) | 3 of 3 games, 2-3 counted | "layup from 8.0 ft, odds 0.73 (+0.06) made" |
| closeout | `jumper_block_mult` 1.15 | 0 lines (4 tries) | 0 of 3 games (9 tries) | none |

`closeout` only logs when the perk turns a jumper block try into a block (a roll between 1x and 1.15x the chance).
P12-26 measured one such block about every 15 games at 1.10 (a bit more often at 1.15), so 0 in 4 games (13 tries) is what to expect,
not a bug. The tries counter shows the hook runs. The human game seldom putbacks, so `second_chance` needed the
autoplay games, as P12-26 said ("they seldom come up").

## 6. `--autoplay` games to 21 (Hard vs Hard, gym, `--no-countdown`) against Phase 11

| Stat | Kings BLUE, 100 games | Runners BLUE, 100 games | **All 200** | Phase 11 (P11-30), 200 games | CLAUDE.md band | |
|---|---|---|---|---|---|---|
| Shots | 59.6 (41-81) | 62.6 (43-87) | **61.1 (41-87)** | 61.2 (40-91) | about 55-90 | pass |
| FG % | 54.7% (42-73) | 51.4% (38-68) | **53.0% (38-73)** | 52.7% (36-75) | about 50% | pass |
| Game length | 9:33 (6:23-13:46) | 9:43 (6:42-13:52) | **9:38 (6:23-13:52)**; 41 of 200 over 11:00, 5 under 7:00 | 9:44 (6:39-14:07); 35 over, 4 under | 7-11 min | pass |
| Loser's points | 16.1 (4-20) | 16.7 (10-20) | **16.4 (4-20)** | 16.6 (7-20) | usually 12-20 | pass |
| Fouls | 2.1 (0-6) | 2.1 (0-8) | **2.1 (0-8)** | 2.1 (0-8) | about 1-5 | pass |
| Out of bounds | 1.1 (0-5) | 1.2 (0-5) | **1.1 (0-5)** | 1.1 (0-4) | 1-2 | pass |
| Side switches | 1 in every game | 1 in every game | **1 in every game** | 1 | one | pass |
| Offensive rebounds | 26.0% of 2,665 | 25.7% of 3,014 | **25.8% of 5,679 misses** | 24.8% of 5,729 | about 25% | pass |
| Putbacks | 3.2 (0-9) | 3.3 (0-8) | **3.3 (0-9)** | 2.9 (0-10) | | |
| Interceptions | 3.1 (0-8) | 2.8 (0-7) | **2.9 (0-8)** | 2.9 (0-9) | few | pass |
| Shot-clock violations | 0 | 0 | **0** | 0 | few | pass |
| Free throws | 103/134 | 85/127 | **188/261** | 195/274 | | |
| Threes (jumpers) | 10.5 | 14.3 | **12.4** | 12.8 | | |
| BLUE wins | 46 (46.0%, SE 5.0) | 51 (51.0%, SE 5.0) | **97/200 (48.5%, SE 3.5)** | 97/200 (48.5%) | about even | pass |
| Kings wins | 46 | 49 | **95/200 (47.5%)** | 99/200 (49.5%) | about even | pass |
| Unfinished, stuck, script errors | 0 | 0 | **0** | 0 | 0 | pass |

**No side lean and no team lean:** BLUE 48.5% and the Kings 47.5%, both within an SE of 50%. The one 21-4 game is an
outlier, not a stuck game (every game ended with its FINAL line and normal play stats). As in Phase 11 the Runners as
BLUE (not their inside style) take more threes (14.3 against 10.5). Phase 12 changed nothing in Quick Game play with
twist none, and the numbers agree with Phase 11 on every row.

## 7. Screenshots (xvfb, 1280x720) and the web build

- `--shots` (gym), `--shots --challenge glitch --expected-roster --difficulty normal`, `--shots --left-handed
  --challenge firewall`. The HUD is readable and nothing is off screen. The goal lines ("BLOCK OR STEAL ON GLITCH:
  0/2", "SCORE 4 ON FIREWALL: 0") sit centred under the top bar, and the FAST BREAK banner sits under the goal line
  and fits. NEON DOME (dark glass, lime lines, violet key, chrome rail) reads well. In the left-handed layout SHOOT and
  PASS sit bottom left and the joystick on the right. The buttons cover neither rim. PASS.
- **Hall detail for Glitch and Firewall (P12-B1):** opened with a probe autoload in a scratch copy only
  (`--legends-unlock-all --stars 72`). Both perk lines now fit inside the panel at a smaller size: "His pump fakes get
  the defender up 20% more often" and "His blocks on jump shots work 15% more often" (the texts carry the tuned
  1.20 / 1.15). Signature text, stats and buttons don't overlap. Overclock and Halfcourt checked too. PASS. Shots:
  `docs/qa/shots/phase12/p12-30_hall_glitch.png`, `p12-30_hall_firewall.png`.
- **Web build:** `tools/build_web.sh` (build only, never `--publish`) in a clean copy: exit 0, `build/web` 87 MB. I
  served it on 127.0.0.1 and opened it in Playwright Chromium (SwiftShader), 1280x720, `hasTouch`, with taps as touch
  events. Fresh storage: the title with STARS 0/72, LEGENDS dark with "24 STARS", v1.0.0; a tap on LEGENDS shows
  "LEGENDS OPEN AT 24 STARS. YOU HAVE 0: WIN TRIP GAMES!". Then a copy of `index.html` with the engine args `--
  --stars 72` (a test run, test files only): LEGENDS opens the timeline with four PLAY panels and TOKENS 0/84; Chapter
  4's PLAY plays its intro (NEON DOME text, Overclock's FAST BREAK line), SKIP lands on the chapter view (6 locked
  plaques, the locked finale, the Kings at even ratings, NORMAL picked); tapping Firewall's plaque and PLAY starts his
  challenge at once: "THE NEW GENERATION - FIREWALL", 3-2-1, NEON DOME, "SCORE 4 ON FIREWALL: 0", touch buttons, the pause panel with the FAST
  BREAK line. Console: 0 errors, 0 page errors in all 6 sessions. PASS. Shots:
  `docs/qa/shots/phase12/p12-30_web_ch4_view.png`, `p12-30_web_firewall_game.png`.

## 8. Bugs

**No new bugs.** P12-B1 is fixed in this build (above).

Notes for the lead (not bugs):
- `--legends-test-four` now replaces the real, built Chapter 4 with the stand-in rows (like `--legends-test-three`
  in Phase 11). It still works; it could be retired or documented as "stand-in only".
- The `HUMANTEST` line's "blocks timed 3/2" on the Hard run reads as 3 blocks from 2 timed jumps: the counter counts a
  block from a jump the timing bookkeeping didn't mark. Only a test log.
- Web runs with any user argument after `--` print the test log lines (`SIGNATURE ...`) to the console. Harmless,
  and the owner's build has no args.

## 9. Checks

| Check | Result |
|---|---|
| Import clean | PASS |
| All self tests (viewtest, twisttest, anim-test alone + fake-v2, startest, cosmetictest, ratingtest, triptest-data + load, legendtest, titletest x4, backtest x2, howto-shots) | PASS |
| `--trip-test` on every level, and the four-era drafts (`--legends-unlock-all --stars 48`) | PASS (5 runs) |
| `--legends-test` on every level, LEGENDS COMPLETE (Hard, LEGEND, and with 72 stars Easy / Normal), `--legends-test-four`, `--legends-chapter next`, forced losses | PASS (9 runs) |
| `--challenge` for the six New Generation legends and `fin:next`; goal lines (0-1, score 4, 3 misses) | PASS (15 games, every goal type judged, all six signatures fire) |
| `--humantest` x2; `--perk` x6 New Generation perks; `--signature` x2 | PASS (closeout's line is rare, see 5) |
| 200 `--autoplay` in Phase 11's bands, both orders | PASS: 61 shots, 53.0%, 9:38, OREB 25.8%, 2.9 interceptions |
| Side check, 200 games | PASS: BLUE 48.5% (SE 3.5), Kings 47.5% |
| Screenshots, Hall detail (P12-B1) | PASS |
| Web build: build only, Playwright touch, title, LEGENDS, a Chapter 4 challenge start, pause | PASS, 0 console errors |
| Bugs that block the release | none |

## Proposed targets

No change for Quick Game. The CLAUDE.md bands still fit, measured on 200 games: 61 shots at 53%, 9:38, loser 16.4,
2.1 fouls, 1.1 out of bounds, OREB 25.8%, 2.9 interceptions, 0 shot-clock violations.
