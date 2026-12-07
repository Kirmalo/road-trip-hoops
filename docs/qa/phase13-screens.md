# P13-18 Screens QA (Phase 13, basketball intelligence: card tags and the ball call)

- Build tested: `d58f5b2` ("Owner check 2: quarter-step LEGEND row, ..."). Godot 4.3.stable, Linux, xvfb +
  `--rendering-driver opengl3`, `--fixed-fps 60`. Sizes: 1280 x 720, 1600 x 720 and 2400 x 1080.
- Isolation: two `git archive` copies of `d58f5b2`, each with its own `config/name`, `XDG_DATA_HOME` / `HOME` and a
  private `/tmp`. At most 2 of my Godot processes ran at once. A test-only screenshot probe autoload was added to the
  scratch copies only (never the repo). It holds the test driver while it shoots, scrolls the draft to each LEGENDS row,
  and runs short tours: open a screen, scroll its list, load the test trip save with saving off and open the lineup at a
  boss game. The CREW and boss-lineup shots read the save that trA's finished `--trip-test` left behind (14 players: 4
  drafted legends, Mayor, 6 recruits). The chapter views read a seeded `legends_test.json` (11 legends unlocked, intros
  marked seen, so the view shows instead of the intro scene).
- Game code: not changed. Shots: `docs/qa/shots/phase13/p13-18_01..31_*.png` (31 files, next to P13-06's and P13-24's
  10).

## Runs

| Run | Result |
|---|---|
| `--import` (both copies) | clean, no script errors |
| trA: `--trip-test --target 3 --screens --legends-unlock-all --stars 72 --right-handed` (1280) | TRIP END 24-0, 25 games, 121 screens, 1 replay, no script errors |
| trB: the same at 2400 x 1080 `--left-handed` | TRIP END 24-0, no script errors |
| ttA: `--titletest --legends-unlock-all --stars 72 --right-handed` (1280) | TITLE TEST FAILED: 3 errors, all LEFT-HANDED ("did not turn on", "did not reach the game", "touch controls are not left-handed"). My mistake: `--right-handed` overrides the setting, so the test's LEFT-HANDED toggle can't take effect. Not a game bug. |
| ttA2: the same without `--right-handed` (1280) | TITLE TEST DONE; era order courts [era_grand, era_fathers, era_present, era_next] |
| ttB: `--titletest --legends-unlock-all --stars 72 --left-handed` (2400 x 1080) | TITLE TEST DONE |
| `--menushot --target 3 --legends-unlock-all`: `new_generation,county_line --court era_next` (1280), `fathers,new_generation --court era_fathers` (2400) | both panels saved, OK |
| `--shots`: 1280 right, 1280 left, 2400 left | 3 frames each, OK |
| `--humantest --ballcall-shots`: gym 1280 right; NEON DOME `--unlock-all` 1280 left; gym 1600 x 720 left; `--view flat` 1280 right | 3 `BALLCALL SHOT` lines each, every run quit on its own |
| Probe tours: Legends timeline, chapter views (grand, present, next), Hall details (Glitch, Halfcourt, Steeple, Deep End, Firewall, Rooftop, Overclock), CREW (top and scrolled), lineups at Denver 3 / Seattle 3 / New York final and scrolled to the bench, the draft after the trip (14 crews, 57 players): at 1280 and at 2400 x 1080 left-handed | all shot, no script errors from the game |
| `--backtest --stars 72` (headless) | BACKTEST OK |
| 5 `--autoplay`, 2 `--humantest` (headless, Hard, Kings vs Runners) | all ended, no script errors (table below) |

The only engine errors in the logs are xvfb's ALSA / dummy-audio lines.

## Autoplay / humantest stats (sanity only; this task changes no sim)

| Stat | Mean (5 autoplay) | Range | Target (CLAUDE.md) | |
|---|---|---|---|---|
| Final | BLUE 3, RED 2 | 21-14, 21-19, 19-21, 19-21, 21-17 | 21-x, loser 12-20 | PASS (loser 17.6) |
| Game length | 9:43 | 8:55 - 10:40 | 7-11 min | PASS |
| Shots | 55.8 | 52 - 61 | 55-90 | PASS (low end) |
| Make rate | 56.3% | 53.3% - 59.6% | about 50% | note: high, as in the P13-05 numbers on BOARD (53.7%) |
| Fouls | 3.6 | 2 - 5 | 1-5 | PASS |
| Out of bounds | 1.0 | 0 - 3 | 1-2 | PASS |
| Interceptions | 0.8 | 0 - 2 | few | PASS |
| Shot-clock violations | 0 | 0 | few | PASS |
| Side switches | 1 | 1 | 1 | PASS |
| Offensive rebounds | 31.2% | 28.6% - 34.6% | about 25% | note: high side (BOARD P13-05: 29%) |

Humantest: 21-14 (7:48, 58 shots, 2 fouls, 29 `ball_calls`) and 21-11 (6:47, 52 shots, 3 fouls, 24 `ball_calls`).
The ball call triggers in human games and never in autoplay (`ball_calls` 0 in all 5). Five games say nothing about
balance. FG% and OREB are for P13-20 to judge on the full sample.

## Shots and checks

Every card checked shows its tag: a type chip (white on the type's color), a boss's playstyle (gold on dark) or a
legend's type in his chapter's color under the LEGEND tag. The plan (`docs/ai-plan.md` part 5) puts tags only on the
lineup, draft, recruit, CREW and Hall detail. The points, result, Quick Game and chapter view screens carry no tag by
design, and none appears there.

| # | File | Size | What it shows | Result |
|---|---|---|---|---|
| 1 | `p13-18_01_lineup.png` | 1280 | NY semifinal lineup: SHOOTER / PLAYMAKER / POST chips, LEGEND + type + DRAFTED stacks on Overclock, Deep End and Rooftop, opponents' chips in the side panel | OK. Note A (Rooftop's mint chip) |
| 2 | `p13-18_02_lineup_boss.png` | 1280 | Denver game 3: side panel RIDGE "BOSS all-around boss" with HIGH ALTITUDE in gold | OK |
| 3 | `p13-18_03_lineup_final.png` | 1280 | NY final: KING with THE CLOSER; Rooftop's long role shrinks and fits beside his "2" badge | OK |
| 4 | `p13-18_04_lineup_bench.png` | 1280 | Lineup scrolled to the bench: six recruits, each with a chip, no overlap with the name or role | OK |
| 5 | `p13-18_05_lineup_wide.png` | 2400 x 1080 | NY semifinal, the 1280 box centered, the three stacked chips clear of the portrait and the stats | OK |
| 6 | `p13-18_06_lineup_boss_wide.png` | 2400 x 1080 | Denver 3 at 2400: HIGH ALTITUDE in full in the side panel | OK |
| 7 | `p13-18_07_draft_crews.png` | 1280 | Draft after the trip, COUNTY LINE row: chip under the role on each card, "ALL 4 SLOTS FILLED" | OK |
| 8 | `p13-18_08_draft_boss_wide.png` | 2400 x 1080 | RIVERSIDE SOUL row: SMOKE with BOSS and LOW AND SLOW, the other three with type chips | OK |
| 9 | `p13-18_09_draft_legends_next.png` | 1280 | The NEW GENERATION LEGENDS row: six chips on the chapter's #466e14 | OK. Note B (4 of 6 are SLASHER) |
| 10 | `p13-18_10_draft_legends_fathers_wide.png` | 2400 x 1080 | The FATHERS row: chips on the Fathers mint | OK. Note A |
| 11 | `p13-18_11_draft_join.png` | 1280 | Overclock's joining line over the draft | OK |
| 12 | `p13-18_12_recruit.png` | 1280 | Recruit: SHOOTER, POST, and COMMISSIONER (gold) on the bottom edge of each portrait | OK |
| 13 | `p13-18_13_recruit_wide.png` | 2400 x 1080 | The same at 2400 | OK |
| 14 | `p13-18_14_crew.png` | 1280 | CREW after the trip: STYLE column, legend chips in their chapter colors, PTS / DRAFTED column, long names and roles shrunk | OK. Note C |
| 15 | `p13-18_15_crew_scrolled.png` | 1280 | CREW scrolled: Mayor's COMMISSIONER, the recruits' chips, the columns still lined up | OK. Note C |
| 16 | `p13-18_16_crew_wide.png` | 2400 x 1080 | CREW at 2400 | OK. Note D |
| 17 | `p13-18_17_points.png` | 1280 | STAT POINTS (no cards, no tag by plan) | OK |
| 18 | `p13-18_18_result.png` | 1280 | Result of a decided game: score, points line, stars, box score | OK |
| 19 | `p13-18_19_hall.png` | 1280 | Hall detail GLITCH: "STYLE" and the SLASHER chip under the archetype, perk line fits | OK |
| 20 | `p13-18_20_hall_wide.png` | 2400 x 1080 | Hall detail FIREWALL: STYLE LOCKDOWN, all text inside the panel | OK |
| 21 | `p13-18_21_chapter_next.png` | 1280 | Chapter 4 view: 3 cards, 3 silhouettes, the finale locked, YOUR CREW Deuce / Overclock / Mayor | OK (no tags here, by plan) |
| 22 | `p13-18_22_chapter_grand_wide.png` | 2400 x 1080 | Chapter 1 view, all 6 beaten, the finale OPEN, PLAY FINALE | OK |
| 23 | `p13-18_23_quick.png` | 1280 | Quick Game panel: THE NEW GENERATION v COUNTY LINE on NEON DOME, the FAST BREAK line | OK |
| 24 | `p13-18_24_quick_wide.png` | 2400 x 1080 | Quick Game panel at 2400 with LEGEND | OK |
| 25 | `p13-18_25_game_bubble_edge.png` | 1280 right | `--shots` frame 900: the BALL! bubble pinned to the right edge for an off-screen mate; its tail touches the top of SHOOT | **P13-B5** |
| 26 | `p13-18_26_game_left.png` | 1280 left | The same frame left-handed: SHOOT / PASS bottom left, the joystick ring on the right, the HUD clear | OK |
| 27 | `p13-18_27_game_wide_left.png` | 2400 x 1080 left | `--shots` at 2400 left-handed: HUD at the corners, buttons clear of the action | OK |
| 28 | `p13-18_28_ballcall_gym.png` | 1280 right | Ball call on gym: the mate is at the right edge behind a defender; the clamped bubble's tail points at a RED player | **P13-B5** |
| 29 | `p13-18_29_ballcall_neon_left.png` | 1280 left | Ball call on NEON DOME left-handed: bubble over the caller's head, under the score bar, clear of the buttons | OK |
| 30 | `p13-18_30_ballcall_1600_left.png` | 1600 x 720 left | Caller at the right edge; the bubble is clamped left and its tail lands on a RED defender's head | **P13-B5** |
| 31 | `p13-18_31_ballcall_flat.png` | 1280 flat | Flat view: caller at the top edge, bubble pushed down by `BC_TOP`; the tail points at empty floor | **P13-B5** |

Also looked at but not kept: every trip screen of trA / trB (title, locker, story, map, bracket, every lineup's side
panel at all 16 lineups), all titletest and menushot images, the Legends timeline, the other Hall details (Halfcourt,
Steeple, Deep End, Rooftop, Overclock from CREW), the Chapter 3 view, the other ball-call frames. In bcBL shot 3 the far-side
`BC_TOP` clamp also pushes the bubble onto the caller's head (part of P13-B5).

### Notes (no bug filed)

- **A. Fathers mint chips.** The Fathers `ui_color` mint (92, 199, 161) behind white chip text is about 2:1 contrast.
  The dark outline keeps SLASHER / SHOOTER readable at 1280 (shots 1, 10). The LEGEND tag on the same mint (gold text,
  from Phase 10) is the weaker of the two. Suggestion if the owner finds it faint: dark text on light chapter colors
  (`Styles.tag_color()` users pick the text color by luminance).
- **B. Legend types.** Four of the six New Generation legends read as SLASHER (Overclock, Long Shadow, Glitch,
  Updraft), from the shape rule (plan 2.4). Rooftop and Ankles in the Fathers row too. Not a screen fault. It is
  something the owner may notice ("seven-foot rim runner" and "trick handler" as SLASHER).
- **C. Small chip text.** COMMISSIONER (12 letters) shrinks to about 8 px cap height in the CREW STYLE column and on
  lineup cards at 1280 (shot 15). It is legible but the smallest text in the game. HIGH ALTITUDE / LOW AND SLOW have
  more room in the side panel and draft and look fine. A wider chip in the CREW column (`STAT_W` is already 112) would
  help, if the owner wants it.
- **D. CREW at 2400.** The 1240-wide list stays left with its scrollbar, leaving an empty band on the right. BACK and
  HALL OF LEGENDS sit at the screen corners (shot 16). The layout is the same as before Phase 13 (the list is placed
  in 1280 box coordinates on a full-width root), so this is not a Phase 13 regression. Cosmetic only.

## Bugs

- **P13-B5** (minor, visual, `scripts/ball_call.gd` `_draw()`): the BALL! bubble is clamped inside the view
  (`BC_EDGE` 6, `BC_TOP` 90) as one rigid sprite, so its tail moves away from the caller.
  - Steps: `xvfb-run -a -s "-screen 0 1600x720x24" godot --path . --rendering-driver opengl3 --resolution 1600x720
    --fixed-fps 60 -- --humantest --ballcall-shots DIR --court gym --left-handed` (shot 1). Or `--shots` at 1280 frame
    900, or `--humantest --ballcall-shots DIR --view flat` (shot 2).
  - Expected: the tail points at the teammate calling for the ball, or at the screen edge on his side when he is off
    screen, and the bubble stays clear of the A button.
  - Actual: when the caller is at or past the right edge, or at the far sideline, the clamped bubble's tail lands on
    whoever stands there. That is often a RED defender (shots 28, 30), empty floor in the flat view (31), or the
    caller's own head (bcBL 3). At 1280 right-handed, a right-edge bubble at the caller's height can sit on the top
    of SHOOT (shot 25: bubble y 425-515, SHOOT's top at 515).
  - Suggested fix: clamp the body, but keep the tail tip at the caller's clamped head point (slide the tail along the
    body's bottom edge, or turn it toward the edge when he is off screen). Optionally keep the bubble out of the A / B
    buttons' rect. Drawing only; no sim change.

## Suggested tuning

None. This task measures screens. The FG% (56%) and OREB (31%) of these 5 games are for P13-20's full sample.
