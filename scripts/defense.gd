extends RefCounted
# CPU defense brain for one player (player.def), plus shared block rules used by everyone.
# player.gd creates one in setup(); player.defense_ai() just calls cpu_update().
# CPU skill knobs go through Difficulty.value(team, key, CONST) at the point of use (P3-03; Hard = the constant).

const Difficulty = preload("res://scripts/difficulty.gd")
const Twists = preload("res://scripts/twists.gd")   # foul_mult (era_grand, P9-08): x every foul call chance; 1.0 = today

# ---- tuning ----
const GAP_FT := 5.5               # off-ball: stay this far off my man, on the hoop side
const GAP_BALL_FT := 2.5          # on the ball handler: this close
const WAIT_PAST_HALF_FT := 6.0    # no full-court press: wait this far past half court
const HELP_SIDE := 0.15           # off-ball: lean this fraction toward the ball
const DEF_SPEED_MULT := 0.9       # normal defensive speed
const POKE_RANGE_PX := 34.0       # poke at the ball handler inside this distance

# ---- CPU defense reads the moves (P2-08) ----
# pokes: only at an exposed ball, timed on the dribble's floor touch (main.steal_timing) when he's sharp enough
const CPU_POKE_EXPOSURE := 0.5    # pokes only when main.steal_exposure() is at least this
const CPU_POKE_GAP := 2.0         # seconds between his pokes at most
const CPU_POKE_CROSS_GAP := 0.6   # ... against a handler in a crossover (the ball crosses in front: poke more)
const CPU_POKE_RECHECK := 0.25    # ball shielded (or he passed on it): look again this soon
const CPU_POKE_CHANCE := 0.3      # when the ball is exposed and the gap is up: chance he goes for it now
const CPU_POKE_ON_TIME := 0.11    # chance he times a poke on the dribble's floor touch, at steal 50; otherwise he
                                  # mistimes it (pokes while the ball is up). This sets how many CPU steals there are
const CPU_POKE_RATING_SPAN := 0.3 # on-time chance x(1 -/+ this) across steal ratings 0..100
const CPU_POKE_WAIT_MAX := 0.4    # he waits at most this long for his moment, then pokes anyway
# crossovers: a reaction time; too slow and the crossover beats him (P2-05 asks beaten_by_cross())
const CPU_CROSS_REACT_MIN := 0.2  # seconds he keeps going the old way after a crossover starts, random between these
const CPU_CROSS_REACT_MAX := 0.4
const CPU_CROSS_BEAT_REACT := 0.33  # a reaction slower than this: beaten (about 35% of crossovers)
const CPU_RECOVER_TIME := 1.2     # after being beaten he sprints this long to recover
# close guarding: on the ball he stays in front of the way the handler is going, so the handler is slowed
const CPU_GUARD_LEAD := 0.6       # how much the handler's movement turns the "in front" spot (0 = hoop side only)
const CPU_ON_BALL_SPEED := 1.0    # speed multiplier while guarding the ball (others use DEF_SPEED_MULT)

# ---- blocks on jump timing (P2-07). A block needs a defender in a block jump (player.start_block_jump), close
# enough and high enough. Timing decides a good or a bad try; player.block_chance(good) scales a good one by the
# defender's block rating (Q6). No airborne defender = no block. ----
const BLOCK_HEIGHT_MIN := 0.6     # fraction of the block jump's height needed for a well-timed block (CPU)
# the human's window (P2.5: blocks were too hard): wider on the way up, a little stricter on the way down, so a late
# jump still counts and a jump that is already coming down when the ball goes up (too early, or at a fake) doesn't
const BLOCK_HUMAN_RISE_MIN := 0.35  # human, still rising: this fraction of the jump height is enough (was 0.6)
const BLOCK_HUMAN_FALL_MIN := 0.8   # human, coming down: needs this much (was 0.6)
const BLOCK_HUMAN_REACH_FT := 0.5  # human: this much more reach on RIM_BLOCK_REACH_FT and JUMPER_BLOCK_REACH_FT
const RIM_BLOCK_REACH_FT := 4.0   # dunk/layup: an airborne defender this close to the shooter at the release
const DUNK_BLOCK_MULT := 0.6      # dunks are harder to block than layups (x this on the block chance)
const JUMPER_BLOCK_WINDOW := 0.25 # seconds after a jump shot (or a layup) leaves the hand that it can still be blocked
const JUMPER_BLOCK_REACH_FT := 3.5  # an airborne defender this close to the ball blocks the shot in that window
const LAYUP_AIR_BLOCKS := true    # layups can also be blocked on the way up, dunks only at the release
const LAYUP_AIR_WINDOW := 0.12    # seconds after a layup leaves the hand that it can still be blocked
const LAYUP_AIR_BLOCK_MULT := 0.5 # block chance x this on a layup already on its way up

# ---- fouls (P3-06; owner Q3: bad timing only). Both the human and the CPU can foul; the call itself (whistle, free
# throws, sideline ball) is rules.call_foul (P3-05). Target: about 3-6 fouls a game for both teams together. ----
const FOUL_BAD_JUMP_CHANCE := 0.5   # a badly timed block jump that reaches the shooter's body: chance it is a foul (P3-09: was 0.35)
const FOUL_CONTACT_FT := 3.0      # "reaches the shooter": the jumping defender is this close to the shooter's body
                                  # (tighter than the block reach: a bad jump further off just misses)
const FOUL_LATE_WINDOW := 0.2     # seconds after the block window that a late jump (still rising) into him fouls
const FOUL_LATE_MULT := 0.35      # a late jump fouls with FOUL_BAD_JUMP_CHANCE x this (late jumps at layups are
                                  # common and mostly catch only air: without it ~7 fouls a game)
const FOUL_FAKE_WINDOW := 0.4    # a bad jump that started this soon after the shooter's pump fake: "bit on the fake"
# reaching fouls (P3-09: rolled only here, in try_reach_foul; main.attempt_steal's own roll was removed)
const REACH_FOUL_CHANCE := 0.3    # CPU: a poke that reaches a ball behind the handler's body fouls with this chance
                                  # (replaces main.gd's old FOUL_REACH_CHANCE)
const REACH_FOUL_HUMAN_CHANCE := 0.1   # the human: lower, so a player who pokes a lot isn't whistled all game
                                  # (0.3 gave a STEAL-mashing humantest 2-5 reach fouls a game, of 3-6 in all)
const FOUL_SHIELD_DEG := 120.0    # shielded: the angle handler->ball vs handler->defender is at least this (exposure 0)
const CPU_SHIELD_REACH := 0.06    # CPU: ball shielded and his poke gap is up: chance he reaches in anyway (bad timing)
const FOUL_POPUP_COLOR := Color(1.0, 0.85, 0.2)
const FOUL_POPUP_SIZE := 34
const FOUL_POPUP_RISE_FT := 6.0   # the reason popup floats this far above the fouler (over rules' "FOUL!" popup)
const FOUL_REASONS := {           # what the popup over the fouler says, so the human sees why
	"early": "FOUL: TOO EARLY",   # came down on the shooter (jumped before the shot)
	"late": "FOUL: TOO LATE",     # jumped after the ball was gone, into his body
	"fake": "FOUL: BIT ON FAKE",  # still up from jumping at a pump fake
	"reach": "FOUL: REACH",       # poked through a shielded ball
}

# ---- CPU block jumps (P2-07) ----
const CPU_JUMP_FT := 6.0          # the CPU defender jumps at a shooter this close when the shot (or fake) starts
const CPU_JUMP_REACT_MIN := 0.12  # reaction delay in seconds, random between these
const CPU_JUMP_REACT_MAX := 0.3
const CPU_JUMP_CHANCE := 0.5      # chance he jumps at a dunk/layup (at block rating 50)
const CPU_JUMPER_JUMP_CHANCE := 0.2  # chance he jumps at a jump shot (P2-11: was CPU_JUMP_CHANCE 0.5; ~1 in 4 jumpers got blocked)
const CPU_JUMP_RATING_SPAN := 0.3 # jump chance x(1 -/+ this) across block ratings 0..100: shot-blockers jump more
const CPU_FAKE_BITE := 0.35       # chance he jumps at a pump fake (bites; at block rating 50; P2-11: was 0.45, P2-13: 0.4)
const CPU_JUMP_CHARGE := 0.65     # human shooter: he waits until the shot meter is this full (the shooter's rhythm)

# ---- P9-20 keep_block (Gate): his block is tipped to a teammate or to himself instead of swatted away ----
const KEEP_TIP_MAX_FT := 22.0     # a teammate this close to the ball can get the tip ...
const KEEP_TIP_OPEN_FT := 5.0     # ... if he is at least this open (else Gate keeps it himself)

# ---- P13-05 defense reads (docs/ai-plan.md 1.2 items 7-11). A CPU defender whose slot is on the legacy brain
# (player.gd ai_legacy, --ai-legacy) runs today's code exactly and none of this. main.gd runs team_plan() every
# main.READ_TICK; cpu_update() reads the cached plan. Nothing here rolls: the only rolls stay today's (the poke). ----
const READ_HELP_FT := 16.0           # a drive inside this (ft from the rim) is a threat (Reads.drive_threat())
const READ_HELP_DEPTH := 5.0         # the helper's spot: this far out from the rim on the handler's line to it ...
const READ_HELP_DEPTH_SHARE := 0.6   # ... at most this share of the handler's distance (never behind him)
const READ_HELP_TIME := 1.2          # the longest help, then he goes back to his man (no new help on this drive)
const READ_SPLIT_SAG := 0.3          # the third man splits the two open men: their midpoint, this share toward the rim
const READ_ROLE_SPRINT_FT := 3.0     # a helper / splitter / stopper sprints while this far from his spot
const READ_CLOSEOUT_START_FT := 8.0  # a pass to my man (or his catch) with me this far off him: a closeout ...
const READ_CLOSEOUT_CATCH_T := 0.6   # ... up to this long after his catch
const READ_CLOSEOUT_TIME := 1.5      # the longest closeout
const READ_CLOSEOUT_BRAKE_FT := 6.0  # he chops his steps inside this of his closeout spot ...
const READ_CLOSEOUT_CHOP := 0.75     # ... speed x this while chopping (no sprint)
const READ_CLOSEOUT_DONE_FT := 1.5   # ... and the closeout is over this close to it
const READ_CLOSEOUT_FAR_FT := 5.0    # closeout gap on a man of threat 0 (a slasher: stay back, stop the drive) ...
                                     # ... GAP_BALL_FT on a man of threat 1 (a shooter: short and hard)
const READ_GAP_LOOSE_MULT := 1.3     # off-ball gap x this on a man of threat 0 (a big beyond the arc) ...
const READ_GAP_TIGHT_MULT := 0.7     # ... x this on threat 1 (a shooter beyond the arc); threat 0.5 = today's gap
const READ_TRANSITION_T := 4.0       # seconds after the other team gets the ball that the backcourt sprint back is on
const READ_STOP_FT := 5.0            # "stop the ball": the stopper stands this far in front of the handler, toward the rim
const READ_POKE_LAST_MULT := 0.5     # poke chance x this when I am the last man back (no teammate nearer the rim)
const READ_POKE_SAFE_MULT := 0.5     # poke and reach chance x this when the other team is at game point
const READ_POKE_CROSS_MULT := 1.5    # poke chance x this on a handler in a crossover with a teammate of mine behind me
const READ_POKE_BEHIND_FT := 12.0    # ... within this of the handler and nearer the rim than him
const Reads = preload("res://scripts/reads.gd")
# ---- P13-10 types on defense (styles.gd tables through player.sv(): Styles.value() on a CPU defender on the read
# brain; today's value for a legacy slot and the human). Keys: sag (GAP_FT), on_ball_gap (GAP_BALL_FT), help_side,
# deny, closeout (READ_CLOSEOUT_START_FT / BRAKE_FT), poke_chance, help (the helper pick), jump_chance,
# jumper_jump_chance, fake_bite; the man threat's long_lean is the man's three_chance (player.type_mult()) ----
const STYLE_DENY_FT := 6.0           # deny: the lane point this far from his man toward the ball (at most half way) ...
                                     # ... his target leans to it by his deny amount (styles.gd)
const STYLE_DENY_RIM_FT := 14.0      # P13-B4: no deny while his man is this close to the rim or cutting (alley_cut):
                                     # the lean opened the lob behind him (alley-oops) and picked off nothing there
const POST_SHIELD_POKE_MULT := 0.5   # poke chance x this on a handler backing his man down (player.post_t, post_up)
# ---- P13-12 boss playstyles on defense (docs/ai-plan.md part 3; amounts from styles.gd through player.bk(): a CPU
# defender on the read brain whose table sets the key, 0 = off = today). press: how far into the other team's
# backcourt (ft from half court) he picks up the ball handler instead of waiting WAIT_PAST_HALF_FT past it;
# rim_anchor: while his man is beyond the arc and off the ball (not holding it, no pass on its way to him) his spot
# stays within this many ft of the rim; grudge and clutch: player.boss_gap_mult() on his on-ball gap; motor's sprint
# back: player.motor_back() ----
const PRESS_WAIT_Y_LERP := 0.3       # press: waiting on his press line for a deeper handler, his y this share to the middle

var p        # the player this brain belongs to
var game

# P13-05 read state (set by team_plan() and cpu_update(); unused on the legacy brain)
var plan_role := ""          # "", "help", "split" (the two open men: mine and plan_slot's), "stop" (stop the ball)
var plan_slot := -1          # split: the helper's slot (his man is the other open man)
var man_threat := 0.5        # my man's threat (Reads.man_threat()), cached each tick
var _closeout_t := 0.0       # seconds left of my closeout (0 = none)
var _closeout_latch := false # this pass / catch already had its closeout
var _tsprint_gain := -100.0  # gain_time() of the possession my last transition sprint back was counted in

# block state (P2-07)
var rolled_shot := -1        # game.shot_serial this defender's block try was already rolled for (once per shot)
var _watch_phase := ""       # what the shooter I watch is doing: "", "shot", "fake" or "rim"
var _jump_wait := -1.0       # seconds until my block jump (< 0 = none planned)
var _was_air := false
var _air_saw_release := false  # a shot left the hand during my current block jump (else it was an early jump)

# poke and crossover state (P2-08)
var _poke_gap := 0.0         # seconds until he may poke again
var _poke_wait := -1.0       # waiting for his moment to poke (seconds left; < 0 = not waiting)
var _poke_on_time := false   # this poke waits for the floor touch (else for the ball to be up: a mistimed poke)
var _cross_seen := false     # reacting to the current crossover
var _cross_react := 0.0      # seconds left of his reaction to it
var _cross_beat := false     # this crossover beats him
var _cross_target := Vector2.ZERO   # where he was heading when the crossover started (he keeps going there)
var _recover_t := 0.0        # seconds left of a recovery sprint

# fouls (P3-06)
var foul_pending := ""       # a bad rim-block jump that fouled: called once the shot is in the air (call_pending_fouls)
var foul_rolled := -1        # game.shot_serial this defender's foul dice were rolled for (once per shot)

func _init(player, g) -> void:
	p = player
	game = g

# Man-to-man CPU defense: sets p.target, p.speed_mult, p.cpu_turbo_want.
func cpu_update(delta: float) -> void:
	var FT: float = game.FT
	var man = game.teams[1 - p.team][p.index]
	var guard_hoop: Vector2 = game.attack_hoop(man.team)
	var ball = game.ball
	var reads: bool = not p.ai_legacy   # P13-05: false (--ai-legacy, player.gd) = today's defense, exactly
	var gap: float = p.sv("sag", GAP_FT) * FT   # P13-10: his type's off-ball gap and on-ball gap (today's when legacy)
	if ball.holder == man:
		gap = p.sv("on_ball_gap", GAP_BALL_FT) * FT
		if p._boss_on:
			gap *= p.boss_gap_mult(man)   # P13-12 grudge, clutch: tighter (x1.0 for everyone else)
	elif reads and game.in_frontcourt(man.position, man.team):
		gap *= lerpf(READ_GAP_LOOSE_MULT, READ_GAP_TIGHT_MULT, man_threat)   # gap by man threat (0.5: today's)
	var to_hoop: Vector2 = guard_hoop - man.position
	var front: Vector2 = to_hoop.normalized()
	if ball.holder == man and man.velocity.length() > 20.0:
		# close guarding: stay in front of where he's going (that's what slows a driver), still on the hoop side
		front = (front + man.velocity / man.speed * CPU_GUARD_LEAD).normalized()
		if front.dot(to_hoop) <= 0.0:
			front = to_hoop.normalized()
	p.target = man.position + front * minf(gap, to_hoop.length() * 0.5)
	if not game.in_frontcourt(man.position, man.team):
		# no full-court press: wait just past half court
		var toward: float = -game.inward(guard_hoop)
		if not (p._boss_on and _press(man, toward)):   # P13-12 press: he picks the handler up in the backcourt
			p.target = Vector2(game.COURT_W / 2 + toward * WAIT_PAST_HALF_FT * FT, lerpf(man.position.y, game.COURT_H / 2, 0.3))
	if ball.holder != man and ball.state != ball.DEAD:
		p.target = p.target.lerp(ball.position, p.sv("help_side", Difficulty.value_for(p, "help_side", HELP_SIDE)))  # help side
	if reads and ball.state == ball.HELD and ball.holder != null and ball.holder != man and ball.holder.team == man.team \
			and game.in_frontcourt(man.position, man.team):
		_deny(man, ball.position)   # P13-10: a denier leans into his man's passing lane
	if p._boss_on:
		_rim_anchor(man, guard_hoop)   # P13-12: the rim anchor stays home while his man spots up beyond the arc
	p.speed_mult = CPU_ON_BALL_SPEED if ball.holder == man else DEF_SPEED_MULT
	# beaten by my man: sprint to recover
	var beaten: float = (p.position.distance_to(guard_hoop) - man.position.distance_to(guard_hoop)) / FT
	if beaten > p.CPU_BEATEN_FT and (game.in_frontcourt(man.position, man.team) or (reads and _transition_back(man))):
		p.cpu_turbo_want = true
		p.speed_mult = 1.0
	elif p._boss_on and p.motor_back(guard_hoop, p.target):
		p.cpu_turbo_want = true   # P13-12 motor: he sprints back on defense (rolled once per possession)
		p.speed_mult = 1.0
	if reads:
		var t0: int = Time.get_ticks_usec() if game.ai_cost else 0
		_read_moves(delta, man, guard_hoop)   # closeout, then the plan's help / split / stop
		if game.ai_cost:
			game.ai_cost_add(Time.get_ticks_usec() - t0)
	_update_crossover(delta, man)
	_update_pokes(delta, man, reads)
	_update_block_jump(delta)

# ---------------- P13-05 defense reads (never on the legacy brain) ----------------

# The backcourt sprint back: his team got the ball at most READ_TRANSITION_T ago and he is ahead of me (the caller
# checked he is CPU_BEATEN_FT closer to the hoop). Counted once per defender and possession.
func _transition_back(man) -> bool:
	if game.gain_team() != man.team or game.rules.play_time - game.gain_time() > READ_TRANSITION_T:
		return false
	if _tsprint_gain != game.gain_time():
		_tsprint_gain = game.gain_time()
		game.stat("read_sprint_backs_t%d" % p.team)
	return true

# The closeout (a pass to my man, or his catch, with me far off him: sprint, then chop the steps), else the team
# plan's role for me (help on a drive, split the two open men, stop the ball in transition).
func _read_moves(delta: float, man, hoop: Vector2) -> void:
	var FT: float = game.FT
	var ball = game.ball
	var to_man: bool = ball.state == ball.PASS and ball.receiver == man
	var has: bool = ball.holder == man
	if not to_man and not has:
		_closeout_latch = false
		_closeout_t = 0.0
	elif not _closeout_latch and (to_man or man.since_catch < READ_CLOSEOUT_CATCH_T) \
			and p.position.distance_to(man.position) > READ_CLOSEOUT_START_FT * FT / p.sv("closeout", 1.0) \
			and game.in_frontcourt(man.position, man.team):
		_closeout_latch = true
		_closeout_t = READ_CLOSEOUT_TIME
		game.stat("read_closeouts_t%d" % p.team)
	if _closeout_t > 0.0:
		_closeout_t -= delta
		var to_hoop: Vector2 = hoop - man.position
		var co_gap: float = lerpf(READ_CLOSEOUT_FAR_FT, GAP_BALL_FT, man_threat) * FT
		var spot: Vector2 = man.position + to_hoop.normalized() * minf(co_gap, to_hoop.length() * 0.5)
		p.target = spot
		var d: float = p.position.distance_to(spot)
		if d > READ_CLOSEOUT_BRAKE_FT * FT / p.sv("closeout", 1.0):   # (P13-10: a hard closeout sprints closer)
			p.cpu_turbo_want = true    # the sprint ...
			p.speed_mult = 1.0
		else:
			p.cpu_turbo_want = false   # ... then the chop: under control
			p.speed_mult = READ_CLOSEOUT_CHOP
			if d < READ_CLOSEOUT_DONE_FT * FT:
				_closeout_t = 0.0
		return
	if plan_role == "" or has:
		return
	var h = ball.holder
	if h == null or h.team == p.team:
		return
	var spot2: Vector2 = p.target
	if plan_role == "help":
		var hd: float = h.position.distance_to(hoop)
		spot2 = hoop + (h.position - hoop).normalized() * minf(READ_HELP_DEPTH * FT, hd * READ_HELP_DEPTH_SHARE)
	elif plan_role == "split":
		if plan_slot < 0:
			return
		var other = game.teams[man.team][plan_slot]
		spot2 = ((man.position + other.position) * 0.5).lerp(hoop, READ_SPLIT_SAG)
	elif plan_role == "stop":
		var to_rim: Vector2 = hoop - h.position
		spot2 = h.position + to_rim.normalized() * minf(READ_STOP_FT * FT, to_rim.length() * 0.5)
	p.target = spot2
	p.speed_mult = 1.0
	p.cpu_turbo_want = p.position.distance_to(spot2) > READ_ROLE_SPRINT_FT * FT

# P13-10 deny: a defender whose type denies (an "=" amount) leans his spot toward his man's passing lane, the point
# STYLE_DENY_FT from his man toward the ball; only on the perimeter (P13-B4: not with his man inside STYLE_DENY_RIM_FT
# of the rim or cutting); frames counted
func _deny(man, ball_pos: Vector2) -> void:
	var dn: float = p.sv("deny", 0.0)
	if dn <= 0.0:
		return
	if man.alley_cut or man.position.distance_to(game.attack_hoop(man.team)) < STYLE_DENY_RIM_FT * game.FT:
		return   # P13-B4: in close or on a cut he stays between his man and the rim
	var to_ball: Vector2 = ball_pos - man.position
	if to_ball.length() < 1.0:
		return
	var lane_pt: Vector2 = man.position + to_ball.normalized() * minf(STYLE_DENY_FT * game.FT, to_ball.length() * 0.5)
	p.target = p.target.lerp(lane_pt, dn)
	game.stat("style_deny_frames_t%d" % p.team)

# P13-12 press: the handler (my man, the ball held) in his backcourt within my press (ft past half court toward his
# own baseline): I guard him there as in the frontcourt (p.target as set); deeper: I wait on my press line. True when
# the press set my spot; frames counted (press_frames: on him)
func _press(man, toward: float) -> bool:
	var pr: float = p.bk("press")
	var ball = game.ball
	if pr <= 0.0 or ball.state != ball.HELD or ball.holder != man:
		return false
	var depth_ft: float = -(man.position.x - game.COURT_W / 2.0) * toward / game.FT   # ft into his backcourt
	if depth_ft > pr:
		p.target = Vector2(game.COURT_W / 2.0 - toward * pr * game.FT,
				lerpf(man.position.y, game.COURT_H / 2.0, PRESS_WAIT_Y_LERP))
		return true
	game.stat("boss_press_frames_t%d" % p.team)
	return true

# P13-12 rim_anchor: my man beyond the arc in his frontcourt and off the ball: my spot no further than rim_anchor ft
# from the rim (on the line from the rim to it). A pass to him starts the closeout as today (_read_moves()); a help
# role still moves me. Frames counted
func _rim_anchor(man, hoop: Vector2) -> void:
	var ra: float = p.bk("rim_anchor")
	if ra <= 0.0:
		return
	var ball = game.ball
	if ball.holder == man or (ball.state == ball.PASS and ball.receiver == man) \
			or not game.in_frontcourt(man.position, man.team) or not game.is_three(man.position, hoop):
		return
	var off: Vector2 = p.target - hoop
	if off.length() <= ra * game.FT:
		return
	p.target = hoop + off.normalized() * ra * game.FT
	game.stat("boss_anchor_frames_t%d" % p.team)

# The poke chance's read (x1.0 = today): fewer gambles as the last man back or with the other team at game point,
# more on a handler in a crossover with a teammate of mine behind me. Counted when it moves.
func _poke_read_mult(h, reach: bool) -> float:
	var m := 1.0
	if game.rules.is_game_point(h.team):
		m *= READ_POKE_SAFE_MULT
	if reach:
		return m
	var hoop: Vector2 = game.attack_hoop(h.team)
	var hd: float = h.position.distance_to(hoop)
	var back := false
	var behind := false
	for mate in game.teams[p.team]:
		if mate == p:
			continue
		var md: float = mate.position.distance_to(hoop)
		if md < hd:
			back = true
			if mate.position.distance_to(h.position) < READ_POKE_BEHIND_FT * game.FT:
				behind = true
	if not back:
		m *= READ_POKE_LAST_MULT
	elif behind and "cross_t" in h and h.cross_t > 0.0:
		m *= READ_POKE_CROSS_MULT
	if m < 1.0:
		game.stat("read_poke_safe_t%d" % p.team)
	elif m > 1.0:
		game.stat("read_poke_cross_t%d" % p.team)
	return m

# The team plan (main.gd, every READ_TICK, before the players move): for the team `dteam` defending, each man's
# threat, then one role at most per defender: "stop" (the defender nearest the rim stops the ball when the other
# team gets numbers in transition), else on a drive threat "help" (the off-ball defender nearest the help spot, up to
# READ_HELP_TIME) and "split" (the third man). No switches: every role ends back on his own man. The human counts as a
# defender where he stands (picked, he is never steered); a legacy slot is never given a role. Nothing rolls.
static func team_plan(g, dteam: int, dt: float) -> void:
	var ds: Array = g.teams[dteam]
	var atk: Array = g.teams[1 - dteam]
	var ball = g.ball
	for d in ds:
		d.def.plan_role = ""
		d.def.plan_slot = -1
	if ball.state == ball.DEAD or g.rules.ft_active:
		_help_reset(g, dteam)
		return
	var hoop: Vector2 = g.attack_hoop(1 - dteam)
	for i in mini(ds.size(), atk.size()):
		var a = atk[i]
		ds[i].def.man_threat = Reads.man_threat(a.position, hoop, g.is_three(a.position, hoop), int(a.rating("shooting")),
				int(a.rating("finishing")), a.type_mult("three_chance"))   # P13-10: his type's taste for 2s (long_lean)
	var h = ball.holder if ball.state == ball.HELD else null
	if h == null or h.team == dteam:
		_help_reset(g, dteam)
		return
	if g.read_help_h[dteam] != h.index:
		_help_reset(g, dteam)
		g.read_help_h[dteam] = h.index
	var apos: Array = g.read_pos[1 - dteam]
	var dpos: Array = g.read_pos[dteam]
	var dblk: Array = g.read_blk[dteam]
	for i in atk.size():
		apos[i] = atk[i].position
	for i in ds.size():
		dpos[i] = ds[i].position
		dblk[i] = ds[i].rating("block")
	var hd: float = h.position.distance_to(hoop)
	var his_man = ds[h.index]
	# transition: they have numbers and his man is not back: the defender nearest the rim stops the ball
	if g.gain_team() == h.team and g.rules.play_time - g.gain_time() <= READ_TRANSITION_T \
			and g.in_frontcourt(h.position, h.team) and his_man.position.distance_to(hoop) > hd:
		var n: Vector2i = Reads.numbers(h.position, hoop, apos, dpos)
		if n.x > n.y and n.y >= 1:
			var best := -1
			var best_d: float = hd
			for i in ds.size():
				var dd: float = ds[i].position.distance_to(hoop)
				if i != h.index and dd < best_d:
					best_d = dd
					best = i
			if best >= 0:
				_help_reset(g, dteam)
				g.read_help_h[dteam] = h.index
				if _plans(g, ds[best]):
					ds[best].def.plan_role = "stop"
					if g.read_stop_gain[dteam] != g.gain_time():
						g.read_stop_gain[dteam] = g.gain_time()
						g.stat("read_stops_t%d" % dteam)
				return
	# help on a drive threat, and the split
	var threat := 0.0
	if hd <= READ_HELP_FT * g.FT and g.in_frontcourt(h.position, h.team):
		threat = Reads.drive_threat(h.position, hoop, his_man.position, Reads.drive_lane(h.position, hoop, dpos, dblk))
	if threat <= 0.0:
		_help_reset(g, dteam)
		g.read_help_h[dteam] = h.index
		return
	if g.read_help_used[dteam]:
		return
	var hs: int = g.read_help_slot[dteam]
	if hs < 0:
		var spot: Vector2 = hoop + (h.position - hoop).normalized() * minf(READ_HELP_DEPTH * g.FT, hd * READ_HELP_DEPTH_SHARE)
		var best_d2 := INF
		for i in ds.size():
			if i == h.index:
				continue
			var dd2: float = ds[i].position.distance_to(spot) / ds[i].sv("help", 1.0)   # P13-10: a willing helper is picked
			if dd2 < best_d2:
				best_d2 = dd2
				hs = i
		if hs < 0:
			return
		g.read_help_slot[dteam] = hs
		g.read_help_t[dteam] = 0.0
		if _plans(g, ds[hs]):
			g.stat("read_helps_t%d" % dteam)
	g.read_help_t[dteam] += dt
	var react: float = Difficulty.value(dteam, "help_react", 0.0)   # P13-08: Easy / Normal help late (0 on Hard)
	if g.read_help_t[dteam] > READ_HELP_TIME + react:
		g.read_help_used[dteam] = true   # back to his man; no new help on this drive
		g.read_help_slot[dteam] = -1
		return
	var waited: float = g.read_help_t[dteam] - dt
	if waited + 0.001 < react:
		return   # still reacting: no help yet
	if _plans(g, ds[hs]):
		ds[hs].def.plan_role = "help"
	for i in ds.size():
		if i != h.index and i != hs and _plans(g, ds[i]):
			ds[i].def.plan_role = "split"
			ds[i].def.plan_slot = hs
			if waited - react < dt - 0.001:
				g.stat("read_splits_t%d" % dteam)   # once per help

static func _help_reset(g, dteam: int) -> void:
	g.read_help_slot[dteam] = -1
	g.read_help_t[dteam] = 0.0
	g.read_help_used[dteam] = false
	g.read_help_h[dteam] = -1

# a defender the plan may steer: a CPU on the read brain (never the human, never a legacy slot)
static func _plans(g, d) -> bool:
	return not g.is_human(d) and not d.ai_legacy

# Called by player.gd (P2-05) when a crossover starts near this CPU defender: true if it beats him (he stumbles).
# Picks his reaction time for this crossover (beaten if slower than CPU_CROSS_BEAT_REACT, about 35%);
# cpu_update keeps him going the old way while he reacts.
func beaten_by_cross(_handler, _dir: Vector2 = Vector2.ZERO) -> bool:
	_start_cross_read()
	return _cross_beat

# Called by player.gd (P2-06) when a pump fake starts. Nothing to do here: _update_block_jump reads the faker's
# fake_t every frame (a human fake has shooting false and fake_t > 0) and rolls CPU_FAKE_BITE once per fake.
func on_pump_fake(_faker) -> void:
	pass

func _start_cross_read() -> void:
	_cross_seen = true
	_cross_react = game.rng.randf_range(Difficulty.value(p.team, "cross_react_min", CPU_CROSS_REACT_MIN),
			Difficulty.value(p.team, "cross_react_max", CPU_CROSS_REACT_MAX))
	_cross_beat = _cross_react > Difficulty.value(p.team, "cross_beat_react", CPU_CROSS_BEAT_REACT)
	_cross_target = p.target
	if not _cross_beat:
		_poke_gap = 0.0   # he read it: the ball is crossing in front of him, go for it

func _update_crossover(delta: float, man) -> void:
	var h = game.ball.holder
	var crossing: bool = h == man and "cross_t" in h and h.cross_t > 0.0
	if crossing and not _cross_seen:
		_start_cross_read()
	if _cross_seen:
		if _cross_react > 0.0:
			_cross_react -= delta
			p.target = _cross_target   # still reacting: keeps going the old way
			if _cross_react <= 0.0:
				if p.stumble_t > 0.0:
					_recover_t = CPU_RECOVER_TIME   # beaten: sprint back once he has his balance
					game.stat("recover_sprints")
				else:
					game.stat("cpu_cross_reads")    # inside his reaction window, but it didn't beat him
		elif not crossing:
			_cross_seen = false
	if _recover_t > 0.0:
		_recover_t -= delta
		p.cpu_turbo_want = true
		p.speed_mult = 1.0

# Pokes at an exposed ball, timed on the dribble's floor touch when he's sharp enough.
func _update_pokes(delta: float, man, reads: bool = false) -> void:
	_poke_gap -= delta
	var h = game.ball.holder
	if h != man or p.position.distance_to(man.position) >= POKE_RANGE_PX or p.stumble_t > 0.0 \
			or p.poke_t > 0.0 or p.steal_cooldown > 0.0 or p.is_airborne():
		_poke_wait = -1.0
		return
	var exposed: bool = game.steal_exposure(p, h) >= CPU_POKE_EXPOSURE
	if _poke_wait >= 0.0:
		_poke_wait -= delta
		# P10-22 quick_hands: his steal_window_mult perk widens the floor-touch window he waits for (x1.0 without it)
		var touch: bool = game.steal_timing(h, game.STEAL_CPU_GRACE * game.steal_window_mult(p)) > 0.0
		if exposed and touch == _poke_on_time:
			if touch:
				game.stat("cpu_pokes_timed")
			_poke(h)
		elif _poke_wait < 0.0:
			_poke(h)   # waited too long: pokes anyway
		return
	if _poke_gap > 0.0:
		return
	if not exposed:
		game.stat("cpu_poke_skipped_shielded")
		_poke_gap = CPU_POKE_RECHECK
		var reach_c: float = Difficulty.value(p.team, "shield_reach", CPU_SHIELD_REACH)
		if reads and is_shielded(game, p, h):
			reach_c *= _poke_read_mult(h, true)   # P13-05: no gambling reach at their game point (the same roll)
		if is_shielded(game, p, h) and game.rng.randf() < reach_c:
			game.stat("cpu_shield_reaches")   # reaches in at a shielded ball anyway (badly timed): may foul
			_poke(h)
		return
	var poke_c: float = p.sv("poke_chance", Difficulty.value_for(p, "poke_chance", CPU_POKE_CHANCE))   # P13-10: his type's
	if reads:
		poke_c *= _poke_read_mult(h, false)   # P13-05 smarter pokes (the same roll, other odds)
		if h.post_t > 0.0:
			poke_c *= POST_SHIELD_POKE_MULT   # P13-10: a man backing him down shields the ball
	if game.rng.randf() >= poke_c:
		_poke_gap = CPU_POKE_RECHECK
		return
	_poke_on_time = game.rng.randf() < Difficulty.value(p.team, "poke_on_time", CPU_POKE_ON_TIME) * (1.0 + CPU_POKE_RATING_SPAN * p.rating_frac("steal"))
	_poke_wait = CPU_POKE_WAIT_MAX

func _poke(h) -> void:
	_poke_wait = -1.0
	var crossing: bool = "cross_t" in h and h.cross_t > 0.0
	_poke_gap = CPU_POKE_CROSS_GAP if crossing else CPU_POKE_GAP
	game.stat("cpu_pokes")
	if p._boss_on and p.bk("press") > 0.0 and not game.in_frontcourt(h.position, h.team):
		game.stat("boss_press_pokes_t%d" % p.team)   # P13-12: a poke of his press, in their backcourt
	if try_reach_foul(game, p, h):
		return
	game.attempt_steal(p)

# The other team's shooter worth jumping at: the handler, or the shooter of a ball still in its block window.
func _shot_threat():
	var ball = game.ball
	if ball.state == ball.HELD and ball.holder != null and ball.holder.team != p.team:
		return ball.holder
	if ball.state == ball.SHOT and ball.shooter != null and ball.shooter.team != p.team \
			and ball.shot_t * ball.shot_time < JUMPER_BLOCK_WINDOW:
		return ball.shooter
	return null

# CPU block jumps: when the shooter near me starts a shot, a pump fake or a rim move, jump after a reaction delay.
func _update_block_jump(delta: float) -> void:
	var ball = game.ball
	var s = _shot_threat()
	var phase := ""
	if s != null:
		if s.rim_kind != "":
			phase = "rim"
		elif "fake_t" in s and s.fake_t > 0.0:
			phase = "fake"
		elif s.euro_t >= 0.0:
			phase = ""   # P11-17: a Euro-step's steps (on the floor, the ball held): he reads the take-off ("rim")
		elif s.shooting or ball.state == ball.SHOT:
			phase = "shot"
	if phase != _watch_phase:
		_watch_phase = phase
		_jump_wait = -1.0
		var reach_ft: float = CPU_JUMP_FT
		if phase == "rim" and p.signature == p.SIG_CHASE_DOWN and p.is_behind(s):
			reach_ft = p.CHASE_DOWN_JUMP_FT   # P10-17: the chase-down man goes up at a rim move from behind
		elif phase == "shot":
			reach_ft += p.swat_reach("")   # P12-17 swat: he reaches a jumper from further (+ 0 for everyone else)
		if phase != "" and p.position.distance_to(s.position) < reach_ft * game.FT:
			_jump_wait = game.rng.randf_range(Difficulty.value(p.team, "jump_react_min", CPU_JUMP_REACT_MIN),
					Difficulty.value(p.team, "jump_react_max", CPU_JUMP_REACT_MAX))
	if _jump_wait < 0.0:
		return
	_jump_wait -= delta
	if _jump_wait > 0.0:
		return
	if phase == "shot" and s.shooting and game.is_human(s) and s.shot_charge < CPU_JUMP_CHARGE:
		return   # a human's meter: wait for his rhythm (a short tap turns into a fake and is judged as one)
	_jump_wait = -1.0
	var chance: float = p.sv("jump_chance", Difficulty.value(p.team, "jump_chance", CPU_JUMP_CHANCE))   # P13-10: his type's
	if phase == "fake":
		chance = p.sv("fake_bite", Difficulty.value(p.team, "fake_bite", CPU_FAKE_BITE))
	elif phase == "shot":
		chance = Difficulty.value(p.team, "jumper_jump_chance", CPU_JUMPER_JUMP_CHANCE)
		if p.signature == p.SIG_SWAT:
			chance *= p.SWAT_CPU_JUMP_CHANCE / CPU_JUMPER_JUMP_CHANCE   # P12-17: the swat man goes up at more jumpers
		else:
			chance = p.sv("jumper_jump_chance", chance)   # (the swat's own number replaces the type's)
	chance *= 1.0 + CPU_JUMP_RATING_SPAN * p.rating_frac("block")
	var base_chance: float = chance
	if phase == "fake" and s.perk_key != "":
		chance = minf(1.0, chance * s.perk("fake_bite_mult", 1.0))   # P12-22 pump_fake: his fakes bite more often
		if chance != base_chance:
			game.stat("perk_%s_tries_t%d" % [s.perk_id, s.team])   # every bite roll the perk sized
	var roll: float = game.rng.randf()
	if roll < chance and p.start_block_jump():
		game.stat("cpu_block_jumps")
		if phase == "fake":
			game.stat("cpu_fake_bites")
			game.stat("cpu_fake_bites_t%d" % p.team)
			if roll >= base_chance:   # only the perk got him up
				s.perk_log("pump fake got %s up (chance %.2f, was %.2f)" % [p.pname if p.pname != "" else p.pid,
						chance, base_chance])
	elif phase == "fake":
		game.stat("cpu_fake_reads")

# "good", "bad" or "wait" (still rising, not high yet): how well timed this defender's block jump is right now.
# P9-24 block_window_mult (a mentor perk): his "good" stretch of the jump lasts that much longer, on each side of the
# peak (x1.0 = today's heights, untouched)
static func _jump_timing(d) -> String:
	return _jump_timing_at(d, d.perk("block_window_mult", 1.0))

static func _jump_timing_at(d, window_mult: float) -> String:
	var rising: bool = d.block_jump_t < d.BLOCK_JUMP_TIME * 0.5
	var need: float = BLOCK_HEIGHT_MIN
	if d.game.is_human(d):
		need = BLOCK_HUMAN_RISE_MIN if rising else BLOCK_HUMAN_FALL_MIN
	if window_mult != 1.0:
		need = _widened_need(need, window_mult)
	if d.block_height_frac() >= need:
		return "good"
	if rising:
		return "wait"
	return "bad"

# the height fraction that makes the time above it `mult` times as long: the jump is sin(PI x t), so a need n is good
# from asin(n) / PI to the peak (0.5); that half-window x mult, back to a height (never below 0)
static func _widened_need(need: float, mult: float) -> float:
	var half: float = 0.5 - asin(clampf(need, 0.0, 1.0)) / PI
	var edge: float = maxf(0.0, 0.5 - half * mult)
	return sin(PI * edge)

# P9-24: this good try was good only thanks to his block_window_mult perk (counted, and logged the first time)
static func _perk_block_check(d, good: bool, what: String) -> void:
	if good and d.perk_key != "" and _jump_timing_at(d, 1.0) != "good":
		d.perk_log("well timed %s block try (window x%.2f)" % [what, d.perk("block_window_mult", 1.0)])

static func _reach_bonus(g, d) -> float:
	return BLOCK_HUMAN_REACH_FT if g.is_human(d) else 0.0

static func _count_try(g, d, good: bool) -> void:
	g.stat("block_tries_good" if good else "block_tries_bad")
	if g.is_human(d):
		g.stat("human_block_tries_good" if good else "human_block_tries_bad")

# The defender who blocks this dunk/layup as it leaves the hand, or null. kind is "dunk" or "layup".
static func rim_blocker(g, shooter, kind: String):
	var dunk := kind == "dunk"
	for d in g.teams[1 - shooter.team]:
		if d.block_jump_t < 0.0 or d.stumble_t > 0.0:
			continue   # only a defender in a block jump can block (no dice for the ones on the floor)
		if d.position.distance_to(shooter.position) > (RIM_BLOCK_REACH_FT + _reach_bonus(g, d) + d.chase_down_reach(shooter)) * g.FT:
			continue   # (P10-17 chase_down: more reach from behind; + 0 for everyone else)
		var tim := _jump_timing(d)
		if tim == "wait" and not dunk:
			continue   # still rising: a layup can be blocked on the way up (check_jump_shot_block)
		d.def.rolled_shot = g.shot_serial + 1   # the shot about to be released, if this try fails
		d.def._air_saw_release = true
		var good := tim == "good"
		_count_try(g, d, good)
		_perk_block_check(d, good, kind)
		var chance: float = d.block_chance(good) * (DUNK_BLOCK_MULT if dunk else 1.0)
		var base_chance: float = chance
		chance = _chase_chance(d, shooter, chance)   # P10-17 chase_down from behind; the same chance for everyone else
		var roll: float = g.rng.randf()
		var sm: float = shooter.sig_block_mult(kind)   # P9-20 hook, P10-17 shoulder: x1.0 for everyone else
		var pm: float = _side_step_mult(shooter, kind)   # P11-22 side_step: x1.0 without the perk
		_side_step_log(shooter, d, pm, roll, chance * sm)
		if roll < chance * sm * pm:
			_chase_log(g, d, shooter, true, roll >= base_chance * sm * pm, kind)
			_shoulder_log(g, shooter, d, sm, true, kind)
			clear_pending_fouls(g, shooter)   # blocked: no foul on this shot
			return d
		_chase_log(g, d, shooter, false, false, kind)
		_shoulder_log(g, shooter, d, sm, false, kind)
		if roll < chance * pm:
			_sig_escape(g, shooter, d)   # his layup went over a block that would have been (pm: not the perk's)
		if not good:
			# a bad jump into him at the release (late: still rising; early: coming down): maybe a foul, called once
			# the shot is in the air (player.release_rim_shot -> call_pending_fouls)
			var why: String = "late" if tim == "wait" else _early_reason(d, shooter)
			if _foul_roll(g, d, shooter, g.shot_serial + 1, why):
				d.def.foul_pending = why
	return null

# ---------------- signature moves (P9-20) ----------------
# Only for a player whose "signature" (player.gd) is the move; everyone else plays today's rules.

# the hook (or P10-17 shoulder) man's shot got past a block try that would have stopped anyone else (counted, logged)
static func _sig_escape(g, shooter, d) -> void:
	var sig: String = str(shooter.signature)
	g.stat("sig_%s_escapes_t%d" % [sig, shooter.team])
	var how: String = "over"
	if sig == shooter.SIG_SHOULDER:
		how = "through"
	elif sig == shooter.SIG_EURO_STEP:
		how = "past"   # P11-17: the Euro-step layup
	shooter.sig_log(sig, "%s the block try of %s" % [how, d.pname if d.pname != "" else d.pid])

# P10-17 chase_down: his block chance at `shooter` from behind (x CHASE_DOWN_MULT, at most 1.0); `chance` for anyone else
static func _chase_chance(d, shooter, chance: float) -> float:
	var m: float = d.chase_down_mult(shooter)
	return chance if m == 1.0 else minf(1.0, chance * m)

# P10-17 chase_down: a block try of his from behind (counted, logged; `extra`: only the chase-down made it a block)
static func _chase_log(g, d, shooter, blocked: bool, extra: bool, what: String) -> void:
	if d.chase_down_mult(shooter) == 1.0:
		return
	if blocked:
		g.stat("sig_chase_down_blocks_t%d" % d.team)
	if extra:
		g.stat("sig_chase_down_extra_t%d" % d.team)
	d.sig_log(d.SIG_CHASE_DOWN, "chase-down try from behind on %s's %s: %s" % [
			shooter.pname if shooter.pname != "" else shooter.pid, what,
			("blocked (only from behind)" if extra else "blocked") if blocked else "missed"])

# P12-17 swat: his block chance at a shot of `kind` (a jumper: x SWAT_BLOCK_MULT, at most 1.0); `chance` for anyone else
static func _swat_chance(d, kind: String, chance: float) -> float:
	var m: float = d.swat_mult(kind)
	return chance if m == 1.0 else minf(1.0, chance * m)

# P12-17 swat: a block try of his at a jumper (counted, logged; `extra`: only the swat made it a block, by its chance or
# its reach)
static func _swat_log(g, d, shooter, blocked: bool, extra: bool, chance: float, base: float) -> void:
	if chance == base and d.swat_reach(g.ball.shot_kind) == 0.0:
		return
	g.stat("sig_swat_tries_t%d" % d.team)
	if g.is_human(d):
		g.stat("human_swat_tries")
	if blocked:
		g.stat("sig_swat_blocks_t%d" % d.team)
		if g.is_human(d):
			g.stat("human_swat_blocks")
	if blocked and extra:
		g.stat("sig_swat_extra_t%d" % d.team)
	d.sig_log(d.SIG_SWAT, "swat try at %s's jumper (chance %.2f, was %.2f): %s" % [
			shooter.pname if shooter.pname != "" else shooter.pid, chance, base,
			("blocked (only the swat)" if extra else "blocked") if blocked else "missed"])

# P10-17 shoulder: a block try at his close shot or dunk (block chance x SHOULDER_BLOCK_MULT; counted, logged)
static func _shoulder_log(g, shooter, d, sm: float, blocked: bool, what: String) -> void:
	if sm == 1.0 or str(shooter.signature) != shooter.SIG_SHOULDER:
		return
	if not blocked:
		g.stat("sig_shoulder_holds_t%d" % shooter.team)
	shooter.sig_log(shooter.SIG_SHOULDER, "%s through %s's block try (chance x%.2f): %s" % [what,
			d.pname if d.pname != "" else d.pid, sm, "blocked anyway" if blocked else "not blocked"])

# P12-22 closeout (a mentor perk): his block chance at a jump shot (not a layup) x his jumper_block_mult, at most 1.0;
# `chance` for every other shot and everyone without the perk
static func _closeout_chance(d, layup: bool, chance: float) -> float:
	if layup or d.perk_key == "":
		return chance
	var m: float = d.perk("jumper_block_mult", 1.0)
	return chance if m == 1.0 else minf(1.0, chance * m)

# P12-22 closeout: a jumper block only the perk made (roll between the two chances) is counted and, the first time,
# logged
static func _closeout_log(d, shooter, roll: float, chance: float, base: float, mult: float) -> void:
	if chance == base:
		return
	d.game.stat("perk_%s_tries_t%d" % [d.perk_id, d.team])   # every jumper block try the perk sized
	if roll < base * mult or roll >= chance * mult:
		return
	d.perk_log("blocked %s's jumper (chance %.2f, was %.2f)" % [shooter.pname if shooter.pname != "" else shooter.pid,
			chance * mult, base * mult])

# P11-22 side_step (a mentor perk): x his layup_block_mult on a block try at his layup (at the release in rim_blocker()
# and in the air in check_jump_shot_block()); 1.0 for every other shot and everyone without the perk
static func _side_step_mult(shooter, kind: String) -> float:
	if kind != "layup" or shooter.perk_key == "":
		return 1.0
	return shooter.perk("layup_block_mult", 1.0)

# P11-22 side_step: a block try at his layup that only the perk turned away (roll between the two chances) is counted
# and, the first time, logged
static func _side_step_log(shooter, d, pm: float, roll: float, chance: float) -> void:
	if pm == 1.0 or roll < chance * pm or roll >= chance:
		return
	shooter.perk_log("layup past %s's block try (chance %.2f, x%.2f)" % [d.pname if d.pname != "" else d.pid,
			chance, pm])

# Gate's blocks stay in play: right after main.block_shot knocked the ball loose (away from him, often out of
# bounds), a keep_block blocker tips it instead to the most open teammate within KEEP_TIP_MAX_FT (at least
# KEEP_TIP_OPEN_FT open; a tip flies like a pass, so it can still be picked off), or keeps it himself (he catches his
# own block). Nobody else's block changes.
static func keep_block(g, d) -> void:
	if d == null or str(d.signature) != d.SIG_KEEP_BLOCK:
		return
	var ball = g.ball
	if ball.state != ball.LOOSE:
		return
	var to = null
	var best_open: float = KEEP_TIP_OPEN_FT
	for mate in g.teams[d.team]:
		if mate == d or mate.is_airborne() or mate.position.distance_to(ball.position) > KEEP_TIP_MAX_FT * g.FT:
			continue
		var o: float = g.openness(mate)
		if o >= best_open:
			best_open = o
			to = mate
	if to != null:
		ball.pass_to(d, to, 0)   # the tip (never a lob)
		g.stat("sig_keep_block_tips_t%d" % d.team)
		d.sig_log(d.SIG_KEEP_BLOCK, "block tipped to %s" % (to.pname if to.pname != "" else to.pid))
	else:
		ball.hold(d)
		g.stat("sig_keep_block_keeps_t%d" % d.team)
		d.sig_log(d.SIG_KEEP_BLOCK, "block kept: he caught his own swat")

# ---------------- fouls (P3-06) ----------------

# free throws are on (rules.ft_active, P3-05; false while that isn't merged)
static func ft_on(g) -> bool:
	return g.rules != null and "ft_active" in g.rules and bool(g.rules.ft_active)

# A bad block jump that reaches the shooter: rolls FOUL_BAD_JUMP_CHANCE once per shot (serial). Good timing never
# calls this. The CPU doesn't change its jumping to avoid fouls.
static func _foul_roll(g, d, shooter, serial: int, why: String) -> bool:
	if d.def.foul_rolled == serial:
		return false
	if d.position.distance_to(shooter.position) > FOUL_CONTACT_FT * g.FT:
		return false   # a bad jump, but not into his body: just a miss
	d.def.foul_rolled = serial
	g.stat("bad_jump_contacts_" + why)
	var chance: float = Difficulty.value(d.team, "foul_bad_jump", FOUL_BAD_JUMP_CHANCE)
	chance *= Twists.value("foul_mult", 1.0)   # era_grand: fewer whistles; 1.0 without a twist
	return g.rng.randf() < chance * (FOUL_LATE_MULT if why == "late" else 1.0)

# a jump that is already coming down at the release: "fake" if it started at the shooter's pump fake, else "early"
static func _early_reason(d, shooter) -> String:
	if "since_fake" in shooter:
		var after_fake: float = shooter.since_fake - d.block_jump_t
		if after_fake >= 0.0 and after_fake <= FOUL_FAKE_WINDOW:
			return "fake"
	return "early"

# called by player.release_rim_shot once the dunk/layup is in the air: the first pending bad-jump foul is called
static func call_pending_fouls(g, shooter) -> void:
	var fouler = null
	var why := ""
	for d in g.teams[1 - shooter.team]:
		if d.def.foul_pending != "" and fouler == null:
			fouler = d
			why = d.def.foul_pending
		d.def.foul_pending = ""
	if fouler != null:
		commit_foul(g, fouler, shooter, "shooting", why)

static func clear_pending_fouls(g, shooter) -> void:
	for d in g.teams[1 - shooter.team]:
		d.def.foul_pending = ""

# Counts the foul, shows why over the fouler, and calls the rules (P3-05; guarded so this branch runs alone).
# kind: "shooting" or "reach"; why: a FOUL_REASONS key.
static func commit_foul(g, d, fouled, kind: String, why: String) -> void:
	var human: bool = g.is_human(d)
	if g.rules != null and g.rules.has_method("call_foul"):
		if not g.rules.call_foul(d, fouled, kind):
			return   # the call was ignored (dead ball, free throws, a foul already pending): no popup, no stats
	else:
		g.stat("fouls_uncalled")   # rules.call_foul missing: counted, play goes on
		if human:
			g.stat("human_fouls")
	if kind == "reach":
		g.stat("fouls_shield_poke")
		g.stat("fouls_shield_poke_t%d" % d.team)
		if human:
			g.stat("human_fouls_reach")
	else:
		g.stat("foul_bad_jumps")
		g.stat("fouls_block")
		g.stat("fouls_block_t%d" % d.team)
		g.stat("fouls_block_" + why)
		if human:
			g.stat("human_fouls_block")
	if g.fx != null:
		var col: Color = FOUL_POPUP_COLOR if human else g.TEAM_COLORS[d.team]
		g.fx.popup(String(FOUL_REASONS.get(why, "FOUL")), d.position + Vector2(0, -FOUL_POPUP_RISE_FT * g.FT), col,
				FOUL_POPUP_SIZE + (6 if human else 0))

# The handler's body is between the defender and the ball: a poke now reaches through him.
static func is_shielded(g, d, h) -> bool:
	var ball = g.ball
	if h == null or d == null or ball.state != ball.HELD or ball.holder != h or h.team == d.team:
		return false
	if h.shooting or h.rim_kind != "" or ("fake_t" in h and h.fake_t > 0.0) or ("cross_t" in h and h.cross_t > 0.0):
		return false   # the ball is up or crossing in front: not shielded
	if d.position.distance_to(h.position) > g.STEAL_POKE_PX:
		return false
	var to_ball: Vector2 = ball.position - h.position
	var to_def: Vector2 = d.position - h.position
	if to_ball.length() < 0.01 or to_def.length() < 0.01:
		return false
	return rad_to_deg(absf(to_ball.angle_to(to_def))) >= FOUL_SHIELD_DEG

# A poke (human STEAL or CPU) that reaches the handler while the ball is behind his body (main.steal_exposure 0 and
# main._ball_behind_body, the same test main.attempt_steal uses): the one reach-foul roll. True if the poke was settled
# here (a foul, or a whiff off his body: a shielded ball can't be stolen), so the caller skips game.attempt_steal.
static func try_reach_foul(g, d, h) -> bool:
	var ball = g.ball
	if not g.REACH_FOULS or h == null or d == null or ball.state != ball.HELD or ball.holder != h or h.team == d.team:
		return false
	if d.stumble_t > 0.0 or d.steal_cooldown > 0.0 or ft_on(g):
		return false
	if d.position.distance_to(h.position) > g.STEAL_POKE_PX or g.steal_exposure(d, h) > 0.0 or not g._ball_behind_body(d, h):
		return false
	var human: bool = g.is_human(d)
	# what main.attempt_steal does for this poke (it could only miss)
	d.steal_cooldown = g.STEAL_COOLDOWN
	d.poke_t = g.STEAL_POKE_FREEZE
	g.stat("steal_pokes_t%d" % d.team)
	g.stat("steal_shielded")
	g.stat("steal_shielded_body")
	g.stat("shield_pokes_t%d" % d.team)
	if human:
		g.stat("human_steal_pokes")
		g.stat("human_shield_pokes")
	var chance: float = REACH_FOUL_HUMAN_CHANCE if human else Difficulty.value(d.team, "reach_foul", REACH_FOUL_CHANCE)
	chance *= Twists.value("foul_mult", 1.0)   # era_grand: fewer whistles; 1.0 without a twist
	if g.rng.randf() < chance:
		commit_foul(g, d, h, "reach", "reach")
	return true

# Jump-shot (and layup) blocks on timing, every frame from main.gd: while the shot is in its first
# JUMPER_BLOCK_WINDOW seconds, an airborne defender near the ball gets one try per shot. Also counts early jumps.
static func check_jump_shot_block(g) -> void:
	var ball = g.ball
	for pl in g.players:
		var air: bool = pl.block_jump_t >= 0.0
		var dd = pl.def
		if air and not dd._was_air:
			dd._air_saw_release = false
		if air and ball.state == ball.SHOT:
			dd._air_saw_release = true
		if dd._was_air and not air and not dd._air_saw_release:
			g.stat("jumps_early")   # landed before any shot left the hand (jumped too soon, or at a fake)
			g.stat("jumps_early_t%d" % pl.team)
		dd._was_air = air
	if ball.state != ball.SHOT or ball.shooter == null or ft_on(g):
		return   # (free throws: no blocks, no fouls)
	if ball.shot_kind == "dunk" or (ball.shot_kind == "layup" and not LAYUP_AIR_BLOCKS):
		return
	var layup: bool = ball.shot_kind == "layup"
	var window: float = LAYUP_AIR_WINDOW if layup else JUMPER_BLOCK_WINDOW
	var since: float = ball.shot_t * ball.shot_time
	if since >= window:
		_check_late_fouls(g, since, window)
		return
	for d in g.teams[1 - ball.shooter.team]:
		if d.block_jump_t < 0.0 or d.def.rolled_shot == g.shot_serial:
			continue
		var reach: float = (JUMPER_BLOCK_REACH_FT + _reach_bonus(g, d) + d.chase_down_reach(ball.shooter)) * g.FT
		var dist: float = d.position.distance_to(ball.position)
		if dist > reach + d.swat_reach(ball.shot_kind) * g.FT:
			continue   # (P12-17 swat: more reach on a jumper; + 0 for everyone else)
		var tim := _jump_timing(d)
		if tim == "wait":
			continue
		d.def.rolled_shot = g.shot_serial
		var good := tim == "good"
		_count_try(g, d, good)
		_perk_block_check(d, good, "layup" if layup else "jumper")
		var c: float = d.block_chance(good) * (LAYUP_AIR_BLOCK_MULT if layup else 1.0)
		var base_c: float = c
		var shooter = ball.shooter
		c = _chase_chance(d, shooter, c)   # P10-17 chase_down from behind; the same chance for everyone else
		var sw_c: float = c
		c = _swat_chance(d, ball.shot_kind, c)   # P12-17 swat on a jumper; the same chance for everyone else
		var cl_c: float = c
		c = _closeout_chance(d, layup, c)   # P12-22 closeout on a jumper; the same chance without the perk
		var roll: float = g.rng.randf()
		var sm: float = shooter.sig_block_mult(ball.shot_kind)   # P9-20 hook, P10-17 shoulder: x1.0 for everyone else
		var pm: float = _side_step_mult(shooter, ball.shot_kind)   # P11-22 side_step: x1.0 without the perk
		_side_step_log(shooter, d, pm, roll, c * sm)
		var what: String = "layup" if layup else "jumper"
		_closeout_log(d, shooter, roll, c, cl_c, sm * pm)
		_swat_log(g, d, shooter, roll < c * sm * pm, roll >= sw_c * sm * pm or dist > reach, cl_c, sw_c)
		if roll < c * sm * pm:
			_chase_log(g, d, shooter, true, roll >= base_c * sm * pm, what)
			_shoulder_log(g, shooter, d, sm, true, what)
			g.stat("layup_air_blocks" if layup else "jumper_blocks")
			g.block_shot(d)
			keep_block(g, d)   # P9-20: a keep_block blocker's swat stays in play
			return
		_chase_log(g, d, shooter, false, false, what)
		_shoulder_log(g, shooter, d, sm, false, what)
		if roll < c * pm:
			_sig_escape(g, ball.shooter, d)   # the hook went over a block that would have been
		var why: String = _early_reason(d, ball.shooter)
		if not good and _foul_roll(g, d, ball.shooter, g.shot_serial, why):
			commit_foul(g, d, ball.shooter, "shooting", why)   # came down on him
			return

# Just after the block window: a defender who jumped after the ball was gone (too late to block it) and is still
# rising into the shooter can foul him (once per shot)
static func _check_late_fouls(g, since: float, window: float) -> void:
	if since >= window + FOUL_LATE_WINDOW:
		return
	var ball = g.ball
	for d in g.teams[1 - ball.shooter.team]:
		if d.block_jump_t < 0.0 or d.def.rolled_shot == g.shot_serial or d.def.foul_rolled == g.shot_serial:
			continue
		if d.block_jump_t >= since or _jump_timing(d) != "wait":
			continue   # jumped before the release, or already high: not a late jump into him
		if _foul_roll(g, d, ball.shooter, g.shot_serial, "late"):
			commit_foul(g, d, ball.shooter, "shooting", "late")
			return
