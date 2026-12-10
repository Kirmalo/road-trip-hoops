# Task Board

Current phase: **Phase 13: basketball intelligence** (planned 2026-11-29 by `lead-producer`; VISION "Phase 13
basketball intelligence (answers)"). The plan is `docs/ai-plan.md`. The Phase 12 board is archived in
`docs/board-phase12.md` (Phase 11: `docs/board-phase11.md`, Phase 10: `docs/board-phase10.md`, Phase 9:
`docs/board-phase9.md`, Phase 8: `docs/board-phase8.md`, Phase 7: `docs/board-phase7.md`, Phase 6:
`docs/board-phase6.md`, Phase 5: `docs/board-phase5.md`, Phase 4: `docs/board-phase4.md`, Phase 3:
`docs/board-phase3.md`, Phase 2: `docs/board-phase2.md`, Phase 1: `docs/board-phase1.md`).

**STATUS: PHASE 13 SHIPPED (2026-12-10).** Every Phase 13 task is done; the web game and the APK are published
(P13-22). The owner answered the check-in Q1-Q4 (VISION "Phase 13 check-in (answers)", applied in P13-25). Carried
over: the test-output bugs P13-B1 / P13-B2 and the three Phase 12 questions. Next: monetization M-1..M-6.

Scope (`docs/ai-plan.md`):
1. **A read layer for every CPU player** (part 1): shot value, game point, shot clock, the open teammate, drive
   lanes and rim protectors, transition numbers; help, rotations, closeouts, gaps by threat, getting back.
2. **Six player types** (part 2): SLASHER, SHOOTER, PLAYMAKER, POST, LOCKDOWN, ALL-AROUND, as tendency tables; a
   type for each of the 39 non-boss crew players and, by a shape rule, each of the 24 legends.
3. **Eight boss playstyles** (part 3): COMMISSIONER, NO FLY ZONE, LOW AND SLOW, SECOND LINE, HIGH ALTITUDE, STORM
   FRONT, RIPTIDE, THE CLOSER (names for the owner, Q1). Style only.
4. **Where** (part 4): both teams' CPUs, your CPU teammates, Quick Game, era teams, Legends. Never the human.
5. **Card tags** (part 5): lineup, draft, recruit, CREW, the Hall.
6. **Retune** (part 6) to today's win rates, measured both CPU vs CPU and against a stand-in human
   (`--ai-legacy 0`).
7. **No save change** (part 7).

## Rules for every task in this phase
- **Today's game is one switch away.** Every new hook has a legacy path that is exactly today's code and draws no
  extra roll. From P13-04 on, seeded `--autoplay ... --ai-legacy both` matches `docs/qa/phase12.md` byte for byte.
- **The human is never steered.** No change to `human_input.gd` or `defense_assist()`; types and reads act only in
  the CPU code. CALL works as today.
- **Style only.** No stat, rating, speed or animation change for a type or a boss. A type trades one tendency for
  another; it never only adds.
- **Signatures and perks keep their numbers.** A signature's own chance still replaces the generic one; the read
  never vetoes a signature shot.
- **Deterministic and cheap.** Only `game.rng`, in a fixed order. Reads run at decision ticks or the team tick
  (`READ_TICK`), never a full search per frame. No new nodes; no per-frame allocations.
- Tuning constants go at the top of the script that uses them (`reads.gd`, `styles.gd`, `defense.gd`,
  `player.gd`, `main.gd` for `READ_TICK`).
- Godot 4.3, no `:=` with untyped right sides, no new `.tscn`. Touch first: joystick + A + B, no new button or
  gesture. 1280x720 and wider. Version stays 1.0.0.
- Saves stay as they are: `trip.json` version 2, `legends.json` version 1, nothing new in `settings.cfg`.
- Test runs never touch the owner's files (`user://*_test.*`, their own `XDG_DATA_HOME`).
- At most 3 agent tasks a wave, at most 2 Godot processes per agent. QA reports give the build commit, the flags,
  the game count per cell and the standard error.

## Todo
- P13-B1, P13-B2 (test output only; carried to the next phase).

## Doing

## Review

## Done
- Lead review 2026-12-07 (P13-21): P13-01 .. P13-20, P13-12b, P13-14b, P13-B3 .. P13-B6, P13-23, P13-24 checked
  against VISION and CLAUDE.md and moved to DONE. Spot checks on `b6e087f..39d5144`: no new `.tscn`, no change to
  `human_input.gd`, `touch_controls.gd`, `project.godot`, `save.gd`, `legends_save.gd` or `CREDITS.md` (BALL! is drawn
  in code, `tools/art/make_ball_call.py`); `defense_assist()` byte for byte; boss keys read 0 for the human's player
  (`bk()`); `ball_call.gd` writes only its stat; Godot 4.3 import clean (P13-20). Caveats are in the rows (P13-02,
  P13-08, P13-14, P13-15, P13-16) and in the summary's known issues.
- **P13-21** Phase summary `docs/phase13-summary.md` (lead).
- **P13-P** Plan written: `docs/ai-plan.md` (lead, 2026-11-29). No code changed.
- **P13-00** Plan review DONE (owner, 2026-11-29): the types table, the legend rule and the boss playstyles approved;
  Q1 a, Q2 a, Q3 the CPU calls for the ball (looks to pick, P13-23), Q4 a, Q5 a (VISION "Phase 13 plan answers")

## Tasks by wave
Format: **id** | title | owner | files it may touch | done when | waits for. Details in `docs/ai-plan.md` part 8.

### Wave 1 (after P13-00)
- **P13-01** | DONE (styles.gd: the 6 types, 8 playstyles, the legend shape rule, `type_of()` / `tag()` /
  `tag_color()` / `value()` / `spots()`; `type` / `playstyle` on all 47 cities.gd rows; `--styletest` OK, `--readtest`
  runs reads.gd's self test when it exists; playstyle names pass the namecheck lists by the text rule; seeded
  `--autoplay`, a boss game, a challenge and `--humantest` byte for byte) | Styles data | gameplay A | `scripts/styles.gd` (new), `scripts/cities.gd` (`type` /
  `playstyle` keys only), `scripts/main.gd` (`--styletest`, `--readtest` hooks only) | the approved tables;
  `Styles.type_of()` for all 47 players, the 24 legends and ""; `Styles.tag()`; STYLETEST OK; boss names checked;
  seeded `--autoplay` byte for byte | P13-00
- **P13-02** | DONE | Baseline numbers | qa | `docs/qa/phase13-baseline.md` | 200 `--autoplay` per level, the
  phase8-ramp cells, the Chapter 1-4 challenge rates, the era team cells, on the plan's head | P13-00
  Note: measured on `96c33f2`, 750 games, 0 errors, 0 shot-clock violations. The shared machine forced cuts. Levels ran
  150 each: RED Easy 22.7 / Normal 35.3 / Hard 45.3 / LEGEND 66.7 (SE 3.4-4.1). Plan 6.1's Phase 3 row (Hard 62) is
  stale; the doc proposes 23 / 35 / 45 / 67 as targets. Ramp boss games at 4 per city: lower bound 40.6%, upper bound
  (with a drafted legend) 50.0%. Chapter 4 at 6 per cell: N 47.2 / H 30.6, finale 4/6 and 1/6. Cut: the ramp level
  row, Chapters 1-3 and the era team cells (commands in the doc). FG about 55% and about 60 shots: the bands need
  updating.
  Lead (P13-21): accepted with the cuts (150 games a level, not 200); P13-14b / P13-20 measured the levels again on
  the shipped rows, and P13-19 updated the bands.
- **P13-03** | DONE | The read layer | gameplay B | `scripts/reads.gd` (new) | pure functions and constants of
  plan 1.2-1.3; `Reads.self_test()`; `shot_probability()` checked side-effect free | P13-00
  Note: `scripts/reads.gd` static, reads nothing from the game (callers pass positions, ratings, clocks); shot value
  / need / urgency + `shot_bar()` (optional `read_strength`, 1.0 = full, P13-08 wires it) / `est_make()` (main.gd's
  odds for a spot, mirror checked) / pass safety and value / `drive_lane()` with `rim_protector()` / `numbers()` /
  `drive_threat()` / `man_threat()` / `wide_open()` (for P13-24). `self_test()` prints READTEST OK. `shot_probability()`
  is side-effect free (no stat, log or rng), but reads the shooter's live position, `rim_kind` and marks.

### Wave 2
- **P13-04** | DONE | Handler reads | gameplay A | `scripts/player.gd` (`handler_ai()`, `--ai-legacy` in
  `setup()`) | shot bar and veto, better pass, lane-checked pass, game point, urgency, reset; legacy exact |
  P13-01, P13-03
  Note: `_read_decide()` runs today's chain in order with the reads on; a jumper (pull-up, 2, good / open shot)
  under `Reads.shot_bar()` is vetoed (`read_vetoes_t`) unless the clock is under `READ_VETO_CLOCK` 6 s; signature
  shots, rim moves, the 4 s clock shot and kick-outs untouched. Better pass / veto pass / last pass by
  `Reads.pass_value()` through a lane >= `READ_PASS_SAFE_MIN` (`read_passes_t`); game point and need through
  `Reads.points_worth()`; reset on a waiting rim protector (`_read_try_reset()`, `read_resets_t`).
  `player.legacy_for(t, i)` / `ai_legacy` (both / blue / red / none / slots 0-5 or b0..r2; defense.gd can read
  `me.ai_legacy`). Seeded `--autoplay`, `--humantest` and a challenge with `--ai-legacy both` byte for byte with
  2ad0a3d. 20 games reads on: 54 shots, 55%, 9:04, OREB 29%, 0.6 interceptions, 0 shot-clock violations, passes
  62 (legacy 95), vetoes 12, read passes 51, resets 20 per game.
- **P13-05** | DONE | Defense reads | gameplay B | `scripts/defense.gd`, `scripts/main.gd` (team plan tick,
  `--ai-cost`) | help and split, closeouts, gap by threat, transition sprint back, smarter pokes; no switches;
  legacy exact | P13-01, P13-03
  Note: main.gd runs `DefenseScript.team_plan()` every `READ_TICK` 0.2 s before the players move (man threats; roles
  help / split / stop the ball; the human counts where he stands, never steered); defense.gd `cpu_update()` reads it
  (closeout sprint + chop, gap by threat, backcourt sprint back for `READ_TRANSITION_T`, poke odds on the same roll).
  Legacy = player.gd `ai_legacy` (P13-04's one parser). Seeded `--ai-legacy both` byte for byte (2 seeds). 24 games
  with P13-04 + P13-05: shots 53.4, FG 53.7%, 8.9 min, loser 14.6, fouls 2.8, OREB 29% (legacy 24 games: 63.2,
  52.4%, 10.1, 17.0, 1.6, 24%), intercepts 0.8, helps 17.8 / closeouts 16.7 a game; `--ai-cost` about 14 us/frame.
  Counters `read_helps_t`, `read_closeouts_t`, `read_splits_t`, `read_stops_t`, `read_sprint_backs_t`,
  `read_poke_safe_t`, `read_poke_cross_t`; a `READS` line.
- **P13-06** | DONE | Card tags | gameplay C | `scripts/lineup.gd`, `scripts/draft.gd`, `scripts/recruit.gd`,
  `scripts/title.gd` (CREW list), `scripts/hall.gd` | tags as plan part 5; fits 1280 x 720 and 2400 x 1080;
  `--titletest`, `--backtest`, `--trip-test --screens` pass | P13-01
  REVIEW: a style tag (Styles.tag() / tag_color()) on the lineup cards (top-left under BOSS / LEGEND, DRAFTED below;
  the side panel after "rating n"), draft cards (own row under the role, CARD_SIZE 314 -> 340), recruit cards (under
  the portrait), the CREW list (a STYLE column after the role; list 1180 -> 1240, STAT_W 112, long names / roles
  shrink further and clip so columns line up) and the Hall detail ("STYLE" + tag under the archetype). A playstyle is
  gold text on dark, a type white on its colour, a legend's type on his chapter colour. --titletest, --backtest,
  --trip-test --target 3 (headless and xvfb --screens, 1280 x 720 and 2400 x 1080) pass; shots
  `docs/qa/shots/phase13/p13-06_*.png`.

### Wave 3
- **P13-07** | DONE | Off-ball and transition reads | gameplay A | `scripts/player.gd` (`offball_ai()`, the
  backcourt part of `handler_ai()`) | spots, drift, back-door read, push or pull out; legacy exact | P13-04
  Note: a reading CPU off the ball runs `_read_offball()` (the legacy body of `offball_ai()` untouched): spot changes
  by shot value (help defenders' contest), room to teammates, the run there and jitter (`_read_pick_spot()`,
  `read_spots_t`); a drive on his side relocates him to the open arc spot (`read_drifts_t`); his man watching the
  ball 6 ft+ off: back-door cut (`read_backdoors_t`, also `rim_cuts_t`); transition `READ_LANE_T` 6 s: the man nearer
  the hoop runs the wide lane to the corner (`read_lanes_t`), the other trails to the elbow (`read_trails_t`). The
  handler pushes only with `Reads.numbers()` in his favour (`read_pushes_t`); a push that lost its edge is pulled out
  to the top (`read_pullouts_t`, P13-04's reset move; this part runs in the frontcourt). Reads tick every 0.1 s
  (numbers 0.2 s). Seeded `--ai-legacy both` byte for byte with 9dfc061 (2 seeds); seeded reads game repeats. 24
  games: shots 56.1, FG 56.1%, 10.2 min, loser 16.0, fouls 2.6, OOB 1.0, intercepts 0.7, OREB 23.5% (head 9dfc061,
  16 games: 59.7, 51.6%, 10.2, 17.2, 25.0%); per game drifts 16, back doors 12, pushes 32, pull-outs 13, lanes 57 /
  trails 60 (player runs). `--ai-cost` 13.5 us/frame (head 10.1). The new counters are not in main.gd's `READS` line
  yet (main.gd not in this task); they print in the stats.
- **P13-08** | DONE | Level keys and the crew lean | gameplay B | `scripts/difficulty.gd`, `scripts/ratings.gd` |
  `read_strength` / `help_react` (Q4), the crew lean (Q2); `--ratingtest` OK | P13-04, P13-05
  REVIEW: `LEVELS` keys `read_strength` (Normal x0.75, Easy x0.5) and `help_react` (Normal +0.2 s, Easy +0.4 s: the
  plan ticks every 0.2 s, so plan 6.2's +0.1 / +0.2 would both be one tick); Hard and LEGEND 1.0 / 0. Crew lean
  (Q2 a, plan part 4 "every crew that has one"): `Ratings.lean_mult()` = 1 + (m - 1) x `CREW_LEAN` 0.5, on both
  teams' crews on the read brain; the legacy brain keeps today's full style on team 1 only. `Difficulty.value()`
  takes an optional brain (default: the team's, legacy when all 3 slots are), `value_for(p, ...)` the player's own.
  `--ratingtest` prints the lean table and the level keys (OK). Seeded `--ai-legacy both` byte for byte with 584b13e
  (Quick Game plain and styled, Memphis boss game on Easy, `--humantest`, a challenge). The readers (one line each
  in player.gd / defense.gd) are not wired: the exact lines are in the report for the coordinator to route.
  Lead (P13-21): the readers were wired in P13-10 ("P13-08 hooks applied"). This row's note had been filed under a
  duplicate P13-08 header in wave 3; that header now belongs to P13-07's note.
- **P13-09** | DONE | QA: the read layer alone | qa | `docs/qa/phase13-reads.md` | every player ALL-AROUND: bands,
  bad shots halved, helps, closeouts, legacy byte for byte, `--ai-cost` | P13-04, P13-05 merged
  Note (7ccc338, Hard, gym, 200 games a cell): reads 54.3 shots, 55.7%, 9:34, loser 15.8, fouls 2.3, OOB 0.9, OREB
  23.2%, interceptions 0.5, 0 shot-clock violations, BLUE 50.0% / Kings 48.0% (legacy 200: 60.5, 52.4%, 9:33, 15.9,
  2.1, 1.2, 26.1%, 2.8, 0, matching phase12.md). Bad shots (odds x points < 0.4, clock > 6 s) 7.1 -> 0.6 a game
  (-92%), mean shot value 0.652 -> 0.712; inside-the-arc jumpers 17.1 -> 3.3. Helps 22.3, closeouts 30.1 a game.
  `--ai-legacy both` byte for byte with 96bb720 (seeds 11, 4242). `--ai-cost` 16-22 us/frame. Reads RED vs legacy
  BLUE (`--ai-legacy blue`) 71.0% (SE 3.2); stand-in human `--ai-legacy 0` RED 61.7% (60 games): an upgrade, for
  P13-14. Bugs P13-B1, P13-B2 (minor, test output); no gameplay bugs.

### Bugs (P13-09)
- **P13-B1** | TODO | `--ai-cost` misses the handler's `_read_decide()` time (about 1.9 us/frame) and prints the
  P13-07 off-ball reads as "defense" | gameplay A | `scripts/player.gd` (time the `_read_decide()` call through
  `_read_cost()`), `scripts/main.gd` (a third sum: plan / defense / offense) | `docs/qa/phase13-reads.md` 10
- **P13-B2** | TODO | the `READS` line has only P13-05's counters (vetoes, read passes, resets and the P13-07 counters
  print only in the stats) | gameplay B | `scripts/main.gd` (`READS` line) | `docs/qa/phase13-reads.md` 10

### Wave 4
- **P13-10** | DONE | Types wired | gameplay A | `scripts/player.gd`, `scripts/defense.gd` | every type key at its
  point of use via `Styles.value()`; `--style` test flag; `STYLES` line | P13-07, P13-08
  REVIEW: every plan 2.1 key read through `player.sv()` = `Styles.value(style_id, key, base)` on the read brain only
  (base = today's constant after `Difficulty.value_for()`, then the twist; a signature's own number replaces the
  type); the human's player and legacy slots get `base`. Bosses play their playstyle table's type keys (boss-only keys
  left to P13-12). New behaviours: `spots` (+0.35 on a liked spot in `_read_pick_spot()`), `post_up`
  (`_read_post()`: back-down up to 1.5 s, then the close shot; CPU pokes x0.5 on him), `crash` / `leak` (one roll per
  shot in `rebound_ai()`), `deny` (`defense._deny()`), POST trails in `_read_lanes()`, `long_lean` = the man's
  `three_chance`. `drive` = the open-lane sprint gap and the reset chance; `tempo` = `CPU_BREAK_FT`, the push edge
  (types keep today's, tempo 1.4+ pushes even numbers), pull-outs, lane sprints; `usage` = the mate's over the
  passer's. `--style <type>[,...]` (STYLE TEST lines), `STYLES` line per game; counters `style_*_t<team>`. P13-08
  hooks applied (read_strength, value_for, help_react); `READS` line has P13-07's counters. Seeded `--ai-legacy
  both` byte for byte with 7ccc338 (5 runs: Hard, Normal, Easy, `--humantest`, era twist); types off on Hard = 7ccc338
  byte for byte (the hooks). 24 natural games: shots 57.0, FG 54.3%, 9.9 min, loser 15.9, fouls 2.7, OOB 0.9, OREB
  28.0%, intercepts 0.2. `--ai-cost` 28.5 us/frame (head 23.2). Self tests OK.
- **P13-11** | DONE | Legend and era team type checks | gameplay B | `scripts/era_teams.gd` (`self_test()`),
  `scripts/legends.gd` (`self_test()`) | `--legendtest` holds the shape rule's 24 and the era teams | P13-01
  - Note (P13-11): `Legends.self_test()` works the plan 2.4 rule out on its own from each shape and checks styles.gd's
    `type_of()` / `type_from_shape()` / `tag()` / `tag_color()` and `EXPECTED_LEGENDS` against it (24 rows), then every
    `CHAPTERS` row's stand-in (`stand_in_test_data()`): each copy a known legend of that row, typed by the rule, as his
    source. `EraTeams.self_test()`: each era team player (shipped and the stand-ins) is a known legend with his shape's
    type and no type key of his own. styles.gd loaded at run time. Broken copies (a rule edge, a shape, stand-ins
    falling to ALL-AROUND, a type key on an era player) all fail `--legendtest`.

### Wave 5
- **P13-12** | DONE | Boss playstyles wired | gameplay A | `scripts/player.gd`, `scripts/defense.gd` | the boss-only
  keys; each boss's table in his games and on your crew | P13-10
  REVIEW: the 8 boss-only keys through `player.bk()` (his table's amount; 0 for the human's player, a legacy slot and
  everyone without a playstyle), so a boss plays them wherever his id plays (his games, your crew, Quick Game, and
  `--style <playstyle>` on BLUE: no `--boss` flag needed). `patience` (`_bar_ok()`: bar x1.3 for patience s x clock/24
  from the set's start, his team's first frontcourt touch), `deep_ft` (+ft on `CPU_THREE_MAX_FT`; deep_set wins),
  `clutch` (either team within 4 of the target: usage, three_chance, pullup_chance x2; on-ball gap x0.85), `burst`
  (no backcourt sprint; frontcourt: sprint only on `lane_open()` from 8 ft+), `motor` (a roll per off-ball spot change,
  and once per possession lost: sprint back); defense.gd `press` (picks the handler up 20 ft into the backcourt),
  `rim_anchor` (man beyond the arc, off the ball: spot within 10 ft of the rim), `grudge` (gap x0.75 on a man who
  scored on him). Counters `boss_<key>_t<team>` and his shot map; a `BOSS` line per test game (main.gd, 3 lines).
  Seeded `--ai-legacy both` (Hard, Normal, Chicago and New York boss games, `--humantest`) and non-boss read games
  (Quick Game, SPACE THE FLOOR, Seattle game 2, `--humantest`, Chicago with the boss slot legacy) byte for byte with
  f756f84. 5-6 games per boss (Hard): every key fires; `patience` almost never bites (0.2 holds a game: the bar at
  selectivity 1.3 already holds him), owner/lead to confirm. Self tests OK; `--ai-cost` 21.3-21.7 us/frame (f756f84
  22.0-22.1, same games/seeds).
- **P13-12b** | DONE | Boss patience also holds drives | gameplay A | `scripts/player.gd` | owner (VISION "Phase 13
  boss patience (after P13-12)"): in his patience he also passes up rim drives and post shots that are not clearly
  good, so he visibly works the clock | P13-12
  REVIEW: the set (his patience) starts when the ball first gets inside `BOSS_PATIENCE_DRIVE_FT` 26 of the rim (was the
  frontcourt: the walk up ate it), and his patience runs only on his own seconds with the ball (`_pat_used`).
  `_patience_drive()`: inside 26 ft a drive that is not clearly good (`Reads.drive_lane()` >= `BOSS_PATIENCE_LANE`
  0.85, or his man beaten on a fake) is held: he sets up at the nearest of the top and the wings, no sprint, the chain
  runs (jumpers through the patient bar; `_patience_pass_ok()`: the read pass only to a look whose pass value clears
  the patient bar). `_patience_rim_hold()`: a layup roll, a finish and a post-up rim shot need a dunk, the lane or a
  value over the patient bar, else he backs out (`BOSS_PATIENCE_HOLD_TIME` 1.2). One open lane = he plays on for the
  possession. Never under `READ_VETO_CLOCK` or over `BOSS_PATIENCE_URG_MAX` 0.5 urgency. Counters
  `boss_patience_drive_looks` / `_holds` / `_frames`, `_rim_holds`, `_pass_holds`, and the pace `boss_team_shots` /
  `_clock_used`, `boss_his_shots` / `_clock_used` (his team's field goals on a possession he had the ball in the
  frontcourt). 12 games a boss, Hard, same seeds vs 278b1f5 (base given the same counters in a scratch copy): Mayor
  his possessions 8.7 -> 10.0 s a shot, his own shots 8.6 -> 11.4, team 7.3 -> 8.2, 14.5 held drives + 20.5 held
  jumpers a game (0.2), County Line 5 -> 4 wins of 12; Smoke 8.3 -> 9.4, own 7.1 -> 9.2, team 7.7 -> 8.0, 14.9 held
  drives, Riverside 6 -> 9 of 12; no shot clock violations (0 / 0), games 9.8-10.2 min (9.0), 54-60 shots at 53%,
  OREB 28-29%. Seeded `--ai-legacy both` (Hard, Normal, Mayor and Smoke boss games, `--humantest`) and non-boss read
  games (Quick Game, SPACE THE FLOOR, Seattle game 2, `--humantest`) byte for byte with 278b1f5. `--readtest`,
  `--styletest`, `--legendtest` OK.
- **P13-13** | DONE | QA: types | qa | `docs/qa/phase13-types.md` | type shot maps, trades not upgrades (200 games a
  type, none over 55%), rebounds, interceptions | P13-10 merged
  REVIEW (278b1f5, 1,300 games, 0 errors, 0 shot clock, both humantests OK): BLUE x3 of a type v today's RED, Hard,
  200 each: ALL-AROUND 55.5, SLASHER 48.0, SHOOTER 40.0, PLAYMAKER 54.0, POST 40.5, LOCKDOWN 55.0 (SE 3.5). None over
  55%, but SHOOTER and POST are about 15 points weaker (3 SE). Shot maps differ for 4 types; SHOOTER's is ALL-AROUND's
  (29.8% threes, P13-B3). (a) SHOOTER's 2s: same count (8.3 v 8.8 a game, 1.6 SE), because `three_chance` caps at the
  roll. (b) LOCKDOWN: +2.2 RED dunks are real (7 SE), almost all alley-oops from `deny` (P13-B4); its fouls are every
  type's (1.41-1.50 v ALL-AROUND 1.25). Natural, 100 games: RED 57% (baseline 45%, 1.8 SE), shots 55.8, FG 56.5%,
  interceptions 0.44. Proposed numbers in the doc's part 4 (styles.gd SHOOTER / POST / LOCKDOWN / PLAYMAKER, one
  player.gd line); none applied.
- **P13-B3** | DONE | SHOOTER's x keys capped by the roll | gameplay A | `scripts/player.gd`, `scripts/styles.gd` |
  `three_chance` 0.9 x 1.25 and `relocate` 0.7 x 1.6 pass 1.0, so the table adds at most x1.11 / x1.43. Measured:
  SHOOTER 29.8% of shots beyond the arc (plan: over 40%) v ALL-AROUND 30.6%; drifts x1.42. Fix proposal in
  `docs/qa/phase13-types.md` part 2 (a) | P13-13
  Note: player.gd `_three_room_ft()`: on the read brain the off-the-dribble 2 needs `CPU_THREE_OPEN_FT` / his
  `three_chance` (clamped 1..`STYLE_THREE_ROOM_CAP` 1.5) of room, so a key over 1 still bites (moves SHOOTER and the
  playstyles HIGH ALTITUDE 1.3 / THE CLOSER 1.1, x2 in clutch; legacy untouched). styles.gd SHOOTER: three_chance
  1.35 (room 2.22 ft; 1.5 = 2.0 ft shot over a set man: 46% threes at 34% and 35% wins), pullup 1.2, drive 0.5,
  layup today, kick 1.4, relocate 1.4, selectivity 0.9; defense help / help_side / poke / jump today, on_ball_gap 0.95,
  closeout 1.3, jumper_jump 1.2 (the plan's weak-defender SHOOTER lost about 1.5 points a game on D: owner check).
  POST three_chance 0.4, help_side 1.15, sag 1.1. 120 games a type, Hard, BLUE x3 v the Bridge Runners: ALL-AROUND
  50.8, SLASHER 50.0, SHOOTER 48.3 (38.8% of shots beyond the arc, 11.3 a game), PLAYMAKER 53.3, POST 50.8, LOCKDOWN
  51.7 (SE 4.6). Natural 60: RED 43.3%
- **P13-B4** | DONE | `deny` leaks alley-oops, gains no pick-offs | gameplay A / qa | `scripts/styles.gd` (or
  `scripts/defense.gd` `_deny()`) | RED alley-oops 5.60 (LOCKDOWN, deny 0.3) / 4.68 (PLAYMAKER, 0.15) / 3.54 (none);
  BLUE pick-offs 0.23 / 0.20 / 0.24. Proposal: deny 0.1 / 0.05 with LOCKDOWN `poke_chance` 1.15, or no deny on a man
  near the rim or cutting (doc part 2 (b)) | P13-13
  Note: both: deny LOCKDOWN 0.1 / PLAYMAKER 0.05, LOCKDOWN poke 1.15, and defense.gd `_deny()` skips a man inside
  `STYLE_DENY_RIM_FT` 14 of the rim or on a cut (`alley_cut`). 120 games: RED alley-oops 4.09 (LOCKDOWN) / 4.18
  (PLAYMAKER) / 3.64 (ALL-AROUND), RED dunks 11.85 / 10.73 / 10.87. Deny still gains no pick-offs (BLUE 0.18 / 0.22 v
  0.30): a pick-off needs the defender within 20 px of the ball's path, which a 6 ft lean rarely gives. Counters (count
  only, none on the legacy brain): `passes_t<team>` (main.do_pass()), `intercepts_t<team>` and `pick_tries_t<team>`
  (the picker's team, ball.gd `_pick_count()`, both pick-off rolls). Seeded `--ai-legacy both` (autoplay x2,
  humantest, `--challenge lg_steeple`) byte for byte with 2a5844f

**Owner check 1 (feel)** after wave 5: a preview build; smarter CPU, bosses that feel different. Before any retune.
  Done: the owner played the preview (70b6a45) and likes it as it is; go on from there (VISION "Phase 13 owner check 1").

### Wave 6 (after check 1)
- **P13-14** | DONE | Retune the levels | qa | `scripts/difficulty.gd` (numbers), `scripts/styles.gd` (numbers),
  `docs/qa/phase13-levels.md` | both measures of plan 6.2 per level | check 1
  First pass before the preview, measured but not applied (`docs/qa/phase13-quick-retune.md`, 580 games on dad1640):
  stand-in human (`--ai-legacy 0`) Hard RED about 60% in every cell (pooled 251/420, SE 2.4), Normal 38.3%, Easy
  30.0%, LEGEND 77.5% (40 games). No numbers-only change moves Hard: read_strength 0.85 on every reader, the P13-09
  reads constants, and (scratch, RED only) read_strength 0.85 / 0.70 / 0.5 + help_react 0.2 and shot_quality x0.97
  all landed at 55-68%, inside the noise. Hard has no `LEVELS` row (`_level_value()` returns Hard's value), and
  `--ratingtest` pins Hard to the full read, so a Hard knob needs a lead call (proposal in the report). No gameplay
  change committed.
  First pass applied (report section 7): `difficulty.gd` `READ_HARD`, the read brain's Hard row (HARD and LEGEND;
  Phase 3 keys at about 0.45 of Normal's step; reads stay full), and `READ_EASY` on top of Easy's `LEVELS` (read
  brain only, so legacy Easy stays Phase 12). Legacy path untouched: seeded `--ai-legacy both` identical to 77e0990
  on Hard, Easy and LEGEND. `--ratingtest` guard relaxed (prints both rows). Stand-in human: Hard 47.5% (80 games),
  LEGEND 60.0% (60), Normal 33.3% (60, no change), Easy row interpolated between 15.0% and 33.3% cells (not measured
  itself). Still to do: 200+ games per level, both measures.
  REVIEW (`docs/qa/phase13-levels.md`, 689 games on a5da216 + scratch rows; the shared machine ran about 80 games an
  hour, so no cell reached 200 and the symmetric measure was not run). Stand-in human: Hard 48.9% (92; 47.9% with the
  first pass's 80), on target; Easy 14.3% (70) with the preview's row, so `READ_EASY` x0.96 / 0.88 / 0.85 -> x0.97 /
  0.90 / 0.88 (16.7% on 24, expect about 18-25%); Normal 46.2% (93, target 35) and LEGEND 52.9% (68, target 67) need
  a read-only row each (code, lead call: scratch `READ_LEGEND` at half READ_HARD's step played 68.2% on 22). SHOOTER
  back to a weak defender (owner): help / help_side 0.85, poke / jump 0.9, on_ball_gap and jumper_jump today, closeout
  1.3 -> 1.1, drive 0.5 -> 0.4; 63.6% (22; sD, the same with closeout 1.3, 64.7% on 68) v ALL-AROUND 52.3% (88), 40.2%
  of his shots beyond the arc: weak help defense did not cost him, the plan's closeout 0.9 did; he may now sit above
  ALL-AROUND (200-game recheck). Bands: 55-58 shots at 53-56%, interceptions 0.5-1.0 a game (was about 2.9), 0 shot
  clock. `--ai-legacy both` seeded identical to a5da216 (Hard, Easy, Normal); readtest, styletest, ratingtest,
  twisttest OK; humantest 19-21.
- **P13-14b** | DONE | Levels follow-up: READ_LEGEND, READ_NORMAL, SHOOTER | qa | `scripts/difficulty.gd`
  (`READ_LEGEND`, `READ_NORMAL`, `_read_level_value()`), `scripts/ratings.gd` (`--ratingtest` guard), `scripts/styles.gd`
  (SHOOTER closeout), `docs/qa/phase13-levels-b.md` | the lead's go for both rows | P13-14
  REVIEW (830 games on d8d6c30 + this change, stand-in human, both team orders, gym). `READ_LEGEND` (LEGEND's read row
  in place of READ_HARD, half of its step): LEGEND 52.9% -> 61.9% (160, SE 3.8; target 67, 1.3 SE low, left); a
  scratch quarter step played 68.0% (100), the owner's option. `READ_NORMAL` (on top of LEVELS Normal: shot x0.98,
  poke_on_time x0.92, help_side x0.9): Normal 46.2% -> 36.2% (160, SE 3.8). Hard unchanged 46.7% (60; 47.4% over 232).
  Easy (P13-14's row) 22.0% (100). SHOOTER 58.0% (100) v ALL-AROUND 54.3% (138), so closeout 1.1 -> 1.0: 48.0% (100),
  38.5% beyond the arc; help 0.8 not needed. `--ratingtest` guard: LEGEND keys between plain Hard and READ_HARD, Normal
  keys only weaker and never past Easy (negative checks fail as they should). `--ai-legacy both` seeded identical to
  d8d6c30 on all 4 levels; readtest, styletest, ratingtest, twisttest OK; humantest 14-21. 0 script errors, 0 shot
  clock. Symmetric measure still not run.
  Lead (P13-21, also for P13-14): DONE without plan 6.2's symmetric (CPU vs CPU) measure; the owner took the
  stand-in numbers at check 2, and P13-20 confirms LEGEND 71.0% / Normal 36.0% on the final build. Known issue in
  the summary.
- **P13-15** | DONE | Retune the ramp and era teams | qa | `scripts/cities.gd` (`STAGE_AVG`),
  `docs/qa/phase13-ramp.md`, `docs/qa/phase13-quick-eras.md` | bounds within one SE of the baseline | check 1
  Measured on a5da216's level values (328 games, baseline sizes; P13-14 still moving the levels). Ramp: upper bound
  symmetric 46.9% (baseline 50.0) and lower bound with the stand-in human (`--ai-legacy 0`) 37.5% (40.6) hold;
  stand-in upper 62.5% (+1.0 SE); the symmetric lower bound fell to 12.5% (-2.7 SE), a Normal-row effect (BLUE keeps
  the full read), not the ramp. Proposal: `STAGE_AVG` unchanged (no file in `scripts/` changed). Era teams (Hard):
  the Present 50.8% vs the crews (was 61.7, -1.7 SE), the Grandfathers 58.8% on OLD GYM (was 37.5, +2.8 SE); no
  STAGE_AVG lever, proposal: leave them (both nearer even). Rerun the cells after P13-14 lands.
  Lead (P13-21): DONE; the owner kept `STAGE_AVG` and the era teams at check 2. Not rerun after check 2: the era team
  cells (and the Fathers / New Generation cells were never run in Phase 13). P13-20's ramp: upper bound on target,
  lower bound late stages WATCH (79% v 50): summary Q1.
- **P13-16** | DONE | Legends challenges | qa | `scripts/legends_data.gd` (challenge numbers only),
  `docs/qa/phase13-challenges.md` | rates near the baseline; changes as proposals | check 1
  Note: report only, nothing in `scripts/` changed; on a5da216's level values (P13-14's first-pass `READ_HARD`). 1,168
  games, expected crew, 13 a cell, all clean (0 errors, 0 shot clock; interceptions 0.27 a game). Normal holds: 54.8%
  pooled over 24 challenges vs 51.6 (Ch1 56.6, Ch2 51.9, Ch3 58.2, Ch4 52.6). Hard easier: 49.0 vs 40.3, finales
  55.8 vs 37; a no-`READ_HARD` scratch copy reads 43.1 / 41.7, so most of it is the level row (lead / P13-14 call;
  Ch2 Hard stays about 56 without it). Lockbox 11% and Switch 15% hold; Firewall moved to 35% (26 games). Proposals:
  Firewall `min` 4 -> 5 (14.3% on 42 games, exact re-judge), present `challenge_avg` 72 -> 74 (Ch3 N 58 -> 50, H 50
  -> 46). Tried, not proposed: next 75, every `finale_stage_avg` +3 (no effect). `--legendtest` OK
  Lead (P13-21): DONE; both proposals taken at check 2 and on P13-20's build (Firewall 7.7%, Present Normal 50.0%).
  Two cells stay off on Hard: Chapter 3 (52.6% v 40) and Freight (83% v 30): summary Q2 / Q3. Normal for Chapters
  1, 2, 4 was not measured again after `READ_NORMAL`.

**Owner check 2 (numbers)** after wave 6: the owner takes or refuses each retune change.
Done: every change taken (VISION "Phase 13 owner check 2 (numbers)"); applied by the coordinator: quarter-step
`READ_LEGEND`, `READ_HARD` / `READ_LEGEND` off in Legends games, Firewall `min` 5, the Present `challenge_avg` 74.
ratingtest, legendtest, twisttest, readtest, styletest OK. P13-17 / P13-20 rerun the Legends and ramp cells on it.

### Wave 7
- **P13-17** | DONE | Saves and regression | qa | `docs/qa/phase13-saves.md` | plan part 7; every driver clean on
  every level; legacy byte for byte | check 2
  REVIEW (on `d58f5b2`): `--trip-test --target 3` TRIP END on easy / normal / hard / legend `--stars 72`, stop after
  chicago + resume, `--legends-unlock-all --stars 48` (four-era drafts); `--legends-test` normal, hard (84/84, complete)
  and `--legends-test-four`; triptest-data + load, backtest (x2), titletest (x2), startest, cosmetictest, legendtest,
  viewtest, twisttest, ratingtest, readtest, styletest all OK; 0 script errors. Legends Hard reads plain Hard (probe: 0
  of 13 keys off outside the read row; seeded guard-off copy plays another game). Phase 12 saves: P12-27's files
  rebuilt in `b6e087f` byte for byte, `check_fixtures_v6_p12` / `v5` OK, the probe line for line the same in both builds,
  Phase 13 writes only `serial` differently, play-on TRIP END. `--ai-legacy both` seeded = `b6e087f` on easy, normal,
  hard, legend (+ seed 4242). 10 Hard autoplay: 54.3 shots, 57%, 9:38, fouls 2.4, OOB 1.1, OREB 25%, int 1.0 (as
  P13-09). `--anim-test` passes in 4 sheet groups only: P13-B5.
- **P13-B5** | DONE | `--anim-test` on all 352 sheets reaches 12.5 GB and is killed by a ~12.6 GB container limit
  (`_painted` / `_images` in `scripts/anim_test.gd` keep every sheet's pages to the end; clear them per sheet in
  `_check_set()`); workaround `--anim-sheet` groups | gameplay C / tools | `scripts/anim_test.gd` |
  `docs/qa/phase13-saves.md` 7. REVIEW: `_free_sheet_images()` clears `_images` / `_painted` after each sheet's
  checks and images (`_check_v2_id()`, the v1 loop); full run ANIM OK, exit 0, peak RSS 0.50 GB (3:56); every per-sheet
  line, note and warning the same as the 4 groups before the fix, only the sheet count header differs; `--anim-fake-v2`
  output line for line the same; `--anim-shots` images byte for byte the same (4 sheets, 246 files)
- **P13-18** | DONE | Screens | qa | `docs/qa/phase13-screens.md`, `docs/qa/shots/phase13/` | every card with its
  tag, 1280 x 720 and wide | P13-06
  REVIEW (on d58f5b2): 31 shots `p13-18_01..31` at 1280 x 720, 1600 x 720 and 2400 x 1080, right- and left-handed.
  Every lineup / draft (crew, boss and the four LEGENDS rows) / recruit / CREW / Hall detail card shows its tag. Boss
  playstyles are gold (COMMISSIONER, HIGH ALTITUDE, LOW AND SLOW, STORM FRONT, THE CLOSER) and legend types are in
  their chapter color. Nothing clips or overlaps. Points, result, Quick Game and chapter view are OK (no tag by plan).
  `--trip-test --screens` TRIP END 24-0 at 1280 and 2400. `--titletest` DONE (1280, 2400 left), `--backtest` OK. 5
  autoplay + 2 humantest are clean. One bug, P13-B6 (ball call tail, minor, visual). Notes in the doc: Fathers mint chip
  contrast, 8 px COMMISSIONER, CREW list left at 2400 (pre-Phase 13), 4 of 6 New Generation legends SLASHER.
- **P13-B6** | DONE | BALL! bubble clamped at the view edge points its tail at the wrong player | gameplay (drawing)
  | `scripts/ball_call.gd` `_draw()` | the whole sprite is clamped (`BC_EDGE`, `BC_TOP`), so for a caller at or past the
  right edge or at the far sideline the tail lands on a RED defender, empty floor (flat) or his own head; at 1280
  right-handed a right-edge bubble can sit on top of SHOOT. Fix: clamp the body, keep the tail tip at his clamped head
  point (or turn it to the edge when he is off screen); optionally keep out of the A / B rect. Repro and shots
  `docs/qa/shots/phase13/p13-18_25`, `_28`, `_30`, `_31` (`docs/qa/phase13-screens.md`) | P13-24
  REVIEW (on 1f884dc): `ball_call.gd` only, drawing only. The sprite is now the body alone; `_draw()` keeps the tail
  tip on his head point (clamped into the view, so off screen it points at the edge on his side) and draws the tail
  (outline + white, `BC_TAIL_BASE` 7, slid along the body side that faces the tip). `_place_body()`: over him as in the
  art; no room under `BC_TOP` (far sideline, flat top edge) = beside him (`BC_SIDE_GAP` 8 art px); then clamped and
  moved to the nearest spot clear of A / B (`_button_circles()`, touch_controls `a_center()` / `b_center()`, so
  left-handed too; lit ring radii + `BC_BUTTON_GAP`). Looked at 47 `--ballcall-shots` frames (gym 1280 / 1600, right
  and left, flat, `--shots`). After-shots `p13-b6_*.png` (4). 3 autoplay + humantest clean, 0 SCRIPT ERROR.
- **P13-19** | DONE | Docs | coordinator | `CLAUDE.md`, `docs/VISION.md` rows | Phase 13 layout and flags | check 2
  Done: CLAUDE.md gets the read rows (difficulty.gd), "The CPU brain" (reads.gd, styles.gd, ball_call.gd), the
  Phase 13 flags and the new stat bands (55-60 shots at about 55%, 0.5-1 interceptions); VISION check 2 row

### Wave 8
- **P13-20** | DONE | Final QA | qa | `docs/qa/phase13.md` | bands, levels, ramp, challenges on the merged build |
  P13-17, P13-18
  REVIEW (on 06c1fcd, 736 games, 0 script errors, 0 shot clock, every game FINAL exit 0): ratingtest, readtest,
  styletest, legendtest OK; trip-test hard TRIP END 24-16; legends-test hard LEGENDS END 4 x 21/21; full --anim-test
  ANIM OK (238 s, 352 sheets); 2 humantests + xvfb ball call and HUD shots clean (`docs/qa/shots/phase13/p13-20_*`).
  Bands (220 Quick Game): 55.3 shots, 55.0%, 9.3 min, loser 15.9, fouls 2.7, OOB 1.0, OREB 26.5%, int 0.8: PASS.
  Stand-in human: LEGEND 71.0% (100, SE 4.5), Normal 36.0% (100, SE 4.8): PASS. Legends Hard (plain Hard) 42.0% over
  24 challenges (295; P12 40.3), finales 45.8% (48); Present Normal at 74 50.0%; Firewall min 5 7.7% (26); Lockbox 8%,
  Switch 19%: PASS. Ramp upper 46.9% (32; late 43.8, no longer high): PASS. WATCH: ramp lower 56.2% (48), stages 5-8
  79% (+1.9 SE v 50); Chapter 3 Hard 52.6% (+2.2 SE v 40, = its Normal); Freight Hard 83% (10/12). No new bugs.
- **P13-21** | DONE | Phase summary | lead-producer | `docs/phase13-summary.md`, this board | what's new, how to try
  it, known issues, 2-4 questions | P13-20
  Done: `docs/phase13-summary.md` (Q1 trip late stages, Q2 Chapter 3 Hard, Q3 Freight Hard, Q4 Firewall Normal; the
  Phase 12 Q1, Q2, Q4 carried over); the REVIEW rows reviewed and moved to DONE (see "Done" above).
- **P13-22** | DONE | Publish | coordinator | `gh-pages`, `build/release/` | web and APK after a touch check | 2026-12-10 on 6bbd806: Chromium touch check (title, QUICK GAME, a Normal game by joystick and buttons, no console errors), gh-pages published, web ZIP and debug APK in `build/release/` |
  P13-21
- **P13-25** | DONE | Check-in answers applied and measured | qa | `scripts/legends_data.gd`, `scripts/story_text.gd`
  (data only), `docs/qa/phase13-checkin.md` | VISION "Phase 13 check-in (answers)": Q3 a Freight `limit` 7 -> 6 (Hard
  and Normal), Q2 a Stretch race harder (data, `their_target` 9 first), Q1 a 32 more late lower-bound ramp games on
  Normal (no STAGE_AVG change) | P13-21
  REVIEW (`docs/qa/phase13-checkin.md`; 387 games, all FINAL exit 0, 0 script errors, 0 shot clock): Freight `limit`
  6 ("UNDER 6", unlock "Under six"): Hard 58.3% (24; was 83, P12 30), Normal 79.2% (24; P12 65), WATCH. Stretch: 11
  before 9 read Hard 37.5 / Normal 66.7 (48 each), so the pick is 13 before 11 (target 13, `their_target` 11, unlock
  "Thirteen before eleven"): Hard 43.8% / Normal 45.8% (48 each; was 85 / 77). Chapter 3 Hard 43.4% (228: the other 5
  remeasured, 23 more each, pooled with P13-20) vs 40.0. Ramp lower Normal stages 5-8: 13/32 new, 32/56 = 57.1%
  combined vs 50 (+1.1 SE): keep `STAGE_AVG`. legendtest OK, legends-test (Normal and Hard) LEGENDS END. CLAUDE.md
  and legends-plan.md still say Freight 7 / Stretch 11-10 (coordinator)

### Ball call (owner Q3: a wide-open CPU teammate calls for the ball, visual only)
- **P13-23** | DONE | Ball call looks (preview) | art | `tools/art/make_ball_call.py` (new), `docs/art/ball_call_v1.png`
  / `.gif` | 3-4 original looks drawn in the game's style (no new player frames needed unless one look asks for
  it): e.g. a BALL! comic bubble, a raised-hand flash, a team-color pulse ring, an arrow at the screen edge when he
  is off screen; shown over a real game shot; the owner picks one | check 0
  - P13-23 note: preview done, for the owner to pick: A BALL! BUBBLE (comic bubble, BALL! in team color, pops),
    B HAND UP (a raised open-hand glyph overlay that waves, team-color cuff, motion lines), C PULSE RING (team-color
    rings pulse out under his feet, a small arrow bounces over his head), D EDGE TAG + ! (off screen a team-color tag
    with a ball at the screen edge points at him; on screen a round ! badge). Over shot_1 (BLUE) and shot_5 (RED),
    1:1; no game code.
- **P13-24** | DONE | Ball call wired | gameplay | `scripts/fx.gd` or `scripts/player.gd` drawing only, the read
  that he is wide open from `reads.gd` | the owner's pick, only while the human holds the ball, never in the sim;
  shots on gym and NEON DOME, left-handed too | P13-23 picked, P13-07
  - P13-24 note: look A in a new drawing script `scripts/ball_call.gd` (main.gd: one preload and 4 lines adding it to
    the overlay in human games). While the human holds the ball in live play (not going up for a shot, not at the
    line), the most open CPU teammate (`Reads.wide_open()`, the nearest opponent furthest off) gets the BALL! bubble:
    on after `BC_ON_SECS` 0.15 s open, off after `BC_OFF_SECS` 0.25 s closed (0.1 s shrink), gone at once when the
    human lets go. Sprite built in code from the preview's pixel recipe (5 x 7 font, 3 screen px per art px, team color),
    pop 0.3 -> 1.25 -> 1 in 0.25 s with pop ticks, 1 px bob; kept inside the view, under the score bar and pause
    button (an off-screen mate's bubble sits at the edge on his side). No sound. Stats `ball_calls`. Test only:
    `--ballcall-shots DIR`. Seeded `--humantest` and `--autoplay` the same as f095861 apart from the new key. Shots
    `docs/qa/shots/phase13/p13-24_*.png`.

## Parallel plan (never two tasks on the same file in one wave; at most 3 agent tasks a wave)
| Wave | Tasks | Files | Notes |
|---|---|---|---|
| 1 | P13-01 (A), P13-02 (qa), P13-03 (B) | styles.gd, cities.gd keys, main.gd flags / docs / reads.gd | after check 0 |
| 2 | P13-04 (A), P13-05 (B), P13-06 (C) | player.gd / defense.gd, main.gd tick / lineup, draft, recruit, title, hall | |
| 3 | P13-07 (A), P13-08 (B), P13-09 (qa) | player.gd / difficulty.gd, ratings.gd / docs | |
| 4 | P13-10 (A), P13-11 (B) | player.gd, defense.gd / era_teams.gd, legends.gd self tests | |
| 5 | P13-12 (A), P13-13 (qa) | player.gd, defense.gd / docs | then **owner check 1** |
| 6 | P13-14, P13-15, P13-16 (qa x3) | difficulty.gd + styles.gd numbers / cities.gd STAGE_AVG / legends_data.gd numbers | then **owner check 2** |
| 7 | P13-17, P13-18 (qa), P13-19 (coordinator) | docs / docs / CLAUDE.md | |
| 8 | P13-20 (qa), then P13-21 (lead), P13-22 (coordinator) | docs / docs / build output | |

Chains: `player.gd` P13-04 -> P13-07 -> P13-10 -> P13-12; `defense.gd` P13-05 -> P13-10 -> P13-12; `main.gd`
P13-01 -> P13-05; `difficulty.gd` P13-08 -> P13-14; `styles.gd` P13-01 -> P13-14; `cities.gd` P13-01 -> P13-15.
Each task is merged before the next one on its chain starts.

## Open questions for the owner
- (Answered: owner check 0, VISION "Phase 13 plan answers"; checks 1 and 2 in their VISION rows.)
- Phase 13 check-in (`docs/phase13-summary.md` "Open for the owner"): Q1 the last four trip cities on Normal with a
  weak crew (measure 32 more games, lower Seattle / LA / NY by 2, or keep), Q2 Chapter 3 on Hard (a harder Stretch
  race, a Hard-only change, or keep), Q3 Freight on Hard (hold under 6, keep, or Hard only), Q4 Firewall on Normal
  (keep, more touches for "you", or back to 4).
- Still open from Phase 12 (`docs/phase12-summary.md`): Q1 how Chapter 4 feels, Q2 Overclock's leg braces, Q4 keep or
  retire `--legends-test-four`.
