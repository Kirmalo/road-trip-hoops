# Phase 13 plan: basketball intelligence

Planning document (lead-producer, 2026-11-29). It follows the owner's VISION row "Phase 13 basketball intelligence
(answers)". Those answers are decided and are not reopened here:
- smarter CPU decisions for everyone, **and** per-player styles on top;
- each boss gets a unique playstyle, style only (no signature move, no new art);
- every other player has one of six fixed types: SLASHER, SHOOTER, PLAYMAKER, POST, LOCKDOWN, ALL-AROUND, from his
  role and stats, kept for good (points only make him better at it);
- a short tag on player cards (lineup, draft, recruit, CREW); a boss shows his playstyle name;
- it applies to opponent CPUs, your CPU teammates (a drafted boss plays his playstyle for you), Quick Game and
  Legends (legends keep their signatures; their style comes from their shape);
- difficulty is retuned to today's win rates: smarter, not harder.

Everything else below (the keys, the numbers, the names, the type of each player) is a **first draft for the owner
to approve** before any code. Part 9 asks the questions VISION leaves open. No game code has changed.

## 1. What the CPU reads today, and what it should read

### 1.1 Today (Phase 12 code)

**The ball handler** (`scripts/player.gd` `handler_ai()`, line 2422) decides every 0.3-0.5 s
(`CPU_DECIDE_MIN/MAX`, lines 408-409). Each decision walks one fixed chain of rolls (lines 2500-2556):
1. inside 4.5 ft: shoot (`CPU_FINISH_FT`);
2. shot clock under 4 s: shoot from anywhere inside 32 ft (`CPU_CLOCK_SHOOT`, lines 410-411);
3. a lob to a cutter at 15% (`CPU_LOB_CHANCE`, line 469);
4. signature shots (pop, hook, fadeaway);
5. a crossover at 4% when a man is close in front and the lane is shut (`CPU_CROSS_CHANCE`, line 290);
6. a pump fake at 4% (`CPU_PUMP_CHANCE`, line 321);
7. a pull-up from 12-22 ft at 20% with 3 ft of room (`CPU_PULLUP_*`, lines 421-424);
8. a 2 (beyond the arc) at **90%** whenever he is set beyond the arc with 3 ft of room (`CPU_THREE_*`, lines
   425-427);
9. a kick-out at 60% to a teammate beyond the arc who is 4.5 ft open with a clear lane (`CPU_KICK_*`, lines
   430-434, `try_cpu_kickout()` line 2671);
10. a "good shot" at 50% when his make chance is over 40% and he is 4 ft open (`CPU_GOOD_SHOT_*`, lines 412-414);
11. an "open shot" at 30% when he is 6 ft open inside 26 ft (`CPU_OPEN_SHOT_*`, lines 415-417);
12. else a pass at 15% to the teammate with the most room, if he has 2 ft more room than me (`CPU_PASS_*`, lines
    418-419; this pass has **no** lane check, line 2545-2556).

He always drives at the rim (line 2443), sidesteps a man in front, and sprints when the lane is open
(`lane_open()`, line 2745: no opponent in a 5 ft corridor). He reads one number for "open": the distance to the
**nearest** opponent (`main.gd` `openness()`, line 1267). He never reads the score, the game point, who is
guarding whom, a rim protector, or how good a teammate's shot would be (only how much room he has).

**Off the ball** (`offball_ai()`, line 2387): every 2.5-5 s he moves to a random free spot of nine (`SPOTS`, line
549), or cuts to the rim at 8% (`try_cpu_cut()`, line 2647, `CPU_CUT_CHANCE` line 465). He steps away from the
ball handler (line 2411) and sprints on a fast break when at most one opponent is ahead (line 2417). He does not
read his man, spacing, or a drive.

**Transition** (`handler_ai()` line 2427): a fast break is "at most one opponent ahead and over 20 ft out"
(`CPU_BREAK_FT`, line 361). There is no count of numbers (2-on-1, 3-on-2) and no "pull it out and set up".

**Defense** (`scripts/defense.gd` `cpu_update()`, line 123) is pure man-to-man by slot: player i always guards
player i (line 125). He stays 2.5 ft off the ball handler and 5.5 ft off an off-ball man on the hoop side
(`GAP_BALL_FT`, `GAP_FT`, lines 10-11), leans 15% toward the ball (`HELP_SIDE`, line 13, applied line 144), waits
6 ft past half court (line 140), and sprints when his man is 4 ft closer to the hoop, only in the frontcourt
(line 148). Pokes (line 199), crossover reads (line 167) and block jumps (line 253) are timing rolls. There is **no**
help on a drive, no rotation, no closeout (a defender who is far from a catch just walks back at his normal pace),
no sagging off a non-shooter and no tighter guarding of a shooter.

**Styles today** (`scripts/ratings.gd` `STYLES`, lines 41-60) are three team tables (`inside`, `outside`,
`balanced`) of multipliers on seven keys (`three_chance`, `pullup_chance`, `lob_chance`, `cut_chance`,
`kick_chance`, `poke_chance`, `help_side`). They act through `Difficulty.value()` (`scripts/difficulty.gd` lines
126-132) for **team 1 only** (`STYLE_TEAM`, line 121). So your own CPU teammates never have a style, and inside a
crew everyone plays the same.

**Players** (`scripts/cities.gd` `PLAYERS`, lines 197-457): 47 players. Each has a `role` text and a `tier`.
The 8 bosses (MAYOR, BIG LOU, SMOKE, GATOR, RIDGE, DOWNPOUR, SUNSET and KING) all have the role "all-around boss" (KING:
"champion boss") and **flat ratings** (`TIER.boss` is +20 on every stat, `spec` empty, line 38). So today the bosses
differ only by their steal and block bias. Legends (`scripts/legends_data.gd` `LEGENDS`, lines 193-566) each have a
`shape` (five offsets that sum to 0) and a signature move.

### 1.2 What it should read (the read layer)

One small layer of **reads** that every CPU player uses, on both teams. Each read is a number from positions, the
clocks and the ratings. It doesn't roll. The decisions still roll (`game.rng`), but with better odds.

| Read | What it is | Used by |
|---|---|---|
| Shot value | Expected points of a shot from here, now: `main.shot_probability(p, READ_QUALITY)` (line 1280: distance, contest, twist, perk, rating) x the points it is worth **to this game** (see "need") | the handler: shoot or not; a teammate's value as a pass target |
| Need | Points to win (`target - my score`) and the other team's. At need 1, a 2 is worth 1 (no reason to shoot from deep). At need 2, a 2 wins the game. When the other team needs 1, defense plays safe (no gambling pokes) | shot value, pokes |
| Clock urgency | The shot clock left as a share of its length (`main.shot_clock_length()`, line 809, so Memphis's 18 s counts). Early: only good shots. Late: the bar drops step by step instead of today's one jump at 4 s | the shot bar |
| Pass value | A teammate's shot value at his spot x how safe the pass is (the nearest opponent to the pass line, like `pass_lane_clear()` line 2690, but as a 0-1 number) x his usage | the handler: pass or not, and to whom |
| Drive lane | `lane_open()` plus the **rim protector**: the opponent nearest the rim inside 8 ft and his block rating. A drive at a big who waits at the rim is worth less | drive or settle; kick-out |
| Numbers | In transition: our players ahead of the ball vs their players back | push or pull it out |
| Drive threat (defense) | The ball handler inside 16 ft of the rim, past his man (closer to the hoop) or with an open lane | who helps |
| Man threat (defense) | How dangerous my man is from where he stands: a shooter beyond the arc is a threat, a POST beyond the arc is not | gap and closeout |

What the decisions do with the reads:
1. **Takes good shots, avoids bad ones.** The chain above stays (its order and its rolls), but a jumper must clear
   a **shot bar**: shot value >= `READ_SHOOT_EV` x the player's `selectivity` x the clock urgency. A shot under the
   bar early in the clock is skipped (counted `read_vetoes_t<team>`). The hard floors of today stay (the 3 ft of
   room for a 2, and so on). Rim moves (dunks, layups, `CPU_FINISH_FT`) and signature shots are never vetoed.
2. **Reads the open teammate.** Before shooting, he compares his shot value with the best pass value. If a
   teammate's is clearly better (`READ_PASS_EDGE`) and the pass is safe, he passes instead, at his `pass_chance`.
   The old 15% pass (step 12) gets a lane check and picks by pass value, not by room.
3. **Attacks the right way.** A drive at a waiting rim protector with no beat is worth less: he settles for the
   pull-up, the kick-out or a reset (back to the top and swing it) when the shot clock allows.
4. **Plays the game state.** At game point he goes for the surest point (a rim move or the best open look). At
   need 2 a 2 ends it, and a SHOOTER looks for it. Late in the clock the bar drops, so a contested shot comes only
   when nothing else is there.
5. **Transition.** With more men ahead than they have back, he pushes (sprint, early shot). With no edge and plenty
   of clock, he slows down in the frontcourt and sets up. Off the ball: the wings run wide lanes, a POST trails.
6. **Off the ball.** He picks a spot his type likes that is open and not in the handler's way. When the handler
   drives, a shooter on that side **drifts** to the open corner or wing (relocate). When his man watches the ball
   (6 ft off and closer to the ball than to him), he cuts back door more often.
7. **Help defense and rotations.** Once per `READ_TICK` (0.2 s) each team makes a small **defense plan**: if there
   is a drive threat, the best-placed off-ball defender **helps** (steps onto the handler's line to the rim,
   `READ_HELP_DEPTH` ft out, for up to `READ_HELP_TIME` s), and the third defender **splits** the two open men. No
   switches: each defender goes back to his own man (slot man-to-man stays, so the `guard_contest_bonus` perk,
   `main.gd` line 1380, and the challenges keep working).
8. **Closeouts.** When a man catches the ball with his defender far away (the helper, a beaten man), that defender
   sprints back, then **chops his steps** inside `READ_CLOSEOUT_BRAKE_FT` (slower, under control). A short, hard
   closeout to a SHOOTER; he stays back further from a SLASHER (to stop the drive). This works with today's late
   contest rule (`CLOSEOUT_GRACE`, player.gd line 449): a quicker closeout means a fuller contest.
9. **Gap by threat.** Off-ball gaps follow the man threat: tighter on a shooter beyond the arc, looser on a big
   standing out there.
10. **Transition defense.** For a few seconds after the other team gets the ball, a defender whose man is ahead of
    him sprints back in the backcourt too (today only in the frontcourt, line 148). The defender nearest the rim
    "stops the ball" on a 2-on-1, then finds his man.
11. **Smarter pokes.** Fewer gambles when he is the last man back or the other team is at game point; more against
    a handler in a crossover with a teammate behind him (today: `_poke_gap`, line 233).

### 1.3 Tuning constants (starting values; at the top of the scripts that use them)

| Constant | Start | Where | What |
|---|---|---|---|
| `READ_QUALITY` | 1.15 | reads.gd | the shot quality the read assumes (the middle of `CPU_SHOT_QUALITY_MIN/MAX` 1.05-1.25) |
| `READ_SHOOT_EV` | 0.55 | reads.gd | the shot bar in points (an open 15 ft jumper is about 0.56, a tight-contested one 0.38, an open 2 at 24 ft about 0.97) |
| `READ_LATE_MULT` | 0.4 | reads.gd | the bar x this at 4 s left (it falls in steps from `READ_BAR_FROM` 0.5 of the clock) |
| `READ_PASS_EDGE` | 0.25 | reads.gd | a pass must be worth 25% more than my shot |
| `READ_PASS_COST` | 0.05 | reads.gd | points a pass costs (time, a catch) |
| `READ_RIM_GUARD_FT` | 8.0 | reads.gd | a rim protector stands this close to the rim |
| `READ_TICK` | 0.2 | main.gd | seconds between team defense plans |
| `READ_HELP_FT` | 16.0 | defense.gd | a drive inside this is a threat |
| `READ_HELP_DEPTH` | 5.0 | defense.gd | the helper's spot, ft out from the rim on the drive line |
| `READ_HELP_TIME` | 1.2 | defense.gd | the longest help before he goes back |
| `READ_CLOSEOUT_BRAKE_FT` | 6.0 | defense.gd | he chops his steps inside this |
| `READ_CLOSEOUT_CHOP` | 0.75 | defense.gd | speed x this while chopping |
| `READ_TRANSITION_T` | 4.0 | defense.gd | seconds after a change of ball that the backcourt sprint back is on |
| `READ_VETO_CLOCK` | 6.0 | player.gd | under this many seconds left, nothing is vetoed |

### 1.4 How it stays deterministic and cheap

- **Deterministic.** The reads are plain math on positions, ratings and clocks. The only randomness stays the
  game's one `game.rng` (`main.gd` line 304), drawn in a fixed order: team 0 then team 1, players by index. The
  team plan runs at a fixed point of `_physics_process()` (line 2045), before the players move. Timers count sim
  time. Ties break by player index. No wall clock, no unordered loops. A seeded game repeats exactly.
- **Today's game stays one switch away.** Every hook has a "legacy" path that is exactly today's code and draws no
  extra roll. A test flag `--ai-legacy both|blue|red|<slots>` turns the read layer, the types and the playstyles off
  for those players. With `--ai-legacy both`, seeded `--autoplay` must match `docs/qa/phase12.md` byte for byte
  (the guard that no hook leaks).
- **Cheap on the tablet.** Nothing new runs per frame per player except reading a cached plan. The handler's read
  runs only at his decision tick (every 0.3-0.5 s): 3 shot values, 2 pass lanes x 3 opponents, 1 drive lane. That is
  under 50 vector operations. The team plan runs every 0.2 s: 3 x 3 distances per team. Spot picks run every 2.5-5
  s: 9 spots x 3 opponents. No new nodes, no per-frame allocations (member arrays reused). A test flag `--ai-cost`
  prints the time spent in the AI per second of play; the web build's `--fps` must not drop.
- **Side-effect free.** `shot_probability()` is already called by the handler every decision (line 2497); P13-03
  checks that it logs nothing and changes nothing when called for a teammate, else it adds a quiet twin.

## 2. Per-player styles: the six types

The style moves from the team to the player. Each player has one type (fixed, data). A type is a table of
tendency keys. 1.0 (or 0) is today's value. The team style can stay on top as a crew lean (question Q2).

### 2.1 The tendency keys

Two kinds of key:
- **x** keys multiply today's constant at its point of use (1.0 = today).
- **=** keys switch on a behavior that doesn't exist today (0 or empty = off = today).

| Key | Kind | Today's value (file:line) | What it moves |
|---|---|---|---|
| `three_chance` | x | `CPU_THREE_CHANCE` 0.9 (player.gd:427) | 2s off the dribble |
| `pullup_chance` | x | `CPU_PULLUP_CHANCE` 0.2 (player.gd:424) | mid-range pull-ups |
| `drive` | x | the read's drive value | how much he wants the rim |
| `layup_chance` | x | `CPU_LAYUP_CHANCE` 0.45 / `_OPEN_` 0.15 (player.gd:403-404) | layup (finesse) vs keep going for the dunk (power) |
| `cross_chance` | x | `CPU_CROSS_CHANCE` 0.04 (player.gd:290) | crossovers |
| `pump_chance` | x | `CPU_PUMP_CHANCE` 0.04 (player.gd:321) | pump fakes |
| `pass_chance` | x | `CPU_PASS_CHANCE` 0.15 (player.gd:418) + the read's pass roll | how often he gives it up |
| `kick_chance` | x | `CPU_KICK_CHANCE` 0.6 (player.gd:434) | kick-outs on a drive |
| `lob_chance` | x | `CPU_LOB_CHANCE` 0.15 (player.gd:469) | lobs to cutters (as the passer) |
| `selectivity` | x | the read's `READ_SHOOT_EV` | the shot bar: over 1 picky, under 1 a gunner |
| `usage` | x | the read's pass value | how much his teammates look for him |
| `tempo` | x | `CPU_BREAK_FT` 20 (player.gd:361) and the push read | how hard he pushes in transition |
| `cut_chance` | x | `CPU_CUT_CHANCE` 0.08 (player.gd:465) | cuts to the rim |
| `relocate` | x | the read's drift | drifting to the open spot on a drive |
| `spots` | = | any free spot (`SPOTS`, player.gd:549) | the spots he likes (0 top, 1-2 wings, 3-4 corners, 5-6 blocks, 7-8 elbows) |
| `post_up` | = | none | on a catch inside 14 ft with his man on him: back him down (slow, ball shielded) for up to `POST_BACKDOWN_T` 1.5 s, then a close shot. Uses today's dribble and shot frames |
| `crash` | = | `REB_SHOOTER_CRASH` 0.15, shooters only (main.gd:228) | chance he crashes the offensive glass on a teammate's miss |
| `leak` | = | none | chance he leaks out early on his team's defensive rebound |
| `poke_chance` | x | `CPU_POKE_CHANCE` 0.3 (defense.gd:21) | pokes at the ball |
| `help_side` | x | `HELP_SIDE` 0.15 (defense.gd:13) | off-ball lean toward the ball |
| `on_ball_gap` | x | `GAP_BALL_FT` 2.5 (defense.gd:11) | how tight on the ball (under 1 = tighter) |
| `sag` | x | `GAP_FT` 5.5 (defense.gd:10) | off-ball gap |
| `help` | x | the read's helper pick | how willing he is to be the helper |
| `closeout` | x | `READ_CLOSEOUT_*` | how hard he closes out |
| `deny` | = | none | how far he leans into his man's passing lane (more pick-offs) |
| `jump_chance` | x | `CPU_JUMP_CHANCE` 0.5 (defense.gd:84) | goes up at rim moves |
| `jumper_jump_chance` | x | `CPU_JUMPER_JUMP_CHANCE` 0.2 (defense.gd:85) | goes up at jumpers |
| `fake_bite` | x | `CPU_FAKE_BITE` 0.35 (defense.gd:87) | bites on pump fakes |

The boss-only keys (part 3) are also = keys: `patience`, `deep_ft`, `clutch`, `press`, `rim_anchor`, `grudge`,
`burst`, `motor`.

### 2.2 The six types (starting values; blank = 1.0, or 0 for an = key)

The tables trade. A type does more of one thing and less of another, so no type is simply stronger (QA checks this,
part 6). ALL-AROUND is the empty table: today's tendencies plus the read layer.

| Key | SLASHER | SHOOTER | PLAYMAKER | POST | LOCKDOWN | ALL-AROUND |
|---|---|---|---|---|---|---|
| `three_chance` | 0.6 | 1.25 | 0.9 | 0.25 | 0.85 | |
| `pullup_chance` | 0.8 | 1.4 | | 0.6 | 0.9 | |
| `drive` | 1.4 | 0.7 | | 0.8 | 0.9 | |
| `layup_chance` | | 1.2 | 1.2 | 0.7 | | |
| `cross_chance` | 1.6 | 0.8 | 1.3 | 0.4 | 0.8 | |
| `pump_chance` | 0.8 | 1.5 | | 1.3 | | |
| `pass_chance` | 0.8 | 0.9 | 1.8 | 0.9 | 1.1 | |
| `kick_chance` | | 0.8 | 1.4 | 1.2 | | |
| `lob_chance` | | 0.8 | 1.6 | 0.7 | | |
| `selectivity` | 0.95 | | 1.2 | 1.05 | 1.15 | |
| `usage` | 1.1 | 1.15 | 0.9 | 1.05 | 0.8 | |
| `tempo` | 1.2 | | 1.15 | 0.85 | | |
| `cut_chance` | 1.6 | 0.5 | 0.8 | 1.3 | 1.1 | |
| `relocate` | 0.8 | 1.6 | | 0.5 | | |
| `spots` | wings, elbows | corners, wings | top, wings | blocks, elbows | | |
| `post_up` | | | | 0.35 | | |
| `crash` | 0.05 | | | 0.25 | 0.05 | |
| `leak` | 0.1 | | 0.05 | | | |
| `poke_chance` | 1.1 | 0.9 | 1.2 | 0.7 | 1.25 | |
| `help_side` | | 0.8 | | 1.3 | 1.1 | |
| `on_ball_gap` | | 1.05 | 0.95 | 1.1 | 0.85 | |
| `sag` | | | | 1.2 | 0.9 | |
| `help` | 0.9 | 0.8 | | 1.4 | 1.2 | |
| `closeout` | | 0.9 | | 0.8 | 1.3 | |
| `deny` | | | 0.15 | | 0.3 | |
| `jump_chance` | | 0.9 | 0.9 | 1.25 | 1.1 | |
| `jumper_jump_chance` | | 0.9 | | 0.9 | 1.2 | |
| `fake_bite` | 1.1 | | | 1.1 | 0.8 | |

In words:
- **SLASHER**: lives at the rim. Drives, crosses over, cuts, runs. Few 2s.
- **SHOOTER**: spots up in the corners and wings, drifts on drives, pump fakes, wants the ball. Rarely cuts.
- **PLAYMAKER**: tops the floor, sees the pass (lobs, kick-outs), picky shooter, pushes the pace, reads lanes on
  defense.
- **POST**: blocks and elbows, backs his man down, crashes the glass, almost never shoots a 2; on defense he sags,
  helps and goes up at rim moves.
- **LOCKDOWN**: tight on the ball, closes out hard, denies, helps, doesn't bite; on offense he doesn't force it.
- **ALL-AROUND**: today's player, with the read layer.

A player keeps his type for good. Points make him better at it (ratings move the odds), never another type.

### 2.3 Every non-boss crew player (39)

Stats: city players are rated from their stage (`STAGE_AVG`) plus their tier. A **good** player has +4 on
everything and +12 more on his two `spec` stats (+16 on those). An **avg** player is flat. The Kings have fixed
ratings (spd/sht/fin/def/sta). R = recruitable.

| Id | Name | Role | Stats | Type | Why |
|---|---|---|---|---|---|
| `ud_deuce` | DEUCE | shooting wing | 52/62/48/48/50 | SHOOTER | his best stat is shooting; the old high-school scorer |
| `ud_jojo` | JOJO | point guard | 62/50/46/50/54, steal +12 | PLAYMAKER | quick point guard who never stops talking |
| `ud_tank` | TANK | big man | 42/38/62/58/48, block +12 | POST | finishing and defense; learned on the driveway hoop |
| `ht_g1` | SKIP (R) | shooter | good: SHT, SPD | SHOOTER | "a quick release" |
| `ht_g2` | BUCK (R) | post scorer | good: FIN, DEF | POST | "bodies everyone in the paint" |
| `ht_a1` | DALE | guard | avg, flat | ALL-AROUND | weekend hooper, nothing special, nothing missing |
| `ht_a2` | RUSTY | forward | avg, flat | POST | "tall, willing, a little slow" |
| `chi_g1` | NICO (R) | deep shooter | good: SHT, STA | SHOOTER | shoots into the lake wind |
| `chi_g2` | RIO (R) | slasher | good: SPD, FIN | SLASHER | "cuts through a defense like downtown traffic" |
| `chi_a1` | MARCO | guard | avg, flat | PLAYMAKER | "runs the pizza counter and the pick-and-roll" |
| `chi_a2` | TERRELL | center | avg, block +8 | LOCKDOWN | "long arms, short temper": a stopper |
| `mem_g1` | HONEY (R) | post scorer | good: FIN, DEF | POST | "owns the paint" |
| `mem_g2` | LAMONT (R) | slasher | good: SPD, FIN | SLASHER | the bike with one working brake |
| `mem_a1` | BOOKER | guard | avg, steal +8 | LOCKDOWN | "talks trash all afternoon": a pest on the ball |
| `mem_a2` | WENDELL | center | avg, block +8 | POST | "seven feet of elbows" |
| `nol_g1` | LUCIEN (R) | fast-break guard | good: SPD, STA | PLAYMAKER | runs the floor and pushes the pace for the runners |
| `nol_g2` | BEAU (R) | slasher | good: SPD, FIN | SLASHER | "never once slowed down for a corner" |
| `nol_a1` | PIERRE | guard | avg, flat | ALL-AROUND | sells pralines during the game: does a bit of everything |
| `nol_a2` | MOOSE | center | avg, block +8 | POST | "slow feet, big hands" |
| `den_g1` | WES (R) | deep shooter | good: SHT, STA | SHOOTER | "shoots from so far out he can see the next state" |
| `den_g2` | THEO (R) | shooter | good: SHT, SPD | SHOOTER | arms that never get tired |
| `den_a1` | GUS | guard | avg, steal +8 | SLASHER | "his jumper is a little half-baked": he drives instead |
| `den_a2` | CODY | forward | avg, flat | ALL-AROUND | falls down, gets back up: plain hustle |
| `sea_g1` | DEX (R) | point guard | good: SPD, DEF, steal +12 | PLAYMAKER | the point guard on four espressos |
| `sea_g2` | IGGY (R) | stretch forward | good: SHT, FIN | SHOOTER | a stretch forward who spaces the floor |
| `sea_a1` | MILO | guard | avg, flat | ALL-AROUND | carries an umbrella, never opens it: steady |
| `sea_a2` | RAY | center | avg, block +8 | LOCKDOWN | "tall, damp and completely unbothered": a calm stopper |
| `la_g1` | TREY (R) | slasher | good: SPD, FIN | SLASHER | "attacks the rim like it's a half-pipe" |
| `la_g2` | KAI (R) | wing | good: FIN, DEF | SLASHER | "rides every bump all the way to the rim" |
| `la_a1` | BRODY | guard | avg, flat | SHOOTER | "fakes everything": the pump-fake shooter |
| `la_a2` | DUKE | forward | avg, block +6 | POST | heavy big on the boardwalk |
| `ny_q1` | ACE | big | good: FIN, DEF | POST | "treats the paint like a construction site" |
| `ny_q2` | DASH | guard | avg, steal +8 | SLASHER | "knows every shortcut" |
| `ny_q3` | KNOX | center | avg, block +6 | LOCKDOWN | "nothing gets past him without paying" |
| `ny_s1` | JAX | shooter | good: SHT, SPD | SHOOTER | hits from the corner |
| `ny_s2` | OMAR | wing | good: SHT, STA | SHOOTER | "shoots soft" |
| `ny_s3` | BRUNO | big | avg, block +8 | POST | sets screens like stacking crates |
| `ny_f1` | SLIM | slasher | good: SPD, FIN | SLASHER | "the quickest first step in five boroughs" |
| `ny_f2` | HAMMER | big | good: FIN, DEF, block +12 | LOCKDOWN | "hits like the express train": the champions' stopper |

Counts: SHOOTER 9, POST 9, SLASHER 8, LOCKDOWN 5, PLAYMAKER 4, ALL-AROUND 4 (39).

Every boss game has three different looks: for example Hometown is Skip (SHOOTER), Buck (POST) and the Mayor;
Denver is Wes and Theo (two SHOOTERs, the long-range crew) and Ridge; the New York final is Slim (SLASHER), Hammer
(LOCKDOWN) and the King. Quick Game's default matchup is the Kings (PLAYMAKER, POST, SHOOTER) against the Bridge
Runners (Ace POST, Dash SLASHER, Knox LOCKDOWN). A player with no dict (an old test path) is ALL-AROUND.

### 2.4 Legends: the type from the shape

**The rule** (four of the five offsets; stamina is not a style):
1. If the shape is flat (no offset reaches +10): PLAYMAKER if finishing is below 0 (a guard who doesn't live at the
   rim), else ALL-AROUND.
2. Otherwise take the top offset. Ties go in this order: defense, shooting, finishing, speed.
   - defense on top: LOCKDOWN;
   - shooting on top: SHOOTER;
   - finishing on top: POST if speed is below 0, else SLASHER;
   - speed on top: SLASHER.

The rule lives in `styles.gd` (no chapter id). The signature move stays his edge (part 4).

| Legend | Archetype | Shape (spd/sht/fin/def/sta) | Type |
|---|---|---|---|
| Steeple | hook-shot center | -15/0/+20/+5/-10 | POST |
| Gate | shot-blocking wall | -10/-15/+5/+25/-5 | LOCKDOWN |
| Set Shot | deep shooter | -5/+25/-10/-5/-5 | SHOOTER |
| Boxcar | bruising power forward | -10/-10/+20/+10/-10 | POST |
| Velvet | smooth slasher | +10/-5/+15/-10/-10 | SLASHER |
| Quarterback | no-look floor general | +5/+5/-10/0/0 | PLAYMAKER (flat) |
| Rooftop | high-flying shooting guard | +10/0/+15/-10/-15 | SLASHER |
| Ankles | crossover artist | +15/+5/-5/-5/-10 | SLASHER |
| Midrange | isolation scorer | 0/+20/0/-10/-10 | SHOOTER |
| Freight | low-post bulldozer center | -15/-15/+25/+10/-5 | POST |
| Eyes Closed | no-look passer | +5/0/-5/-5/+5 | PLAYMAKER (flat) |
| Lockbox | lockdown wing defender | +5/-10/-5/+20/-10 | LOCKDOWN |
| Deep End | step-back shooter | +5/+25/-10/-10/-10 | SHOOTER |
| Toolbox | point-forward | +5/0/+5/0/-10 | ALL-AROUND (flat) |
| Stretch | stretch big | -10/+15/0/+5/-10 | SHOOTER |
| Switch | two-way wing | +5/-5/0/+15/-15 | LOCKDOWN |
| Skylight | rim-running big | 0/-20/+20/+5/-5 | SLASHER |
| Zigzag | slasher | +10/-5/+10/-10/-5 | SLASHER (tie: finishing, speed 10) |
| Overclock | speedster point guard | +25/0/0/-10/-15 | SLASHER |
| Long Shadow | seven-foot rim runner | +5/-10/+15/+10/-20 | SLASHER |
| Glitch | trick handler | +15/+5/-5/-5/-10 | SLASHER |
| Updraft | highest leaper | +5/-15/+20/+5/-15 | SLASHER |
| Halfcourt | range shooter | 0/+25/-10/-5/-10 | SHOOTER |
| Firewall | switching shot blocker | +5/-10/0/+20/-15 | LOCKDOWN |

Counts: SLASHER 9, SHOOTER 5, LOCKDOWN 4, POST 3, PLAYMAKER 2, ALL-AROUND 1 (24). The shapes lean athletic, so
SLASHER is common. A legend of a type plays alongside his signature (Ankles: a SLASHER who crosses over more, and
his `double_cross` makes those crossovers count). Overclock reads as a SLASHER rather than a PLAYMAKER. That follows
from the rule (speed on top). If the owner wants him a PLAYMAKER, the rule needs a special case, which the owner's
answer ("from their shape") doesn't ask for.

## 3. Boss playstyles (8)

Each boss gets one playstyle: a name in caps, how he plays, and a full table. The table replaces the type, and it is
built from the type keys plus the boss-only keys below. It is style only: no signature move, no new art, no stat
change (the bosses stay flat +20). They are kept apart on purpose: two rim bigs (Lou anchors the rim, Smoke posts
up), two pace bosses (Gator runs every play, Sunset waits and bursts), and one each for passing (Mayor), deep
shooting (Ridge), pressure (Downpour) and the late game (King).

**Boss-only keys** (= keys, 0 = off):

| Key | What it does |
|---|---|
| `patience` | seconds of shot clock he holds out for a shot over the bar x 1.3 before he takes a normal one (he "uses the clock") |
| `deep_ft` | extra feet on his deep range (`CPU_THREE_MAX_FT` 28.5, player.gd:425) |
| `clutch` | when either team is within 4 of the target: his usage and shot keys x (1 + clutch) and his defense tighter |
| `press` | feet into the backcourt he picks up the ball handler (today he waits 6 ft past half court, defense.gd:12) |
| `rim_anchor` | feet from the rim he stays inside on defense while his man is beyond the arc and away from the ball |
| `grudge` | `on_ball_gap` x this on a man who scored on him, for the rest of the game |
| `burst` | 1 = he saves his turbo: no sprint until he is in the frontcourt with an open lane, then all out |
| `motor` | chance per spot change that he sprints to it (and back on defense), off the ball |

### MAYOR (Hometown, County Line): **COMMISSIONER**
Runs his court like the rec league: walks it up, sets it up from the elbow, finds the open man and takes the elbow
jumper when you sag. Never gambles on defense; he calls the help. A readable first boss for the tutorial city.
Story: "Twenty years I've run this court"; the whistle and the folding chair (`story_text.gd` lines 76-92).

`spots` elbows; `tempo` 0.75; `pass_chance` 2.0; `lob_chance` 1.8; `kick_chance` 1.4; `selectivity` 1.3;
`pullup_chance` 1.4; `three_chance` 0.5; `cross_chance` 0.5; `patience` 4; `poke_chance` 0.6; `help` 1.3;
`help_side` 1.2; `fake_bite` 0.8.

### BIG LOU (Chicago, Lakeshore Gusts): **NO FLY ZONE**
The rim is his roof. He stays home near the rim on defense, goes up at every drive, and the man who scores on him
gets guarded tighter for the rest of the game. On offense he stays low, near the rim, and cleans up misses (no long
shots in the wind). Story: "Nobody scores on me twice"; "keep it low ... don't float the lobs" (lines 104-118).

`rim_anchor` 10; `grudge` 0.75; `jump_chance` 1.4; `help` 1.5; `sag` 1.3; `poke_chance` 0.6; `spots` blocks;
`three_chance` 0.2; `pullup_chance` 0.5; `crash` 0.35; `cut_chance` 1.4; `layup_chance` 0.6; `tempo` 0.85.

### SMOKE (Memphis, Riverside Soul): **LOW AND SLOW**
Cooks in the post. He gets it on the block, backs his man down, up-fakes and finishes close. He walks the ball up
and uses the clock, even with the crowd's 18 s clock. On defense he packs the paint. Story: "Low and slow, that's
how I cook" and "you can smell his hook shot coming" (no hook move: just close shots, lines 126-140).

`post_up` 0.6; `spots` blocks; `pump_chance` 1.8; `tempo` 0.6; `patience` 6; `selectivity` 1.15; `three_chance`
0.2; `pullup_chance` 0.7; `layup_chance` 0.8; `kick_chance` 1.3; `sag` 1.3; `help` 1.3; `help_side` 1.3;
`poke_chance` 0.7.

### GATOR (New Orleans, Bayou Brass): **SECOND LINE**
Plays like a street parade: fast, loud, never stops. He pushes every ball, leaks out on misses, takes the first good
look, and jumps the passing lanes. In the humid air his crew tires; he runs anyway. Story: "We just run anyway";
"we play like the band marches" (lines 150-162).

`tempo` 1.6; `leak` 0.4; `selectivity` 0.85; `cross_chance` 1.2; `cut_chance` 1.3; `drive` 1.2; `deny` 0.35;
`poke_chance` 1.4; `on_ball_gap` 0.95; `help` 0.8; `motor` 0.3.

### RIDGE (Denver, Switchbacks): **HIGH ALTITUDE**
A big who never runs out of air. He trails the break and spots up deep (thin air carries it), relocates all game,
sprints every spot change and every trip back on defense, and closes out on every shooter. Story: "Has never once
been out of breath"; "Up here the ball flies" (lines 175-187).

`deep_ft` 3; `three_chance` 1.3; `spots` top, wings; `relocate` 2.0; `motor` 0.8; `closeout` 1.4;
`jumper_jump_chance` 1.3; `cut_chance` 0.6; `drive` 0.7; `post_up` 0; `crash` 0.1; `tempo` 1.1.

### DOWNPOUR (Seattle, Puddle Jumpers): **STORM FRONT**
Pressure all over the floor. He picks up the ball handler in the backcourt, plays tight on the ball and pokes at
every crossover. On offense: crossovers into pull-ups, never hard cuts on the wet court. Story: "Rain doesn't slow
him down; it slows YOU down" (`cities.gd` line 365); "Crossovers, not hard cuts" (lines 197-209).

`press` 20; `on_ball_gap` 0.8; `poke_chance` 1.4; `deny` 0.2; `cross_chance` 1.8; `pullup_chance` 1.5;
`cut_chance` 0.4; `drive` 1.1; `selectivity` 1.0; `fake_bite` 0.9.

### SUNSET (Los Angeles, Boardwalk Bombers): **RIPTIDE**
Picks his sprints like a lifeguard picks a wave. He walks it up on the sand and saves his turbo, then, when the lane
opens, it's one all-out drive to the rim (and a kick-out if the help comes). On defense he is the first helper on
every drive and sprints back. Story: "The crew that saves its turbo for the right moment wins"; "Nobody goes under on
my watch" (lines 219-231, 877).

`burst` 1; `tempo` 0.7; `drive` 1.6; `layup_chance` 0.7; `kick_chance` 1.3; `three_chance` 0.7; `selectivity`
1.1; `help` 1.6; `help_side` 1.2; `jump_chance` 1.2; `poke_chance` 0.9.

### KING (New York final, Concrete Crowns): **THE CLOSER**
The champion plays team ball early and takes over late. Most of the game he sets his crew up. When either team gets
within 4 of 21, his crew looks for him, he wants the big shot (the 2 that wins, the pull-up), and he guards tighter.
Story: "Nothing goes out, so nothing's over till it's over" (lines 255-265).

`clutch` 1.0; `pass_chance` 1.3; `usage` 1.2; `pullup_chance` 1.2; `three_chance` 1.1; `selectivity` 1.1;
`cross_chance` 1.2; `on_ball_gap` 0.9; `poke_chance` 1.1.

Each name is checked against `docs/legends-namecheck.md` and for brands before it ships (P13-01).

## 4. Where it applies, and how it stacks

- **Who.** Every CPU player on both teams: the opponents, your CPU teammates, Quick Game crews, era teams and
  Legends games (the challenge legend, his teammates, the finale). A drafted or recruited boss plays his playstyle
  for you. Types are found by player id (`Styles.type_of(id)`), so a recruit keeps his type in your colors.
- **Never the human.** The keys are read only in the CPU code (`ai()`, `handler_ai()`, `offball_ai()`, defense.gd
  `cpu_update()`). The human's player is steered by `human_input.gd` and the defensive assist (`defense_assist()`,
  player.gd line 820), which this phase doesn't touch. When the human switches players, the one he controls stops
  using his type. A CPU teammate answering CALL still holds first (`cpu_call_hold()`, line 2560). The help plan
  counts the human as a defender wherever he stands.
- **The order of a value** at its point of use (`Styles.value(p, key, base)`):
  1. today's constant;
  2. the level (`Difficulty.LEVELS`, team 1 only, as today);
  3. the crew lean (`Ratings.STYLES`, if kept: Q2);
  4. his type or boss playstyle;
  5. the twist, where it already acts (for example `three_chance` x `long_shot_mult`, player.gd line 2534);
  6. a signature's own number **replaces** the value where it does today (for example `HOOK_CPU_CHANCE`,
     `NO_LOOK_CPU_PASS`, `_cpu_cross_chance()` line 2224).
- **Signatures.** The signature branches stay ahead of the read in `handler_ai()` and keep their own tuned numbers
  (Phases 9-12). The read never vetoes a signature shot (hook, fadeaway, pop, step-back). The type adds around them:
  a SHOOTER Halfcourt still has `hot_hand`.
- **Perks.** No change. Perks move odds, and the read sees odds through `shot_probability()`, so a player with
  `deep_range` shoots a little more from deep on his own. Perks stay Road Trip only.
- **Twists.** The read sees every twist through `shot_probability()`: wind and thin air move the 2s' value, OLD
  SCHOOL's `inside_mult` favors the rim, FAST BREAK's `break_mult` makes early shots worth more (so the CPU pushes
  more under FAST BREAK). SPACE THE FLOOR's `spacing_ft` moves a type's spot outward (`spaced_spot()`, line 2189).
  Memphis's 18 s clock shortens SMOKE's patience in seconds (urgency is a share of the clock). Twist none plus
  `--ai-legacy both` is exactly the Phase 12 game.
- **Challenges.** Goals are unchanged. Smarter play moves how often they are met, so they are measured again
  (part 6).

## 5. UI: the tag on player cards

- **The tag.** A small chip with the type (SLASHER, SHOOTER, PLAYMAKER, POST, LOCKDOWN, ALL-AROUND: 10 letters at
  most), one color per type (`Styles.TYPE_COLORS`). A boss shows his playstyle name (13 letters at most: COMMISSIONER,
  NO FLY ZONE, LOW AND SLOW, SECOND LINE, HIGH ALTITUDE, STORM FRONT, RIPTIDE, THE CLOSER) in gold, next to his BOSS
  tag. A legend shows his type in his chapter's color, below the LEGEND tag.
- **Where** (each place already draws the role text):
  - lineup cards: `scripts/lineup.gd` (`_add_card()` line 279; the role at line 690, the BOSS / LEGEND tags at lines
    729-742, the side panel at line 859);
  - draft cards: `scripts/draft.gd` (the BOSS tag line 809, the role line 821, the LEGEND tag line 803);
  - recruit cards: `scripts/recruit.gd` (the role line 440);
  - the CREW list: `scripts/title.gd` (the role column, `ROLE_W` line 109, lines 803-806); the tag replaces nothing,
    it goes after the role, shrinking like the role does (P8-B4);
  - the Hall detail: `scripts/hall.gd` (a "STYLE: SLASHER" line under the archetype, through `_fit_font()`).
- Nothing new in game (no HUD tag). One optional visible change is Q3.
- Big tap targets and 1280 x 720 plus wide screens as always. The screen QA (P13-18) shoots every card.

## 6. Difficulty: smarter, not harder

### 6.1 Today's numbers to hold

| What | Today | Source |
|---|---|---|
| Quick Game levels (RED plays the level, BLUE Hard) | Hard 62%, Normal 30%, Easy 20% (Phase 3) | `difficulty.gd` lines 55-56 |
| Trip levels (boss games, both rosters) | Easy 25%, Normal 40%, Hard 56%, LEGEND +12 71% | `docs/qa/phase8-ramp.md` |
| Trip lower bound (`--expected-roster`, Normal) | RED 41% (boss games 35% stages 1-4, 46% stages 5-8) | `docs/qa/phase8-ramp.md` |
| Trip upper bound (`--best-roster`, Hard, with a legend and perks) | RED 41% | `docs/qa/phase12-ramp.md` |
| Legends challenges, Chapter 4 | Normal about 45%, Hard about 33%; the finale 45% / 30% | `docs/qa/phase12-challenges.md` |
| Legends challenges, Chapters 1-3 | as tuned | `docs/qa/phase9-` / `phase10-` / `phase11-challenges.md` |
| Era teams in Quick Game | the New Generation about 57%, the Present about 62% against the crews on Hard, the Grandfathers about 38% on OLD GYM | `docs/qa/phase12-quick-eras.md`, `phase11-quick-eras.md` |
| Stat bands | 55-90 shots at about 50%, 7-11 min, 21-x with the loser 12-20, 1-5 fouls, 1-2 out of bounds, one side switch, offensive rebounds on about 25% of misses, few interceptions and shot-clock violations | `CLAUDE.md` "Testing" |

### 6.2 How to measure "smarter, not harder"

CPU against CPU, both sides get smarter, so RED's win share may barely move while the human feels a sharper CPU.
So QA measures two ways:
1. **Symmetric** (as today): both teams on the new brain. The ramp, challenge and era cells must stay within one
   standard error of today's numbers.
2. **Against a stand-in human**: `--ai-legacy 0` puts BLUE player 0 (the human's slot) on today's brain, and his
   CPU teammates on the new one. This is the closest proxy for a real player, who does not get smarter but gets
   smarter teammates. RED's win share here, per level, must match today's per-level numbers within 5 points.
   Where it doesn't, the level knobs move (Easy and Normal first), not the reads.

**New level keys** (`difficulty.gd` `LEVELS`, depending on Q4): `read_strength` (Hard 1.0; Normal 0.75; Easy 0.5:
the shot bar, the pass edge and the help chance move toward today's values), `help_react` (seconds before the helper
moves: Hard 0, Normal +0.1, Easy +0.2). LEGEND plays the Hard reads; its edge stays `LEGEND_BONUS`.

**Extra checks** (counted stats, printed in a `STYLES` line per game in test runs):
- bad shots (value under 0.4 with more than 6 s on the clock) at least halved against `--ai-legacy both`;
- the mean shot value up; the shot count and FG% inside the bands;
- each type shoots like its type: a SHOOTER takes over 40% of his shots beyond the arc, a POST over 70% inside
  10 ft, a SLASHER most at the rim, a PLAYMAKER leads his team in passes;
- helps and closeouts per game (`read_helps_t<team>`, `read_closeouts_t<team>`), interceptions still few;
- offensive rebounds still about 25% of misses with `crash` on;
- **types are trades, not upgrades**: in 200 games of each type against an ALL-AROUND crew at even ratings
  (`--style` test flag), no type wins over 55%;
- **bosses differ**: each boss's shot map, passes, pace and defense stats differ from the others' (a table per
  boss, 40 games of his boss game each);
- `--ai-cost`: the AI's time per second of play, and the web build's `--fps`, same as Phase 12.

## 7. Save compatibility

- Types are data, fixed per player: a `"type"` key on the 39 `PLAYERS` rows, a `"playstyle"` key on the 8 bosses
  (`cities.gd`), and the shape rule for legends (`styles.gd`). Nothing new goes into `trip.json`, `legends.json` or
  `settings.cfg`.
- An old save loads as is: a recruit or a draft is an id, and the id gives the type. A Phase 12 build opening a
  Phase 13 save sees nothing new. Save versions stay (`trip.json` 2, `legends.json` 1).
- `--triptest-data` and its `--load` pass, `docs/qa/fixtures` load, `--trip-test` on every level, `--legends-test`
  and `--backtest` end clean (P13-17).
- The ramp sims (`--expected-roster`, `--best-roster`) use the same types: no special case.

## 8. Tasks

Format: **id** | title | owner | files it may touch | done when | waits for. At most 3 agent tasks a wave; no two
tasks in a wave touch the same file. Every task keeps `--ai-legacy both` byte for byte with Phase 12 (from P13-04 on).

**Owner check 0: this plan** (the types table 2.3, the legend rule 2.4, the boss playstyles 3, the questions). No
code before it.

### Wave 1 (after check 0)
- **P13-01** | Styles data | gameplay A | `scripts/styles.gd` (new), `scripts/cities.gd` (`type` / `playstyle` keys
  only), `scripts/main.gd` (`--styletest`, `--readtest` hooks only) | the six tables and eight playstyles as
  approved; `Styles.type_of()` for all 47 players, the 24 legends (the shape rule gives table 2.4) and "" (ALL-AROUND);
  `Styles.tag(id)`; `--styletest` prints STYLETEST OK (every player typed, every key known, ALL-AROUND empty, no name
  over its length) and runs `Reads.self_test()` when `reads.gd` exists; boss names checked against the namecheck
  lists; no sim reads it yet (seeded `--autoplay` byte for byte) | check 0
- **P13-02** | Baseline | qa | `docs/qa/phase13-baseline.md` | today's numbers fresh on the plan's head: 200
  `--autoplay` per level with the stat bands, the ramp cells of phase8-ramp, the Chapter 1-4 challenge rates, the era
  team cells; build commit, flags, games per cell, SE | check 0
- **P13-03** | The read layer | gameplay B | `scripts/reads.gd` (new, static) | shot value, need, urgency, pass
  value, drive lane with rim protector, numbers, drive threat, man threat, as pure functions; constants at its top;
  `Reads.self_test()` on built positions (an open 2 beats a contested mid; at need 1 a 2 is worth 1; a blocked lane
  is worth less; a late clock lowers the bar); `shot_probability()` checked side-effect free (else a quiet twin is
  proposed for P13-04) | check 0

### Wave 2
- **P13-04** | Handler reads | gameplay A | `scripts/player.gd` (`handler_ai()`, the `--ai-legacy` flag in
  `setup()`, `READ_VETO_CLOCK`) | the shot bar and veto, the better-pass check, the lane-checked pass by pass value,
  game point and urgency, settle/reset on a waiting rim protector; `--ai-legacy both|blue|red|<slots>`; byte for
  byte with legacy; counters `read_vetoes_t`, `read_passes_t`, `read_resets_t` | P13-01, P13-03
- **P13-05** | Defense reads | gameplay B | `scripts/defense.gd`, `scripts/main.gd` (the team plan tick,
  `READ_TICK`, `--ai-cost`) | help and split, closeouts with the chop, gap by man threat, the transition sprint back
  and "stop the ball", smarter pokes; no switches; legacy path exact; counters `read_helps_t`,
  `read_closeouts_t` | P13-01, P13-03
- **P13-06** | Card tags | gameplay C | `scripts/lineup.gd`, `scripts/draft.gd`, `scripts/recruit.gd`,
  `scripts/title.gd` (CREW list only), `scripts/hall.gd` | the tag on every card as part 5, boss names in gold,
  legend type in chapter color; fits at 1280 x 720 and 2400 x 1080; `--titletest`, `--backtest`, `--trip-test
  --screens` pass | P13-01

### Wave 3
- **P13-07** | Off-ball and transition reads | gameplay A | `scripts/player.gd` (`offball_ai()`, the backcourt part
  of `handler_ai()`) | spot by openness and spacing, drift on a drive, back-door cut read, numbers push or pull out,
  lanes and trailer; legacy exact | P13-04
- **P13-08** | Level keys and the crew lean | gameplay B | `scripts/difficulty.gd`, `scripts/ratings.gd` |
  `read_strength` / `help_react` per Q4; the crew lean per Q2 (both teams' crews, or none); `--ratingtest` OK;
  Quick Game untouched with `--ai-legacy both` | P13-04, P13-05, Q2, Q4
- **P13-09** | QA: the read layer alone | qa | `docs/qa/phase13-reads.md` | the read layer with every player
  ALL-AROUND: stat bands, bad shots halved, helps and closeouts, legacy byte for byte, `--ai-cost`; a bug list |
  P13-04, P13-05 merged

### Wave 4
- **P13-10** | Types wired | gameplay A | `scripts/player.gd`, `scripts/defense.gd` | every type key of 2.1 at
  its point of use through `Styles.value()`; `spots`, `relocate`, `post_up`, `crash`, `leak`, `deny`; the `--style
  <id>[,...]` test flag (BLUE's types, like `--signature`); a `STYLES` line per game | P13-07, P13-08
- **P13-11** | Stand-in rule check for legends and era teams | gameplay B | `scripts/era_teams.gd`
  (`self_test()` only), `scripts/legends.gd` (`self_test()` only) | `--legendtest` holds every legend's type from
  the rule and the era teams' types; no chapter id in the logic | P13-01

### Wave 5
- **P13-12** | Boss playstyles wired | gameplay A | `scripts/player.gd`, `scripts/defense.gd` | the boss-only keys
  (`patience`, `deep_ft`, `clutch`, `press`, `rim_anchor`, `grudge`, `burst`, `motor`); each boss's table active
  in his games and on your crew | P13-10
- **P13-13** | QA: types | qa | `docs/qa/phase13-types.md` | type shot maps and the "trades, not upgrades" check
  (200 games a type), offensive rebounds with `crash`, interceptions with `deny`; numbers to change go to the lead
  as proposals | P13-10 merged

**Owner check 1 (feel)**: a preview build. The owner plays Quick Game against a few crews and their bosses (a boss
plays in his crew's Quick Game lineup) and judges whether the CPU looks smarter and the bosses feel different.
Before any retune.

### Wave 6 (after check 1)
- **P13-14** | Retune the levels | qa | `scripts/difficulty.gd` (`LEVELS`, `LEGEND_BONUS` numbers only),
  `scripts/styles.gd` (numbers only), `docs/qa/phase13-levels.md` | both measures of 6.2 per level within their
  bounds | check 1
- **P13-15** | Retune the trip ramp and era teams | qa | `scripts/cities.gd` (`STAGE_AVG` only),
  `docs/qa/phase13-ramp.md`, `docs/qa/phase13-quick-eras.md` | the lower and upper bounds and the boss game split
  within one SE of the baseline; era team cells too | check 1
- **P13-16** | Legends challenges | qa | `scripts/legends_data.gd` (challenge numbers and per-chapter rating keys
  only), `docs/qa/phase13-challenges.md` | every chapter's challenge and finale rates near the baseline (Chapter 4:
  Normal about 45%, Hard about 33%); changes as proposals with numbers | check 1

**Owner check 2 (numbers)**: the retune results, as in Phases 10-12 (the owner takes or refuses each change).

### Wave 7
- **P13-17** | Saves and regression | qa | `docs/qa/phase13-saves.md` | part 7's list; every test driver on every
  level ends clean; `--ai-legacy both` byte for byte | check 2
- **P13-18** | Screens | qa | `docs/qa/phase13-screens.md`, `docs/qa/shots/phase13/` | every card with its tag at
  1280 x 720 and wide; a bug list | P13-06
- **P13-19** | Docs | coordinator | `CLAUDE.md`, `docs/VISION.md` (rows) | the layout and test flags of Phase 13
  in CLAUDE.md | check 2

### Wave 8
- **P13-20** | Final QA | qa | `docs/qa/phase13.md` | the stat bands, levels, ramp, challenges on the merged build |
  P13-17, P13-18
- **P13-21** | Phase summary | lead-producer | `docs/phase13-summary.md`, `docs/BOARD.md` | what's new, how to
  try it, known issues, 2-4 questions | P13-20
- **P13-22** | Publish | coordinator | `gh-pages`, `build/release/` | web and APK after a touch check | P13-21

Chains to watch: `player.gd` P13-04 -> P13-07 -> P13-10 -> P13-12; `defense.gd` P13-05 -> P13-10 -> P13-12;
`main.gd` P13-01 -> P13-05; `difficulty.gd` P13-08 -> P13-14; `styles.gd` P13-01 -> P13-14 (numbers);
`cities.gd` P13-01 -> P13-15. Each task is merged before the next one on its chain starts.

**Not in Phase 13**: new moves or animations, set plays (screens, pick-and-roll), switching defenses, zone
defense, a coach screen or play calls, a How to Play page on types (unless the owner asks), any stat change for a
type or a boss.

## 9. Questions for the owner (answer with the letter; (a) is the recommendation)

**Q1. Boss playstyle names.**
- (a) Keep the eight: COMMISSIONER (Mayor), NO FLY ZONE (Big Lou), LOW AND SLOW (Smoke), SECOND LINE (Gator),
  HIGH ALTITUDE (Ridge), STORM FRONT (Downpour), RIPTIDE (Sunset), THE CLOSER (King).
- (b) Keep the styles, rename some (say which).
- (c) Plain names instead (RIM BOSS, POST BOSS, PACE BOSS, ...).

**Q2. The team style (inside / outside / balanced) once every player has his own type.**
- (a) Keep it as a small crew lean, half of today's strength, on top of the types (on every crew that has one).
- (b) Drop it: the players' types are the whole style.
- (c) Keep it at today's full strength.

**Q3. Should the smarter CPU show?**
- (a) A small OPEN marker over your CPU teammate when he is wide open and you hold the ball (no sound, no new
  button).
- (b) No visible change: the CPU just plays smarter.
- (c) The marker plus a short call sound.

**Q4. Easy and Normal with the new reads.**
- (a) Easy and Normal also read the floor less well (worse shot choices, slower help), like today's "less sharp"
  rule.
- (b) Every level reads the same; only today's level knobs change.

**Q5. LOCKDOWN defenders and matchups.**
- (a) Keep man-to-man by slot as today: a LOCKDOWN just guards his own man tighter.
- (b) A LOCKDOWN (and THE CLOSER late in a game) picks up the other team's best scorer, which can be you.
