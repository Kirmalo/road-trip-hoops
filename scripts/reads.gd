# P13-03: the read layer (docs/ai-plan.md 1.2-1.4). Static, pure functions: each read is a number from positions
# (sim pixels), clocks and ratings. Nothing here rolls, logs, counts or writes anything, and nothing reads the game
# node: the caller (player.gd, defense.gd, main.gd from P13-04 / P13-05 on) passes in what it knows. So a read can run
# for any player at any time, and a seeded game stays deterministic.
#
# Loaded at run time (`load("res://scripts/reads.gd")`) or preloaded (`const Reads = preload(...)`); preloads nothing.
#
# read_strength (owner Q4 a, P13-08 wires the levels): every read that turns into a choice takes an optional
# read_strength, 1.0 = the full read (the default, and the only value used until P13-08). Lower values make the
# read worse at telling good from bad (the shot bar flattens toward READ_WEAK_BAR, the pass edge grows), never
# better or harder.
extends RefCounted

const FT := 12.0                     # pixels per foot (main.gd FT)

# --- shot value (plan 1.3) ---
const READ_QUALITY := 1.15           # the shot quality the read assumes (the middle of player.gd CPU_SHOT_QUALITY 1.05-1.25)
# the shot bar in points: an open 15 ft jumper is about 0.56, a tight one 0.38, an open 2 at the arc about 0.97 (0.95 at 24 ft)
const READ_SHOOT_EV := 0.55
const READ_LATE_MULT := 0.4          # the bar x this at READ_LATE_SECS left on the shot clock ...
const READ_BAR_FROM := 0.5           # ... it starts falling once the clock is under this share of its length ...
const READ_LATE_SECS := 4.0          # ... and is all the way down at this many seconds left (today's CPU_CLOCK_SHOOT) ...
const READ_BAR_STEPS := 4            # ... in this many steps (not a slide, so the bar holds still between decisions)
const READ_WEAK_BAR := 0.40          # read_strength 0: the bar is this flat value whatever the clock or selectivity

# --- est_make(): main.gd shot_probability()'s numbers for a spot the player is not on yet (self_test() checks the
# mirror against main.gd). Perks, pull-up / break windows and the rating are the caller's (rate_mult, twist_mult) ---
const MAKE_CLOSE_FT := 5.0           # main.gd SHOT_CLOSE_FT
const MAKE_CLOSE_BASE := 0.66        # main.gd SHOT_CLOSE_BASE
const MAKE_MID_BASE := 0.56          # main.gd SHOT_MID_BASE
const MAKE_MID_FALLOFF := 0.0075     # main.gd SHOT_MID_FALLOFF
const MAKE_LONG_BASE := 0.42         # main.gd SHOT_LONG_BASE
const MAKE_LONG_FALLOFF := 0.025     # main.gd SHOT_LONG_FALLOFF
const MAKE_ARC_FT := 23.75           # the arc (main.gd is_three())
const MAKE_MIN := 0.02               # main.gd SHOT_MIN
const MAKE_CAP := 0.92               # main.gd SHOT_CAP
const MAKE_TIGHT_FT := 3.0           # main.gd CONTEST_TIGHT_FT
const MAKE_NEAR_FT := 6.0            # main.gd CONTEST_NEAR_FT
const MAKE_TIGHT_MULT := 0.68        # main.gd CONTEST_TIGHT_MULT
const MAKE_NEAR_MULT := 0.8          # main.gd CONTEST_NEAR_MULT
const MAKE_RIM_TIGHT_MULT := 0.85    # main.gd RIM_CONTEST_TIGHT_MULT
const MAKE_RIM_NEAR_MULT := 0.9      # main.gd RIM_CONTEST_NEAR_MULT
const POINTS_INSIDE := 1             # rules.gd POINTS_INSIDE
const POINTS_BEYOND := 2             # rules.gd POINTS_BEYOND

# --- pass value ---
const READ_PASS_EDGE := 0.25         # a pass must be worth 25% more than my shot
const READ_PASS_COST := 0.05         # points a pass costs (time, a catch)
const READ_LANE_NEAR_FT := 5.0       # opponents this close to the passer are ignored (pass_lane_clear(): he passes past them)
const READ_LANE_SAFE_FT := 4.0       # an opponent this far off the pass line costs nothing (player.gd CPU_KICK_LANE_FT) ...
const READ_LANE_PICK_FT := 1.0       # ... this close (or closer) makes the pass worth 0 (a sure pick-off)
const READ_PASS_LONG_FT := 30.0      # a pass longer than this ...
const READ_PASS_LONG_LOSS := 0.15    # ... loses up to this much safety by READ_PASS_LONG_FT x 2 (more time to jump it)
const READ_WEAK_EDGE := 1.0          # read_strength 0: the edge a pass needs (falls to READ_PASS_EDGE at full strength)

# --- drive lane and rim protector ---
const READ_LANE_FT := 5.0            # half width of the drive corridor (player.gd lane_open())
const READ_LANE_BODY_MULT := 0.55    # a body square in the corridor x the lane by this (less toward the corridor's edge)
const READ_RIM_GUARD_FT := 8.0       # a rim protector stands this close to the rim ...
const READ_RIM_GUARD_COST := 0.45    # ... and takes up to this much off the lane (at block rating 100; half at 0)
const READ_RIM_BEATEN_FT := 1.0      # a protector the handler is this much closer to the rim than is beaten (no cost)

# --- numbers (transition) ---
const READ_AHEAD_SLACK_FT := 3.0     # a man this little behind the ball still counts as up with it

# --- drive threat (defense) ---
const READ_THREAT_FT := 16.0         # a drive inside this is a threat (defense.gd READ_HELP_FT, P13-05)
const READ_THREAT_LANE := 0.7        # ... when the handler is past his man or his drive lane is at least this open
const READ_THREAT_MIN := 0.5         # the threat at READ_THREAT_FT (it grows to 1.0 at the rim)

# --- man threat (defense) ---
const READ_MAN_RIM_FT := 10.0        # inside this a man is a finisher threat ...
const READ_MAN_DEEP_FT := 28.0       # ... beyond this a shooter's threat falls off ...
const READ_MAN_DEEP_LOSS := 0.08     # ... by this per foot
const READ_MAN_MID := 0.45           # a man between the rim zone and the arc, average shooter

# --- wide open teammate (owner Q3, P13-24 draws the ball call) ---
const READ_WIDE_OPEN_FT := 8.0       # no opponent within this ...
const READ_WIDE_RANGE_FT := 26.0     # ... inside this from the hoop he attacks ...
const READ_WIDE_SAFE := 0.8          # ... and the pass from the ball to him at least this safe

# =====================================================================================================================
# need and points

# Points this team still needs to win: target - mine, or more with a win-by rule (rules.gd WIN_BY 1 today). At least 1.
static func need(target: int, mine: int, theirs: int, win_by: int = 1) -> int:
	return maxi(1, maxi(target - mine, theirs + win_by - mine))

# The team needs one score (a 1 wins): game point. When the OTHER team is at game point, defense plays safe.
static func game_point(need_pts: int) -> bool:
	return need_pts <= POINTS_INSIDE

# A shot's points: 2 beyond the arc, else 1 (rules.gd)
static func points_of(three: bool) -> int:
	return POINTS_BEYOND if three else POINTS_INSIDE

# What `points` are worth to this game: never more than the points still needed (at need 1 a 2 is worth 1)
static func points_worth(points: int, need_pts: int) -> float:
	return float(mini(points, maxi(need_pts, 1)))

# The shot wins the game when it goes in
static func wins_game(points: int, need_pts: int) -> bool:
	return points >= need_pts

# =====================================================================================================================
# shot value

# Expected points of a shot: its make chance (main.shot_probability(p, READ_QUALITY), or est_make() for a spot he is not
# on) x what its points are worth to this game
static func shot_value(make_prob: float, points: int, need_pts: int) -> float:
	return clampf(make_prob, 0.0, 1.0) * points_worth(points, need_pts)

# main.gd shot_probability() for a spot: d_ft from the hoop, beyond the arc or not, the nearest opponent contest_ft
# away, a rim move or a jumper. rate_mult: the shooting rating's (Ratings.shot_mult(), 1.0 for a rim move);
# twist_mult: the twist's on this kind of shot (long_shot_mult, inside_mult, ...), 1.0 without one; bonus: a perk's
# chance, added like main.gd does. Pure: no perks, windows or positions are looked up here.
static func est_make(d_ft: float, three: bool, contest_ft: float, rim: bool, rate_mult: float = 1.0,
		twist_mult: float = 1.0, quality: float = READ_QUALITY, bonus: float = 0.0) -> float:
	var base: float
	if d_ft < MAKE_CLOSE_FT:
		base = MAKE_CLOSE_BASE
	elif not three:
		base = MAKE_MID_BASE - (d_ft - MAKE_CLOSE_FT) * MAKE_MID_FALLOFF
	else:
		base = MAKE_LONG_BASE - maxf(0.0, d_ft - MAKE_ARC_FT) * MAKE_LONG_FALLOFF
	base = maxf(base * twist_mult, MAKE_MIN)
	if contest_ft < MAKE_TIGHT_FT:
		base *= MAKE_RIM_TIGHT_MULT if rim else MAKE_TIGHT_MULT
	elif contest_ft < MAKE_NEAR_FT:
		base *= MAKE_RIM_NEAR_MULT if rim else MAKE_NEAR_MULT
	var rate: float = 1.0 if rim else rate_mult
	return clampf(base * quality * rate + bonus, MAKE_MIN, MAKE_CAP)

# The nearest of `opps` (Array of Vector2, sim pixels) to pos, in feet (99 with none; main.gd openness())
static func open_ft(pos: Vector2, opps: Array) -> float:
	var best := INF
	for o in opps:
		var op: Vector2 = o
		best = minf(best, op.distance_to(pos))
	return 99.0 if best == INF else best / FT

# =====================================================================================================================
# clock urgency and the shot bar

# 0 early in the shot clock, 1 at READ_LATE_SECS left or less, in READ_BAR_STEPS steps from READ_BAR_FROM of its
# length (clock_len: main.shot_clock_length(), so Memphis's 18 s counts)
static func urgency(clock_left: float, clock_len: float) -> float:
	var from: float = maxf(clock_len * READ_BAR_FROM, READ_LATE_SECS + 0.01)
	if clock_left >= from:
		return 0.0
	if clock_left <= READ_LATE_SECS:
		return 1.0
	var frac: float = (from - clock_left) / (from - READ_LATE_SECS)     # 0..1 through the falling part
	var steps: int = maxi(1, READ_BAR_STEPS)
	return minf(1.0, ceilf(frac * float(steps)) / float(steps))

# The shot value a jumper must reach: READ_SHOOT_EV x the player's selectivity (his type, 1.0 = average) x the clock
# (READ_LATE_MULT when late). read_strength < 1 flattens it toward READ_WEAK_BAR (a weaker read can't tell the clock
# or a good look apart as well)
static func shot_bar(urg: float, selectivity: float = 1.0, read_strength: float = 1.0) -> float:
	var full: float = READ_SHOOT_EV * selectivity * lerpf(1.0, READ_LATE_MULT, clampf(urg, 0.0, 1.0))
	return lerpf(READ_WEAK_BAR, full, clampf(read_strength, 0.0, 1.0))

# A jumper worth `value` clears the bar
static func clears_bar(value: float, urg: float, selectivity: float = 1.0, read_strength: float = 1.0) -> bool:
	return value >= shot_bar(urg, selectivity, read_strength)

# =====================================================================================================================
# pass value

# How safe a pass from `from` to `to` is, 0..1: each opponent off the line by less than READ_LANE_SAFE_FT takes some
# off (READ_LANE_PICK_FT or closer: 0), the nearest one counts; opponents within READ_LANE_NEAR_FT of the passer are
# ignored (like player.gd pass_lane_clear()); a long pass loses a little more
static func pass_safety(from: Vector2, to: Vector2, opps: Array) -> float:
	var seg: Vector2 = to - from
	var len2: float = maxf(seg.length_squared(), 1.0)
	var safe := 1.0
	for o in opps:
		var op: Vector2 = o
		if op.distance_to(from) < READ_LANE_NEAR_FT * FT:
			continue
		var t: float = clampf((op - from).dot(seg) / len2, 0.0, 1.0)
		var off_ft: float = op.distance_to(from + seg * t) / FT
		var s: float = clampf((off_ft - READ_LANE_PICK_FT) / (READ_LANE_SAFE_FT - READ_LANE_PICK_FT), 0.0, 1.0)
		safe = minf(safe, s)
	var long_ft: float = seg.length() / FT - READ_PASS_LONG_FT
	if long_ft > 0.0:
		safe *= 1.0 - READ_PASS_LONG_LOSS * clampf(long_ft / READ_PASS_LONG_FT, 0.0, 1.0)
	return safe

# A teammate as a pass target: his shot value where he stands x how safe the pass is x his usage (his type's,
# 1.0 = average), minus what a pass costs
static func pass_value(mate_shot_value: float, safety: float, usage: float = 1.0) -> float:
	return mate_shot_value * clampf(safety, 0.0, 1.0) * usage - READ_PASS_COST

# The pass is clearly better than my own shot (READ_PASS_EDGE; a weaker read needs more, up to READ_WEAK_EDGE)
static func pass_beats_shot(my_value: float, pass_val: float, read_strength: float = 1.0) -> bool:
	var edge: float = lerpf(READ_WEAK_EDGE, READ_PASS_EDGE, clampf(read_strength, 0.0, 1.0))
	return pass_val > my_value * (1.0 + edge)

# =====================================================================================================================
# drive lane and rim protector

# The index in `opps` (Vector2s) of the opponent nearest the rim within READ_RIM_GUARD_FT, -1 if none (ties: the
# lower index)
static func rim_protector(rim: Vector2, opps: Array) -> int:
	var best := -1
	var best_d: float = READ_RIM_GUARD_FT * FT
	for i in opps.size():
		var op: Vector2 = opps[i]
		var d: float = op.distance_to(rim)
		if d <= best_d and (best < 0 or d < best_d):
			best_d = d
			best = i
	return best

# How open the drive from pos to the rim is, 0..1 (1 = player.gd lane_open() and nobody at the rim). Each body in
# the READ_LANE_FT corridor (not the protector) x READ_LANE_BODY_MULT, eased toward the corridor edge; a rim protector
# the handler has not beaten takes READ_RIM_GUARD_COST x (0.5 + 0.5 x his block rating's share) off. blocks: the
# opponents' block ratings (0..100, same order; missing = 50)
static func drive_lane(pos: Vector2, rim: Vector2, opps: Array, blocks: Array = []) -> float:
	var to_rim: Vector2 = rim - pos
	var length: float = to_rim.length()
	if length < 1.0:
		return 1.0
	var dir: Vector2 = to_rim / length
	var guard: int = rim_protector(rim, opps)
	var lane := 1.0
	for i in opps.size():
		if i == guard:
			continue
		var r: Vector2 = Vector2(opps[i]) - pos
		var along: float = r.dot(dir)
		var side_ft: float = absf(dir.cross(r)) / FT
		if along > 0.0 and along < length and side_ft < READ_LANE_FT:
			lane *= lerpf(READ_LANE_BODY_MULT, 1.0, side_ft / READ_LANE_FT)
	if guard >= 0:
		var gd: float = Vector2(opps[guard]).distance_to(rim)
		if length > gd - READ_RIM_BEATEN_FT * FT:
			var blk: float = float(blocks[guard]) if guard < blocks.size() else 50.0
			lane *= 1.0 - READ_RIM_GUARD_COST * (0.5 + 0.5 * clampf(blk / 100.0, 0.0, 1.0))
	return lane

# =====================================================================================================================
# numbers (transition)

# Vector2i(ours, theirs): attackers up with the ball or ahead of it (the handler counts; within READ_AHEAD_SLACK_FT
# behind it too) and defenders back (nearer the hoop than the ball). x - y > 0: push it; <= 0 with clock: set up
static func numbers(ball_pos: Vector2, hoop: Vector2, attackers: Array, defenders: Array) -> Vector2i:
	var ball_d: float = ball_pos.distance_to(hoop)
	var ours := 0
	for a in attackers:
		if Vector2(a).distance_to(hoop) <= ball_d + READ_AHEAD_SLACK_FT * FT:
			ours += 1
	var theirs := 0
	for d in defenders:
		if Vector2(d).distance_to(hoop) < ball_d:
			theirs += 1
	return Vector2i(ours, theirs)

# =====================================================================================================================
# defense reads

# How much a ball handler's drive threatens the rim, 0 (none) or READ_THREAT_MIN..1 (at the rim): inside
# READ_THREAT_FT, and past his man (his man farther from the rim than he is) or with a drive lane at least
# READ_THREAT_LANE open (lane: drive_lane() from the handler; pass 0 to judge on the man alone)
static func drive_threat(handler: Vector2, rim: Vector2, his_man: Vector2, lane: float) -> float:
	var d_ft: float = handler.distance_to(rim) / FT
	if d_ft > READ_THREAT_FT:
		return 0.0
	var beaten: bool = his_man.distance_to(rim) > handler.distance_to(rim)
	if not beaten and lane < READ_THREAT_LANE:
		return 0.0
	return lerpf(1.0, READ_THREAT_MIN, d_ft / READ_THREAT_FT)

# How dangerous a man is from where he stands, 0..1. Beyond the arc: his shooting (rating 50 = 0.5) x long_lean (his
# type's taste for 2s, 1.0 = average: a SHOOTER above, a POST well under), falling off beyond READ_MAN_DEEP_FT. In
# the rim zone: his finishing. Between: READ_MAN_MID, moved by his shooting.
static func man_threat(man: Vector2, hoop: Vector2, three: bool, shooting: int, finishing: int,
		long_lean: float = 1.0) -> float:
	var d_ft: float = man.distance_to(hoop) / FT
	var shoot: float = clampf(float(shooting) / 100.0, 0.0, 1.0)
	if three:
		var deep: float = maxf(0.0, d_ft - READ_MAN_DEEP_FT) * READ_MAN_DEEP_LOSS
		return clampf(shoot * long_lean - deep, 0.0, 1.0)
	if d_ft <= READ_MAN_RIM_FT:
		var fin: float = clampf(float(finishing) / 100.0, 0.0, 1.0)
		return clampf(lerpf(1.0, 0.6, d_ft / READ_MAN_RIM_FT) * (0.5 + 0.5 * fin) * 1.25, 0.0, 1.0)
	return clampf(READ_MAN_MID * (0.5 + shoot), 0.0, 1.0)

# =====================================================================================================================
# wide open teammate (owner Q3: he calls for the ball, visual only; P13-24 draws it, never the sim)

# A cheap yes / no: no opponent within READ_WIDE_OPEN_FT of the mate, he is within READ_WIDE_RANGE_FT of the hoop he
# attacks and the pass from the ball to him is at least READ_WIDE_SAFE safe
static func wide_open(mate: Vector2, hoop: Vector2, ball_pos: Vector2, opps: Array) -> bool:
	if mate.distance_to(hoop) > READ_WIDE_RANGE_FT * FT:
		return false
	if open_ft(mate, opps) < READ_WIDE_OPEN_FT:
		return false
	return pass_safety(ball_pos, mate, opps) >= READ_WIDE_SAFE

# =====================================================================================================================
# self test (main.gd --readtest / --styletest): built positions, no game. Prints READTEST OK or READTEST FAILED: <why>

static func self_test() -> bool:
	var why: String = _self_test_why()
	if why == "":
		print("READTEST OK")
		return true
	print("READTEST FAILED: " + why)
	return false

static func _self_test_why() -> String:
	var hoop := Vector2(88.75 * FT, 25.0 * FT)   # a right hoop, rim 5.25 ft off the baseline
	var at := func(ft_left: float, ft_side: float) -> Vector2:   # ft_left out from the hoop, ft_side across
		return hoop + Vector2(-ft_left * FT, ft_side * FT)
	# 1. an open 2 beats a contested mid
	var open_two: float = shot_value(est_make(24.0, true, 10.0, false), points_of(true), 21)
	var tight_mid: float = shot_value(est_make(15.0, false, 2.0, false), points_of(false), 21)
	if not (open_two > tight_mid):
		return "open 2 %.3f not above contested mid %.3f" % [open_two, tight_mid]
	if not (absf(open_two - 0.952) < 0.005 and absf(tight_mid - 0.379) < 0.005):
		return "shot values off the plan's numbers (open 2 at 24 ft %.3f ~0.95, tight mid %.3f ~0.38)" % [open_two, tight_mid]
	var open_mid: float = shot_value(est_make(15.0, false, 10.0, false), 1, 21)
	if not (clears_bar(open_mid, 0.0) and not clears_bar(tight_mid, 0.0)):
		return "early bar %.3f: open mid %.3f must clear it, tight mid %.3f must not" % [shot_bar(0.0), open_mid, tight_mid]
	# 2. need: at need 1 a 2 is worth 1; at need 2 a 2 wins
	if points_worth(2, 1) != 1.0 or points_worth(2, 5) != 2.0 or points_worth(1, 1) != 1.0:
		return "points_worth wrong"
	if absf(shot_value(0.5, 2, 1) - 0.5) > 0.0001:
		return "a 2 at need 1 not worth 1"
	if not wins_game(2, 2) or wins_game(1, 2) or not game_point(1) or game_point(2):
		return "wins_game / game_point wrong"
	if need(21, 20, 15) != 1 or need(21, 0, 0) != 21 or need(21, 21, 19, 2) != 1 or need(21, 20, 20, 2) != 2 \
			or need(21, 25, 3) != 1:
		return "need wrong"
	var at_gp_two: float = shot_value(est_make(24.0, true, 10.0, false), 2, 1)
	var at_gp_layup: float = shot_value(est_make(2.0, false, 10.0, true), 1, 1)
	if not (at_gp_layup > at_gp_two):
		return "at game point an open layup %.3f must beat an open 2 %.3f" % [at_gp_layup, at_gp_two]
	# 3. a late clock lowers the bar (in steps, never up), a short clock (18 s) counts
	var last := 99.0
	for s in [24.0, 15.0, 12.0, 10.0, 8.0, 6.0, 4.0, 2.0, 0.0]:
		var b: float = shot_bar(urgency(s, 24.0))
		if b > last + 0.00001:
			return "bar went up at %.0f s" % s
		last = b
	if urgency(20.0, 24.0) != 0.0 or urgency(3.0, 24.0) != 1.0 or urgency(12.0, 24.0) != 0.0:
		return "urgency ends wrong"
	if not (shot_bar(urgency(3.0, 24.0)) < shot_bar(urgency(20.0, 24.0))):
		return "a late clock does not lower the bar"
	if absf(shot_bar(1.0) - READ_SHOOT_EV * READ_LATE_MULT) > 0.0001:
		return "late bar not READ_LATE_MULT"
	if urgency(9.5, 18.0) != 0.0 or not (urgency(8.5, 18.0) > 0.0) or urgency(4.0, 18.0) != 1.0:
		return "an 18 s clock does not start falling at half its length"
	if not (clears_bar(tight_mid, 1.0) and not clears_bar(tight_mid, 0.0)):
		return "late in the clock the tight mid %.3f must clear the bar" % tight_mid
	# read_strength: 1.0 is the full read, 0 the flat weak bar
	if shot_bar(0.3, 1.2, 1.0) != shot_bar(0.3, 1.2) or absf(shot_bar(0.0, 1.0, 0.0) - READ_WEAK_BAR) > 0.0001:
		return "read_strength ends wrong"
	# 4. a blocked lane is worth less; a better shot blocker at the rim costs more; a beaten protector costs nothing
	var handler: Vector2 = at.call(20.0, 0.0)
	var open_lane: float = drive_lane(handler, hoop, [at.call(30.0, 10.0)], [50])
	var body_lane: float = drive_lane(handler, hoop, [at.call(12.0, 1.0)], [50])
	var rim_low: float = drive_lane(handler, hoop, [at.call(3.0, 0.0)], [20])
	var rim_high: float = drive_lane(handler, hoop, [at.call(3.0, 0.0)], [90])
	var rim_beaten: float = drive_lane(at.call(2.0, 0.0), hoop, [at.call(6.0, 0.0)], [90])
	if open_lane != 1.0:
		return "open lane %.3f not 1" % open_lane
	if not (body_lane < open_lane and rim_low < open_lane and rim_high < rim_low):
		return "lane values wrong: open %.3f body %.3f rim20 %.3f rim90 %.3f" % [open_lane, body_lane, rim_low, rim_high]
	if rim_beaten != 1.0:
		return "a beaten rim protector still costs (%.3f)" % rim_beaten
	if rim_protector(hoop, [at.call(12.0, 0.0), at.call(6.0, 2.0), at.call(4.0, -1.0)]) != 2 \
			or rim_protector(hoop, [at.call(12.0, 0.0)]) != -1:
		return "rim_protector wrong"
	# 5. pass safety and value: a man on the line kills it, one well off costs nothing, an open teammate's 2 beats my
	# contested mid by the edge
	var passer: Vector2 = at.call(15.0, 0.0)
	var mate: Vector2 = at.call(22.0, 18.0)
	var mid_line: Vector2 = passer.lerp(mate, 0.6)
	if pass_safety(passer, mate, [mid_line]) != 0.0:
		return "a man on the pass line leaves it safe"
	if pass_safety(passer, mate, [at.call(40.0, -20.0)]) != 1.0:
		return "a man far off the line costs"
	if pass_safety(passer, mate, [passer + Vector2(FT, 0.0)]) != 1.0:
		return "the man on the passer counts (pass_lane_clear ignores him)"
	if not (pass_safety(Vector2(0.0, 0.0), Vector2(60.0 * FT, 0.0), []) < 1.0):
		return "a 60 ft pass is as safe as a short one"
	var mate_val: float = shot_value(est_make(24.0, true, 12.0, false), 2, 21)
	var pv: float = pass_value(mate_val, pass_safety(passer, mate, [at.call(14.0, -2.0)]))
	if not pass_beats_shot(tight_mid, pv):
		return "pass %.3f to an open 2 does not beat a contested mid %.3f" % [pv, tight_mid]
	if pass_beats_shot(tight_mid, pass_value(mate_val, 0.0)):
		return "a picked-off pass beats a shot"
	if pass_beats_shot(open_mid, open_mid * 1.2) or not pass_beats_shot(open_mid, open_mid * 1.3):
		return "the pass edge is not READ_PASS_EDGE"
	if not pass_beats_shot(open_mid, open_mid * 1.3, 1.0) or pass_beats_shot(open_mid, open_mid * 1.3, 0.0):
		return "a weak read needs a bigger pass edge"
	# 6. numbers: a 2-on-1 and a 3-on-3
	var ball_at: Vector2 = at.call(40.0, 0.0)
	var n: Vector2i = numbers(ball_at, hoop, [ball_at, at.call(35.0, 15.0), at.call(70.0, 0.0)], [at.call(10.0, 0.0),
			at.call(60.0, 5.0), at.call(65.0, -5.0)])
	if n != Vector2i(2, 1):
		return "2-on-1 read as %s" % str(n)
	n = numbers(ball_at, hoop, [ball_at, at.call(30.0, 15.0), at.call(30.0, -15.0)], [at.call(10.0, 0.0),
			at.call(20.0, 10.0), at.call(20.0, -10.0)])
	if n != Vector2i(3, 3):
		return "3-on-3 read as %s" % str(n)
	# 7. drive threat: past his man at 10 ft is one, far out or with his man in front and the lane shut is none
	if not (drive_threat(at.call(10.0, 0.0), hoop, at.call(14.0, 2.0), 0.0) > 0.0):
		return "a beaten man at 10 ft is no drive threat"
	if drive_threat(at.call(25.0, 0.0), hoop, at.call(30.0, 0.0), 1.0) != 0.0:
		return "a drive at 25 ft is a threat"
	if drive_threat(at.call(12.0, 0.0), hoop, at.call(9.0, 0.0), 0.2) != 0.0:
		return "a handler with his man in front and the lane shut is a threat"
	if not (drive_threat(at.call(4.0, 0.0), hoop, at.call(9.0, 0.0), 0.0) > drive_threat(at.call(14.0, 0.0), hoop,
			at.call(18.0, 0.0), 0.0)):
		return "a drive threat does not grow toward the rim"
	# 8. man threat: a shooter beyond the arc is a threat, a POST out there is not
	var out: Vector2 = at.call(24.0, 6.0)
	var shooter_t: float = man_threat(out, hoop, true, 75, 40, 1.3)
	var post_t: float = man_threat(out, hoop, true, 40, 75, 0.3)
	if not (shooter_t > 0.7 and post_t < 0.2):
		return "man threat beyond the arc: shooter %.3f, post %.3f" % [shooter_t, post_t]
	if not (man_threat(at.call(4.0, 0.0), hoop, false, 40, 75) > man_threat(at.call(4.0, 0.0), hoop, false, 40, 30)):
		return "a finisher at the rim is not more of a threat"
	# 9. the wide-open teammate
	var ballh: Vector2 = at.call(25.0, -10.0)
	if not wide_open(at.call(20.0, 15.0), hoop, ballh, [at.call(22.0, -8.0), at.call(8.0, 0.0), at.call(30.0, 0.0)]):
		return "a wide-open teammate is not read as wide open"
	if wide_open(at.call(20.0, 15.0), hoop, ballh, [at.call(18.0, 12.0)]):
		return "a guarded teammate read as wide open"
	if wide_open(at.call(40.0, 15.0), hoop, ballh, []):
		return "a teammate at 40 ft read as wide open"
	if wide_open(at.call(20.0, 15.0), hoop, ballh, [ballh.lerp(at.call(20.0, 15.0), 0.5)]):
		return "a teammate behind a man on the pass line read as wide open"
	# 10. est_make mirrors main.gd and rules.gd (checked when the scripts load)
	return _check_mirror()

static func _check_mirror() -> String:
	var m = load("res://scripts/main.gd")
	var r = load("res://scripts/rules.gd")
	if m == null or r == null:
		return ""
	var mc: Dictionary = m.get_script_constant_map()
	var rc: Dictionary = r.get_script_constant_map()
	var pairs := [["SHOT_CLOSE_FT", MAKE_CLOSE_FT], ["SHOT_CLOSE_BASE", MAKE_CLOSE_BASE], ["SHOT_MID_BASE", MAKE_MID_BASE],
			["SHOT_MID_FALLOFF", MAKE_MID_FALLOFF], ["SHOT_LONG_BASE", MAKE_LONG_BASE],
			["SHOT_LONG_FALLOFF", MAKE_LONG_FALLOFF], ["SHOT_MIN", MAKE_MIN], ["SHOT_CAP", MAKE_CAP],
			["CONTEST_TIGHT_FT", MAKE_TIGHT_FT], ["CONTEST_NEAR_FT", MAKE_NEAR_FT],
			["CONTEST_TIGHT_MULT", MAKE_TIGHT_MULT], ["CONTEST_NEAR_MULT", MAKE_NEAR_MULT],
			["RIM_CONTEST_TIGHT_MULT", MAKE_RIM_TIGHT_MULT], ["RIM_CONTEST_NEAR_MULT", MAKE_RIM_NEAR_MULT], ["FT", FT]]
	for pr in pairs:
		if not mc.has(pr[0]):
			return "main.gd has no %s" % pr[0]
		if absf(float(mc[pr[0]]) - float(pr[1])) > 0.00001:
			return "main.gd %s %s, reads.gd mirrors %s" % [pr[0], str(mc[pr[0]]), str(pr[1])]
	if int(rc.get("POINTS_INSIDE", -1)) != POINTS_INSIDE or int(rc.get("POINTS_BEYOND", -1)) != POINTS_BEYOND:
		return "rules.gd points differ from reads.gd"
	return ""
