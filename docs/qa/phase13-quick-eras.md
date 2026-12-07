# P13-15 Phase 13 QA: era teams in Quick Game on the read brain

**Build tested:** branch `ccr-f5c087b2-3ojk5f` at **`a5da216`** (the check 1 preview: read brain, types, P13-14's
first-pass `READ_HARD` / `READ_EASY`). **The numbers are on a5da216's level values**; P13-14 is retuning the levels
at the same time. Godot 4.3 stable, headless, `--fixed-fps 60 --quit-after 400000`, two imported project copies, a
fresh `XDG_DATA_HOME` per game, at most 2 of my processes (shared machine, load 6-7).

Method and sample sizes as in `phase11-quick-eras.md`. Every game: `--autoplay --no-countdown --difficulty hard
--legends-unlock-all --unlock-all --quick-teams <blue>,<red> --court <look>`, the cells interleaved game by game,
each pairing played the same number of times in both orders.

| Cell | Court (twist) | Opponents | Games |
|---|---|---|---|
| The Present vs the crews | gym (none) | Kings, Runners, Concrete Crowns, Riverside Soul, 30 each (15 per side) | 120 |
| The Grandfathers on their court | OLD GYM `era_grand` (OLD SCHOOL) | Kings, Runners, 40 each (20 per side) | 80 |

Plus 1 `--humantest` (Grandfathers vs Runners on OLD GYM, Hard). Health: 200 + 1 games, every one `FINAL`, exit 0, 0
`SCRIPT ERROR`, 0 shot-clock violations, one side switch in every game. Humantest: 21-14, 7:03, the OLD SCHOOL twist
line printed, `HUMANTEST steals timed 13/15`.

Not run (time): the Fathers and the New Generation cells. Phase 12's New Generation reference (54.5% gym, 58.5% NEON
DOME) stands unmeasured on this build.

## Win shares (SE = sqrt(p(1-p)/n))

| Era team | Phase 11 / 12 reference | Phase 13 (a5da216) | off | as BLUE | as RED |
|---|---|---|---|---|---|
| Present vs crews, gym | 61.7% (74/120, SE 4.4), P11; 58.5% (200 pooled with P12-G) | **50.8%** (61/120, SE 4.6) | **-1.7 SE** (-1.3 vs 58.5) | 63.3% | 38.3% |
| Grandfathers, OLD GYM | 37.5% (30/80, SE 5.4), P11 | **58.8%** (47/80, SE 5.5) | **+2.8 SE** | 67.5% | 50.0% |

Per opponent:

| Era team | Kings | Runners | Concrete Crowns | Riverside Soul |
|---|---|---|---|---|
| Present, gym (30 each) | 40.0% (P11 70.0) | 50.0% (63.3) | 53.3% (56.7) | 60.0% (56.7) |
| Grandfathers, OLD GYM (40 each) | 65.0% | 52.5% | | |

Team play (per game, the era team / its opponents):

| Cell | Era FG% | Era shots | Era dunks | Opp FG% | Opp shots | Opp dunks | Phase 11 FG% (era / opp) |
|---|---|---|---|---|---|---|---|
| Present, gym | 52.3% | 27.6 | 4.5 | 56.1% | 26.9 | 6.0 | 50.8 / 51.6 |
| Grandfathers, OLD GYM | **62.5%** | 28.3 | 5.5 | 59.7% | 28.3 | 7.4 | 53.1 / 57.5 |

Reading it:
- **Neither cell is within one SE of its reference.** The Present fell 11 points (now about even with the crews); the
  Grandfathers on OLD GYM rose 21 points (from the weakest cell to a winning one).
- **Why the Grandfathers rose:** they shoot 62.5% on OLD GYM (53.1% in Phase 11). The read brain's shot bar takes the
  close looks OLD SCHOOL's `inside_mult` pays for, and Steeple's hooks and Velvet's finger rolls are close looks. Their
  opponents went 57.5 -> 59.7, much less.
- **Why the Present fell:** their edge was volume from three (8.8 tries a game in Phase 11). With the shot bar
  everybody takes fewer bad shots, so the outside style's extra threes count for less, while the crews' close game
  got better (opponents 51.6 -> 56.1% FG).
- **Side gap:** the era team won about 25 points more as BLUE than as RED (Phase 11: 3-5 points). On the read brain,
  `READ_HARD` (P13-14) softens team 1 only, so in a CPU vs CPU Hard game RED plays a slightly weaker Hard than BLUE.
  Both orders were played equally, so the pooled share cancels it; single-side numbers can't be read. In real Quick
  Game the human is BLUE, so this asymmetry is by design.
- Both moves go toward 50%: the Present 61.7 -> 50.8 and the Grandfathers 37.5 -> 58.8 (12.5 -> 8.8 points from
  even). Phase 11's two "leans" are gone or reversed.

## Game stats (mean, range)

| Cell | Length (min) | Shots | FG% | Loser | Fouls | OOB | Interceptions | OREB | Shot clock |
|---|---|---|---|---|---|---|---|---|---|
| Present gym | 9.4 (5.8-13.4) | 54.4 (34-81) | 54.1 | 15.4 (5-20) | 2.6 (0-8) | 1.0 (0-3) | 0.3 (0-3) | 25.8% | 0 |
| Grandfathers OLD GYM | 10.9 (7.2-14.7) | 56.6 (41-82) | 61.1 | 16.6 (8-20) | 1.8 (0-6) | 1.0 (0-4) | 0.7 (0-3) | 24.3% | 0 |

Shots at the low edge and FG% high (61% on OLD GYM), as everywhere on the read brain. Interceptions 0.3-0.7 a game
(Phase 11: 2.5-3.1). OLD GYM still runs longer and has fewer fouls, as meant.

## Checks

| Check | Result |
|---|---|
| Import, no script errors; every game ends | PASS (200 / 200) |
| Present about 62% vs crews (within one SE) | **FAIL**: 50.8%, -1.7 SE |
| Grandfathers about 38% on OLD GYM (within one SE) | **FAIL**: 58.8%, +2.8 SE |
| Signature moves fire, perks never | PASS: SIGNATURE lines for every move of the six (finger roll 736, step-back 512, outlet 509, coast 372, hook 287, lob magnet 31 lines); no PERK line in any game |
| Stat bands | shots low, FG high, rest PASS |

## Proposal (for the owner at check 2)

No lever for this in P13-15's files: `STAGE_AVG` does not touch era teams (they play at `Trip.QUICK_AVG` 50). Options:

a) **Leave it (recommended).** Both teams are now nearer an even Quick Game (the Present 51%, the Grandfathers 59% at
   home). Phase 11 called the Present's 62% a fair reward and the Grandfathers' 38% a lean nobody asked for; the new
   numbers flip the home-court lean the owner never asked to keep.
b) If the owner wants the old order (the Present the strongest), that is an era team change (`era_teams.gd`
   `QUICK_AVG` per era or `ERA_PICK`), a programmer task with the owner's yes, after P13-14's level rows are final
   (they move every Hard cell here).

Rerun these two cells (and the Fathers / New Generation cells) once P13-14 lands.
