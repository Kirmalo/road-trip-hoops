extends RefCounted
# Per-player styles (Phase 13, P13-01; plan docs/ai-plan.md parts 2-3, owner check 0: the tables as written).
# Static only:   const Styles = preload("res://scripts/styles.gd")
#
# Every player has one style table, found by his id:
#   - a crew player (cities.gd PLAYERS): his "type" key, one of the six TYPES below;
#   - a boss: his "playstyle" key, one of the eight PLAYSTYLES (the table replaces the type, style only: no move, no
#     art, no stat change);
#   - a legend (an "lg_" id, legends_data.gd): the type from his rating shape (type_from_shape(), plan 2.4; no chapter
#     id here, so stand-in and future legends get a type the same way);
#   - anyone else ("" or an unknown id, an old test path): ALL-AROUND, the empty table = today's tendencies.
# Kinds of key (KEYS): "x" multiplies today's constant at its point of use (1.0 = today), "=" switches on a behavior
# that doesn't exist today (0 = off = today; "spots" is a list of SPOT_GROUPS names, [] = any spot). A key a table
# doesn't list is today's value. BOSS_KEYS are "=" keys only a playstyle may use.
# P13-01 is data only: no sim reads this file yet (P13-10 wires the types, P13-12 the playstyles; the CPU only, never
# the human's player). The card tag (tag(), tag_color()) is P13-06's.
# Test: godot --headless --path . -- --styletest   (main.gd calls styletest(): STYLETEST OK or STYLETEST FAILED)

const Cities = preload("res://scripts/cities.gd")
const LegendsData = preload("res://scripts/legends_data.gd")   # legend shapes, chapter colors, the name check lists

# ---------------------------------------------------------------------------------------------------- tuning

const FLAT_TOP := 10             # plan 2.4: a legend shape with no offset reaching this is "flat"
const TYPE_NAME_MAX := 10        # a type tag's letters at most (ALL-AROUND)
const PLAYSTYLE_NAME_MAX := 13   # a playstyle tag's letters at most (HIGH ALTITUDE)
const MULT_MIN := 0.1            # an "x" value in a table must be in MULT_MIN..MULT_MAX (self test)
const MULT_MAX := 2.5
const AMOUNT_MAX := 30.0         # an "=" value is in 0..AMOUNT_MAX (self test; press 20 ft is the largest)

# ---------------------------------------------------------------------------------------------------- types

const SLASHER := "SLASHER"
const SHOOTER := "SHOOTER"
const PLAYMAKER := "PLAYMAKER"
const POST := "POST"
const LOCKDOWN := "LOCKDOWN"
const ALL_AROUND := "ALL-AROUND"
const TYPES := [SLASHER, SHOOTER, PLAYMAKER, POST, LOCKDOWN, ALL_AROUND]

# the tag colors (plan part 5): one per type; a boss's playstyle in gold, a legend's type in his chapter's color
const TYPE_COLORS := {
	SLASHER: Color(0.90, 0.35, 0.20),     # orange-red: at the rim
	SHOOTER: Color(0.20, 0.55, 0.90),     # blue: from range
	PLAYMAKER: Color(0.55, 0.35, 0.85),   # violet: the passer
	POST: Color(0.55, 0.38, 0.22),        # brown: the paint
	LOCKDOWN: Color(0.20, 0.60, 0.35),    # green: the stopper
	ALL_AROUND: Color(0.50, 0.52, 0.56),  # grey: today's player
}
const PLAYSTYLE_COLOR := Color(0.95, 0.75, 0.20)   # gold, next to his BOSS tag

# the tendency keys (plan 2.1) and their kind; "x" = x today's constant, "=" = a new behavior (0 / [] = off)
const KEYS := {
	"three_chance": "x", "pullup_chance": "x", "drive": "x", "layup_chance": "x", "cross_chance": "x",
	"pump_chance": "x", "pass_chance": "x", "kick_chance": "x", "lob_chance": "x", "selectivity": "x", "usage": "x",
	"tempo": "x", "cut_chance": "x", "relocate": "x", "spots": "=", "post_up": "=", "crash": "=", "leak": "=",
	"poke_chance": "x", "help_side": "x", "on_ball_gap": "x", "sag": "x", "help": "x", "closeout": "x", "deny": "=",
	"jump_chance": "x", "jumper_jump_chance": "x", "fake_bite": "x",
}
# the boss-only keys (plan part 3), all "=" (0 = off)
const BOSS_KEYS := {
	"patience": "=",     # s of shot clock he holds out for a shot over the bar x 1.3
	"deep_ft": "=",      # extra ft on his deep range (player.CPU_THREE_MAX_FT)
	"clutch": "=",       # within 4 of the target: usage and shot keys x (1 + clutch), defense tighter
	"press": "=",        # ft into the backcourt he picks up the handler
	"rim_anchor": "=",   # ft from the rim he stays inside while his man is beyond the arc, away from the ball
	"grudge": "=",       # on_ball_gap x this on a man who scored on him, for the rest of the game
	"burst": "=",        # 1 = saves his turbo until the frontcourt with an open lane
	"motor": "=",        # chance per spot change that he sprints to it (and back on defense)
}
# "spots" names -> player.gd SPOTS indexes (0 top, 1-2 wings, 3-4 corners, 5-6 blocks, 7-8 elbows)
const SPOT_GROUPS := {"top": [0], "wings": [1, 2], "corners": [3, 4], "blocks": [5, 6], "elbows": [7, 8]}

# the six types (plan 2.2, approved); a key left out = today's value. P13-B3 / P13-B4 retuned (docs/qa/phase13-types.md):
# SHOOTER three_chance 1.25 -> 1.35 (over 1 it now also lowers his 2's room, player.gd _three_room_ft()), pullup 1.4
# -> 1.2, drive 0.7 -> 0.5, layup 1.2 -> today, kick 0.8 -> 1.4, relocate 1.6 -> 1.4 (capped at 1/0.7 anyway), new
# selectivity 0.9; his defense help / help_side / poke / jump today, on_ball_gap 1.05 -> 0.95, closeout 0.9 -> 1.3,
# jumper_jump 0.9 -> 1.2 (he guards shooters); POST three_chance 0.25 -> 0.4, help_side 1.3 -> 1.15, sag 1.2 -> 1.1;
# LOCKDOWN deny 0.3 -> 0.1, poke 1.25 -> 1.15; PLAYMAKER deny 0.15 -> 0.05 (and defense.gd: no deny near the rim).
# P13-14 (owner: SHOOTER stays a weak defender): help / help_side 0.85, poke / jump 0.9 (plan 0.8 / 0.8 / 0.9 / 0.9),
# on_ball_gap and jumper_jump back to today, closeout 1.3 -> 1.1, drive 0.5 -> 0.4 (docs/qa/phase13-levels.md).
# P13-14b: closeout 1.1 -> 1.0 (he played 58.0% of 100 games against ALL-AROUND 54.3%; with 1.0 48.0% of 100, 38.5%
# of his shots beyond the arc; docs/qa/phase13-levels-b.md)
const TYPE_TABLES := {
	SLASHER: {"three_chance": 0.6, "pullup_chance": 0.8, "drive": 1.4, "cross_chance": 1.6, "pump_chance": 0.8,
		"pass_chance": 0.8, "selectivity": 0.95, "usage": 1.1, "tempo": 1.2, "cut_chance": 1.6, "relocate": 0.8,
		"spots": ["wings", "elbows"], "crash": 0.05, "leak": 0.1, "poke_chance": 1.1, "help": 0.9, "fake_bite": 1.1},
	SHOOTER: {"three_chance": 1.35, "pullup_chance": 1.2, "drive": 0.4, "cross_chance": 0.8,
		"pump_chance": 1.5, "pass_chance": 0.9, "kick_chance": 1.4, "lob_chance": 0.8, "selectivity": 0.9,
		"usage": 1.15, "cut_chance": 0.5, "relocate": 1.4, "spots": ["corners", "wings"], "poke_chance": 0.9,
		"help_side": 0.85, "help": 0.85, "closeout": 1.0, "jump_chance": 0.9},
	PLAYMAKER: {"three_chance": 0.9, "layup_chance": 1.2, "cross_chance": 1.3, "pass_chance": 1.8,
		"kick_chance": 1.4, "lob_chance": 1.6, "selectivity": 1.2, "usage": 0.9, "tempo": 1.15, "cut_chance": 0.8,
		"spots": ["top", "wings"], "leak": 0.05, "poke_chance": 1.2, "on_ball_gap": 0.95, "deny": 0.05,
		"jump_chance": 0.9},
	POST: {"three_chance": 0.4, "pullup_chance": 0.6, "drive": 0.8, "layup_chance": 0.7, "cross_chance": 0.4,
		"pump_chance": 1.3, "pass_chance": 0.9, "kick_chance": 1.2, "lob_chance": 0.7, "selectivity": 1.05,
		"usage": 1.05, "tempo": 0.85, "cut_chance": 1.3, "relocate": 0.5, "spots": ["blocks", "elbows"],
		"post_up": 0.35, "crash": 0.25, "poke_chance": 0.7, "help_side": 1.15, "on_ball_gap": 1.1, "sag": 1.1,
		"help": 1.4, "closeout": 0.8, "jump_chance": 1.25, "jumper_jump_chance": 0.9, "fake_bite": 1.1},
	LOCKDOWN: {"three_chance": 0.85, "pullup_chance": 0.9, "drive": 0.9, "cross_chance": 0.8, "pass_chance": 1.1,
		"selectivity": 1.15, "usage": 0.8, "cut_chance": 1.1, "crash": 0.05, "poke_chance": 1.15, "help_side": 1.1,
		"on_ball_gap": 0.85, "sag": 0.9, "help": 1.2, "closeout": 1.3, "deny": 0.1, "jump_chance": 1.1,
		"jumper_jump_chance": 1.2, "fake_bite": 0.8},
	ALL_AROUND: {},
}

# ---------------------------------------------------------------------------------------------------- playstyles

# the eight boss playstyles (plan part 3, Q1 a: the names as written); "story" is the one line of how he plays.
# Names checked against docs/legends-namecheck.md's lists (self test, LegendsData.name_hit()).
const PLAYSTYLES := {
	"COMMISSIONER": {
		"story": "Runs his court like the rec league: walks it up, sets it up from the elbow, finds the open man.",
		"table": {"spots": ["elbows"], "tempo": 0.75, "pass_chance": 2.0, "lob_chance": 1.8, "kick_chance": 1.4,
			"selectivity": 1.3, "pullup_chance": 1.4, "three_chance": 0.5, "cross_chance": 0.5, "patience": 4,
			"poke_chance": 0.6, "help": 1.3, "help_side": 1.2, "fake_bite": 0.8},
	},
	"NO FLY ZONE": {
		"story": "Stays home near the rim, goes up at every drive and guards the man who scored on him tighter.",
		"table": {"rim_anchor": 10, "grudge": 0.75, "jump_chance": 1.4, "help": 1.5, "sag": 1.3, "poke_chance": 0.6,
			"spots": ["blocks"], "three_chance": 0.2, "pullup_chance": 0.5, "crash": 0.35, "cut_chance": 1.4,
			"layup_chance": 0.6, "tempo": 0.85},
	},
	"LOW AND SLOW": {
		"story": "Gets it on the block, backs his man down, up-fakes and finishes close; uses the clock.",
		"table": {"post_up": 0.6, "spots": ["blocks"], "pump_chance": 1.8, "tempo": 0.6, "patience": 6,
			"selectivity": 1.15, "three_chance": 0.2, "pullup_chance": 0.7, "layup_chance": 0.8, "kick_chance": 1.3,
			"sag": 1.3, "help": 1.3, "help_side": 1.3, "poke_chance": 0.7},
	},
	"SECOND LINE": {
		"story": "Fast and never stops: pushes every ball, leaks out on misses, jumps the passing lanes.",
		"table": {"tempo": 1.6, "leak": 0.4, "selectivity": 0.85, "cross_chance": 1.2, "cut_chance": 1.3,
			"drive": 1.2, "deny": 0.35, "poke_chance": 1.4, "on_ball_gap": 0.95, "help": 0.8, "motor": 0.3},
	},
	"HIGH ALTITUDE": {
		"story": "Never runs out of air: trails the break, spots up deep, sprints every spot and closes out.",
		"table": {"deep_ft": 3, "three_chance": 1.3, "spots": ["top", "wings"], "relocate": 2.0, "motor": 0.8,
			"closeout": 1.4, "jumper_jump_chance": 1.3, "cut_chance": 0.6, "drive": 0.7, "post_up": 0, "crash": 0.1,
			"tempo": 1.1},
	},
	"STORM FRONT": {
		"story": "Pressure all over the floor; crossovers into pull-ups, never hard cuts on the wet court.",
		"table": {"press": 20, "on_ball_gap": 0.8, "poke_chance": 1.4, "deny": 0.2, "cross_chance": 1.8,
			"pullup_chance": 1.5, "cut_chance": 0.4, "drive": 1.1, "selectivity": 1.0, "fake_bite": 0.9},
	},
	"RIPTIDE": {
		"story": "Walks it up and saves his turbo, then one all-out drive when the lane opens; the first helper.",
		"table": {"burst": 1, "tempo": 0.7, "drive": 1.6, "layup_chance": 0.7, "kick_chance": 1.3,
			"three_chance": 0.7, "selectivity": 1.1, "help": 1.6, "help_side": 1.2, "jump_chance": 1.2,
			"poke_chance": 0.9},
	},
	"THE CLOSER": {
		"story": "Team ball early, takes over late: near the end his crew looks for him and he wants the last shot.",
		"table": {"clutch": 1.0, "pass_chance": 1.3, "usage": 1.2, "pullup_chance": 1.2, "three_chance": 1.1,
			"selectivity": 1.1, "cross_chance": 1.2, "on_ball_gap": 0.9, "poke_chance": 1.1},
	},
}

# ---------------------------------------------------------------------------------------------------- lookups

# the type a legend's rating shape gives (plan 2.4; stamina is not a style): flat (no offset reaching FLAT_TOP) =
# PLAYMAKER with finishing below 0, else ALL-AROUND; otherwise the top offset, ties in the order defense, shooting,
# finishing, speed: defense LOCKDOWN, shooting SHOOTER, finishing POST with speed below 0 (else SLASHER), speed SLASHER
static func type_from_shape(shape: Dictionary) -> String:
	var spd: int = int(shape.get("speed", 0))
	var sht: int = int(shape.get("shooting", 0))
	var fin: int = int(shape.get("finishing", 0))
	var dfn: int = int(shape.get("defense", 0))
	var top: int = maxi(maxi(spd, sht), maxi(fin, dfn))
	if top < FLAT_TOP:
		return PLAYMAKER if fin < 0 else ALL_AROUND
	if dfn == top:
		return LOCKDOWN
	if sht == top:
		return SHOOTER
	if fin == top:
		return POST if spd < 0 else SLASHER
	return SLASHER

# a boss's playstyle name ("" for anyone else)
static func playstyle_of(id: String) -> String:
	if not Cities.PLAYERS.has(id):
		return ""
	var ps: String = str((Cities.PLAYERS[id] as Dictionary).get("playstyle", ""))
	return ps if PLAYSTYLES.has(ps) else ""

# the name of the table a player plays: a boss's playstyle, a crew player's type, a legend's shape type, else
# ALL-AROUND (also for "" and an unknown id, or a crew row without a known type)
static func type_of(id: String) -> String:
	if Cities.PLAYERS.has(id):
		var row: Dictionary = Cities.PLAYERS[id]
		var ps: String = str(row.get("playstyle", ""))
		if PLAYSTYLES.has(ps):
			return ps
		var t: String = str(row.get("type", ""))
		return t if TYPE_TABLES.has(t) else ALL_AROUND
	if LegendsData.is_legend_id(id):
		return type_from_shape(LegendsData.legend(id).get("shape", {}))
	return ALL_AROUND

static func is_playstyle(style_name: String) -> bool:
	return PLAYSTYLES.has(style_name)

# a table by its name (a type or a playstyle; {} for an unknown name = today)
static func table_named(style_name: String) -> Dictionary:
	if TYPE_TABLES.has(style_name):
		return TYPE_TABLES[style_name]
	if PLAYSTYLES.has(style_name):
		return (PLAYSTYLES[style_name] as Dictionary).get("table", {})
	return {}

# a player's table ({} = ALL-AROUND = today)
static func table(id: String) -> Dictionary:
	return table_named(type_of(id))

# an "x" key's multiplier for a player (1.0 = today, also for a key he doesn't list)
static func mult(id: String, key: String) -> float:
	return float(table(id).get(key, 1.0))

# an "=" key's amount for a player (0.0 = off = today); "spots" is not a number: spots()
static func amount(id: String, key: String) -> float:
	var v = table(id).get(key, 0.0)
	return float(v) if (v is float or v is int) else 0.0

# a key at its point of use: an "x" key = base x his multiplier, an "=" key = his amount, or base while it is off
static func value(id: String, key: String, base: float) -> float:
	if str(KEYS.get(key, BOSS_KEYS.get(key, "x"))) == "=":
		var a: float = amount(id, key)
		return a if a != 0.0 else base
	return base * mult(id, key)

# the player.gd SPOTS indexes a player likes, in his order ([] = any spot, today)
static func spots(id: String) -> Array:
	var out: Array = []
	for g in table(id).get("spots", []):
		for i in SPOT_GROUPS.get(str(g), []):
			if not out.has(i):
				out.append(i)
	return out

# the card tag (plan part 5): a boss's playstyle name, else his type
static func tag(id: String) -> String:
	return type_of(id)

# the tag's color: gold for a playstyle, a legend's chapter color, else the type's color
static func tag_color(id: String) -> Color:
	var t: String = type_of(id)
	if PLAYSTYLES.has(t):
		return PLAYSTYLE_COLOR
	if LegendsData.is_legend_id(id):
		var crew: Dictionary = LegendsData.chapter(LegendsData.chapter_of(id)).get("crew", {})
		var c = crew.get("ui_color", null)
		if c is Color:
			return c
	return TYPE_COLORS.get(t, TYPE_COLORS[ALL_AROUND])

# ---------------------------------------------------------------------------------------------------- self test

# the approved tables (plan 2.3, 2.4, part 3), only for the self test: what type_of() must give
const EXPECTED_TYPES := {
	"ud_deuce": SHOOTER, "ud_jojo": PLAYMAKER, "ud_tank": POST,
	"ht_g1": SHOOTER, "ht_g2": POST, "ht_a1": ALL_AROUND, "ht_a2": POST,
	"chi_g1": SHOOTER, "chi_g2": SLASHER, "chi_a1": PLAYMAKER, "chi_a2": LOCKDOWN,
	"mem_g1": POST, "mem_g2": SLASHER, "mem_a1": LOCKDOWN, "mem_a2": POST,
	"nol_g1": PLAYMAKER, "nol_g2": SLASHER, "nol_a1": ALL_AROUND, "nol_a2": POST,
	"den_g1": SHOOTER, "den_g2": SHOOTER, "den_a1": SLASHER, "den_a2": ALL_AROUND,
	"sea_g1": PLAYMAKER, "sea_g2": SHOOTER, "sea_a1": ALL_AROUND, "sea_a2": LOCKDOWN,
	"la_g1": SLASHER, "la_g2": SLASHER, "la_a1": SHOOTER, "la_a2": POST,
	"ny_q1": POST, "ny_q2": SLASHER, "ny_q3": LOCKDOWN, "ny_s1": SHOOTER, "ny_s2": SHOOTER, "ny_s3": POST,
	"ny_f1": SLASHER, "ny_f2": LOCKDOWN,
	"ht_boss": "COMMISSIONER", "chi_boss": "NO FLY ZONE", "mem_boss": "LOW AND SLOW", "nol_boss": "SECOND LINE",
	"den_boss": "HIGH ALTITUDE", "sea_boss": "STORM FRONT", "la_boss": "RIPTIDE", "ny_boss": "THE CLOSER",
}
const EXPECTED_COUNTS := {SHOOTER: 9, POST: 9, SLASHER: 8, LOCKDOWN: 5, PLAYMAKER: 4, ALL_AROUND: 4}   # the 39
const EXPECTED_LEGENDS := {
	"lg_steeple": POST, "lg_gate": LOCKDOWN, "lg_set_shot": SHOOTER, "lg_boxcar": POST, "lg_velvet": SLASHER,
	"lg_quarterback": PLAYMAKER, "lg_rooftop": SLASHER, "lg_ankles": SLASHER, "lg_midrange": SHOOTER,
	"lg_freight": POST, "lg_eyes_closed": PLAYMAKER, "lg_lockbox": LOCKDOWN, "lg_deep_end": SHOOTER,
	"lg_toolbox": ALL_AROUND, "lg_stretch": SHOOTER, "lg_switch": LOCKDOWN, "lg_skylight": SLASHER,
	"lg_zigzag": SLASHER, "lg_overclock": SLASHER, "lg_long_shadow": SLASHER, "lg_glitch": SLASHER,
	"lg_updraft": SLASHER, "lg_halfcourt": SHOOTER, "lg_firewall": LOCKDOWN,
}
const NAME_PROBES := ["THE MAILMAN", "AIR JORDAN", "SHOWTIME", "MR BIG SHOT ZONE"]   # must fail the name check (it bites)

# "" when a table's keys and values are all known and in range, else why not
static func _check_table(style_name: String, t: Dictionary, boss: bool) -> String:
	for k in t:
		var kind: String = str(KEYS.get(k, ""))
		if kind == "" and boss:
			kind = str(BOSS_KEYS.get(k, ""))
		if kind == "":
			return "%s: unknown key '%s'%s" % [style_name, k, "" if boss or not BOSS_KEYS.has(k) else " (boss only)"]
		var v = t[k]
		if k == "spots":
			if not (v is Array) or (v as Array).is_empty():
				return "%s: spots is not a list of groups" % style_name
			for g in v:
				if not SPOT_GROUPS.has(str(g)):
					return "%s: unknown spot group '%s'" % [style_name, g]
			continue
		if not (v is float or v is int):
			return "%s: %s is not a number" % [style_name, k]
		var f: float = float(v)
		if kind == "x" and (f < MULT_MIN or f > MULT_MAX):
			return "%s: %s %.2f is out of %.1f..%.1f" % [style_name, k, f, MULT_MIN, MULT_MAX]
		if kind == "=" and (f < 0.0 or f > AMOUNT_MAX):
			return "%s: %s %.2f is out of 0..%.0f" % [style_name, k, f, AMOUNT_MAX]
	return ""

# "" when everything holds, else the first problem
static func self_test() -> String:
	# the tables
	for k in BOSS_KEYS:
		if KEYS.has(k):
			return "boss key '%s' is a type key too" % k
	for t in TYPES:
		if not TYPE_TABLES.has(t):
			return "type %s has no table" % t
		if not TYPE_COLORS.has(t):
			return "type %s has no color" % t
		if str(t).length() > TYPE_NAME_MAX:
			return "type %s is over %d letters" % [t, TYPE_NAME_MAX]
		var why: String = _check_table(t, TYPE_TABLES[t], false)
		if why != "":
			return why
		if t != ALL_AROUND:
			# a trade, not an upgrade: some key up and some key down
			var up: bool = false
			var down: bool = false
			for k in TYPE_TABLES[t]:
				if str(KEYS.get(k, "")) == "x":
					up = up or float(TYPE_TABLES[t][k]) > 1.0
					down = down or float(TYPE_TABLES[t][k]) < 1.0
			if not (up and down):
				return "type %s only moves one way (no trade)" % t
	if TYPE_TABLES.size() != TYPES.size():
		return "TYPE_TABLES has %d tables, not %d" % [TYPE_TABLES.size(), TYPES.size()]
	if not (TYPE_TABLES[ALL_AROUND] as Dictionary).is_empty():
		return "ALL-AROUND is not the empty table"
	for ps in PLAYSTYLES:
		if TYPE_TABLES.has(ps):
			return "playstyle %s has a type's name" % ps
		if str(ps).length() > PLAYSTYLE_NAME_MAX:
			return "playstyle %s is over %d letters" % [ps, PLAYSTYLE_NAME_MAX]
		var row: Dictionary = PLAYSTYLES[ps]
		var why_p: String = _check_table(ps, row.get("table", {}), true)
		if why_p != "":
			return why_p
		if (row.get("table", {}) as Dictionary).is_empty():
			return "playstyle %s has an empty table" % ps
		if str(row.get("story", "")) == "":
			return "playstyle %s has no story line" % ps
	# every crew player typed as approved, every boss his own playstyle
	var counts: Dictionary = {}
	var used_ps: Dictionary = {}
	for id in Cities.PLAYERS:
		var p: Dictionary = Cities.PLAYERS[id]
		var boss: bool = str(p.get("tier", "")) == "boss"
		if boss and (not p.has("playstyle") or p.has("type")):
			return "boss %s needs a playstyle key and no type key" % id
		if not boss and (not p.has("type") or p.has("playstyle")):
			return "%s needs a type key and no playstyle key" % id
		var got: String = type_of(id)
		if boss:
			if not PLAYSTYLES.has(got):
				return "boss %s has an unknown playstyle '%s'" % [id, p.get("playstyle", "")]
			if used_ps.has(got):
				return "bosses %s and %s share %s" % [used_ps[got], id, got]
			used_ps[got] = id
		else:
			if not TYPE_TABLES.has(str(p.get("type", ""))):
				return "%s has an unknown type '%s'" % [id, p.get("type", "")]
			counts[got] = int(counts.get(got, 0)) + 1
		if str(EXPECTED_TYPES.get(id, "")) != got:
			return "%s is %s, the approved table says %s" % [id, got, EXPECTED_TYPES.get(id, "(none)")]
	if Cities.PLAYERS.size() != EXPECTED_TYPES.size():
		return "%d players, the approved table has %d" % [Cities.PLAYERS.size(), EXPECTED_TYPES.size()]
	if used_ps.size() != PLAYSTYLES.size():
		return "%d playstyles in use, %d defined" % [used_ps.size(), PLAYSTYLES.size()]
	for t in EXPECTED_COUNTS:
		if int(counts.get(t, 0)) != int(EXPECTED_COUNTS[t]):
			return "%s: %d players, the approved table has %d" % [t, int(counts.get(t, 0)), EXPECTED_COUNTS[t]]
	# legends from their shape (the rule, no chapter id): the shipped 24 as approved, any other row gets a type
	for id in LegendsData.LEGENDS:
		var lt: String = type_of(id)
		if str(EXPECTED_LEGENDS.get(id, "")) != lt:
			return "%s is %s by the shape rule, the approved table says %s" % [id, lt, EXPECTED_LEGENDS.get(id, "(none)")]
	if LegendsData.LEGENDS.size() != EXPECTED_LEGENDS.size():
		return "%d legends, the approved table has %d" % [LegendsData.LEGENDS.size(), EXPECTED_LEGENDS.size()]
	# the rule's edges
	if type_from_shape({}) != ALL_AROUND or type_from_shape({"finishing": -5}) != PLAYMAKER:
		return "the flat shape rule"
	if type_from_shape({"speed": 10, "finishing": 10}) != SLASHER \
			or type_from_shape({"speed": -5, "finishing": 10}) != POST \
			or type_from_shape({"shooting": 15, "defense": 15}) != LOCKDOWN \
			or type_from_shape({"shooting": 12, "finishing": 12}) != SHOOTER \
			or type_from_shape({"speed": 20}) != SLASHER:
		return "the top offset rule or its tie order"
	# nobody = ALL-AROUND = today
	for nobody in ["", "nobody", "lg_nobody"]:
		if type_of(nobody) != ALL_AROUND or not table(nobody).is_empty() or tag(nobody) != ALL_AROUND:
			return "'%s' is not ALL-AROUND" % nobody
		if mult(nobody, "three_chance") != 1.0 or amount(nobody, "crash") != 0.0 or not spots(nobody).is_empty():
			return "'%s' is not today's value" % nobody
		if value(nobody, "three_chance", 0.9) != 0.9 or value(nobody, "crash", 0.15) != 0.15:
			return "value() of '%s' is not the base" % nobody
	# the lookups
	if value("ht_g1", "three_chance", 0.9) != 0.9 * 1.35 or value("ny_boss", "clutch", 0.0) != 1.0 \
			or value("chi_boss", "rim_anchor", 0.0) != 10.0 or amount("den_boss", "post_up") != 0.0:
		return "value() / amount() read the wrong numbers"
	if spots("ht_g1") != [3, 4, 1, 2] or spots("ht_boss") != [7, 8]:
		return "spots() gives %s / %s" % [spots("ht_g1"), spots("ht_boss")]
	# the tags: every one within its length; playstyles gold, a legend in his chapter's color
	for id in Cities.PLAYERS:
		var tg: String = tag(id)
		var cap: int = PLAYSTYLE_NAME_MAX if PLAYSTYLES.has(tg) else TYPE_NAME_MAX
		if tg == "" or tg.length() > cap:
			return "%s's tag '%s' is empty or over %d letters" % [id, tg, cap]
		if PLAYSTYLES.has(tg) and tag_color(id) != PLAYSTYLE_COLOR:
			return "%s's tag is not gold" % id
	for id in LegendsData.legend_ids():
		var ch_crew: Dictionary = LegendsData.chapter(LegendsData.chapter_of(id)).get("crew", {})
		if ch_crew.get("ui_color", null) is Color and tag_color(id) != ch_crew["ui_color"]:
			return "%s's tag is not in his chapter's color" % id
		if tag(id).length() > TYPE_NAME_MAX:
			return "%s's tag is over %d letters" % [id, TYPE_NAME_MAX]
	# the playstyle names against the name check lists (docs/legends-namecheck.md, LegendsData's lists)
	for probe in NAME_PROBES:
		if name_hit(probe, "") == "":
			return "the name check let the probe '%s' through" % probe
	for ps in PLAYSTYLES:
		var why_n: String = name_hit(ps, str((PLAYSTYLES[ps] as Dictionary).get("story", "")))
		if why_n != "":
			return "playstyle %s: %s" % [ps, why_n]
	return ""

# "" when a playstyle name and its story pass the name check, else why not. A playstyle is a phrase, not a
# nickname, so it takes the namecheck doc's text rule (LegendsData.name_hit()'s for bios): the whole name may not
# be a listed nickname, and the name or the story may not hold a listed full name, a listed nickname of 2 words or
# more, or a cyber word. (A one-word nickname inside the phrase, "fly" in NO FLY ZONE, is not a hit.)
static func name_hit(style_name: String, story: String) -> String:
	var n: String = LegendsData.normalize(style_name)
	for rn in LegendsData.REAL_NICKNAMES:
		if n == LegendsData.normalize(str(rn)):
			return "'%s' is a real nickname" % n
	for t in [n, LegendsData.normalize(story)]:
		for rn in LegendsData.REAL_NAMES:
			if LegendsData._has_phrase(t, LegendsData.normalize(str(rn))):
				return "'%s' names '%s'" % [t, rn]
		for rn in LegendsData.REAL_NICKNAMES:
			var nn: String = LegendsData.normalize(str(rn))
			if nn.contains(" ") and LegendsData._has_phrase(t, nn):
				return "'%s' holds the real nickname '%s'" % [t, nn]
		for w in LegendsData.CYBER_WORDS:
			if LegendsData._has_phrase(t, str(w)):
				return "'%s' holds the word '%s'" % [t, w]
	return ""

# --styletest (main.gd): the self test, a count line, STYLETEST OK / FAILED; true when OK
static func styletest() -> bool:
	var why: String = self_test()
	var counts: Dictionary = {}
	for id in Cities.PLAYERS:
		var t: String = type_of(id)
		counts[t] = int(counts.get(t, 0)) + 1
	var lg: Dictionary = {}
	for id in LegendsData.legend_ids():
		var t2: String = type_of(id)
		lg[t2] = int(lg.get(t2, 0)) + 1
	print("STYLETEST players %d: %s" % [Cities.PLAYERS.size(), JSON.stringify(counts)])
	print("STYLETEST legends %d: %s" % [LegendsData.legend_ids().size(), JSON.stringify(lg)])
	if why != "":
		print("STYLETEST FAILED: ", why)
		return false
	print("STYLETEST OK")
	return true
