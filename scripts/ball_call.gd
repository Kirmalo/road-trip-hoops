extends Node2D
# P13-24: the ball call (owner Q3, look A after P13-23: docs/art/ball_call_v1.*, tools/art/make_ball_call.py).
# While the HUMAN holds the ball, a CPU teammate who is wide open (Reads.wide_open()) calls for it: a comic BALL!
# bubble in his team color pops in over his head. At most one bubble (the most open mate), with a short hold both
# ways so it does not flicker. No sound.
#
# Drawing only: this node reads positions and the ball, and writes nothing into the simulation (its only write
# outside itself is the "ball_calls" stats counter). main.gd adds it to the overlay layer in human games only.
# The bubble is drawn in viewport pixels (the camera's zoom undone), at BC_ART_PX screen pixels per art pixel like
# the preview, and kept inside the view.

const Reads = preload("res://scripts/reads.gd")
const View = preload("res://scripts/view.gd")

const BC_ON_SECS := 0.15          # a mate must stay wide open this long before his bubble shows ...
const BC_OFF_SECS := 0.25         # ... and closed this long before it goes (hysteresis, no flicker)
const BC_POP_SECS := 0.25         # pop-in: scale 0.3 -> 1.25 -> 1 over this (make_ball_call.py ease_pop)
const BC_OUT_SECS := 0.10         # shrink-out when he is no longer open (a release of the ball hides it at once)
const BC_TICK_SECS := 0.3         # the pop ticks around the bubble last this long
const BC_WOBBLE_SECS := 0.25      # after the pop, the bubble bobs 1 art px every this many seconds
const BC_ART_PX := 3.0            # screen px per art pixel (the preview's ART_PX)
const BC_HEAD_GAP := 2.0          # art px between the tail tip and the top of his head
const BC_EDGE := 6.0              # screen px: the bubble stays this far inside the view
const BC_TOP := 90.0              # screen px: ... and under the score bar and the pause button at the top
const BC_HEAD_DROP := 14.0        # sim px (x the depth's size): player_head_screen() is the frame's head line, the
                                  # drawn hair sits about this much lower, so the tail tip lands just over the hair
const BC_FLAT_HEAD := 26.0        # FLAT (top-down sprites): the tail tip this far (sim px) over his floor point
# the bubble sprite (art px), as make_ball_call.py bubble_sprite(): "BALL!" in the 5 x 7 font at bold 2
const BC_BOLD := 2
const BC_RADIUS := 5              # the body's corner radius
const BC_TAIL := 7                # tail length under the body
const BC_PAD := 3                 # sprite border around the body (holds the outline)
const BC_OUTLINE := 2             # dark outline thickness
const BC_DARK := Color8(20, 18, 28)
const BC_WHITE := Color8(250, 250, 246)
const BC_SHADE := Color8(200, 204, 214)
# BALL! per team (main.gd HUMAN_TEAM 0 is BLUE): the text and the light color of the pop ticks
const BC_TEAM_MAIN := [Color8(70, 145, 240), Color8(232, 72, 62)]
const BC_TEAM_LIGHT := [Color8(165, 210, 255), Color8(255, 170, 160)]
const BC_FONT := {
	"B": ["1111.", "1...1", "1...1", "1111.", "1...1", "1...1", "1111."],
	"A": [".111.", "1...1", "1...1", "11111", "1...1", "1...1", "1...1"],
	"L": ["1....", "1....", "1....", "1....", "1....", "1....", "11111"],
	"!": ["1", "1", "1", "1", "1", ".", "1"],
}
const BALL_CALL_SHOTS_FLAG := "--ballcall-shots"   # test only: -- --ballcall-shots DIR saves frames with a bubble
const BC_SHOT_AGE := 0.5          # test only: a shot this long after the bubble popped (pop done)
const BC_SHOT_COUNT := 3          # test only: this many shots, then the run quits
const BC_SHOT_GAP := 2.0          # test only: at least this many seconds between two shots

var game                          # main.gd
var _mate = null                  # who shows the bubble (null: nobody)
var _age := 0.0                   # seconds since his bubble popped
var _closed_t := 0.0              # seconds he has not been wide open (while shown)
var _out_t := -1.0                # >= 0: shrinking out
var _cand = null                  # the most open wide-open mate right now (not shown yet)
var _cand_t := 0.0                # seconds he has been that
var _opps: Array = []             # reused: opponent positions
var _tex: Array = [null, null]    # the bubble sprite per team (ImageTexture, built once)
var _tip := Vector2.ZERO          # the tail tip in the sprite (art px)
var _shots_dir := ""
var _shots_done := 0
var _shot_clock := 0.0
var _shot_taken := false          # this bubble was already shot

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == BALL_CALL_SHOTS_FLAG and i + 1 < args.size():
			_shots_dir = args[i + 1]
		elif args[i].begins_with(BALL_CALL_SHOTS_FLAG + "="):
			_shots_dir = args[i].get_slice("=", 1)

# the mate showing the bubble, or null (tests)
func shown_mate():
	return _mate

func _process(delta: float) -> void:
	if game == null:
		return
	_shot_clock += delta
	var h = _holder()
	if h == null:
		_hide()   # the human let go (pass, shot) or lost the ball: gone at once
		queue_redraw()
		return
	var best = _most_open(h)
	if _mate != null and _out_t < 0.0:
		if _mate == best or _is_open(h, _mate):
			_closed_t = 0.0
		else:
			_closed_t += delta
			if _closed_t >= BC_OFF_SECS:
				_out_t = 0.0
	if _out_t >= 0.0:
		_out_t += delta
		if _out_t >= BC_OUT_SECS:
			_hide()
	if _mate == null:
		if best != null and best == _cand:
			_cand_t += delta
		else:
			_cand = best
			_cand_t = 0.0
		if _cand != null and _cand_t >= BC_ON_SECS:
			_mate = _cand
			_age = 0.0
			_closed_t = 0.0
			_out_t = -1.0
			_shot_taken = false
			game.stat("ball_calls")
	else:
		_age += delta
	_test_shot()
	queue_redraw()

func _hide() -> void:
	_mate = null
	_out_t = -1.0
	_cand = null
	_cand_t = 0.0

# the human holding the ball in live play, or null
func _holder():
	if game.autoplay or game.game_over or game.human_player == null or game.ball == null:
		return null
	if game.rules.ft_active or game.countdown_frozen() or (game.menu != null and game.menu.showing):
		return null
	var b = game.ball
	if b.state != b.HELD or b.holder != game.human_player:
		return null
	if game.human_player.shooting or str(game.human_player.rim_kind) != "":
		return null   # going up (jumper, layup, dunk): no pass to call for any more
	return game.human_player

func _fill_opps(team: int) -> void:
	_opps.clear()
	for o in game.teams[1 - team]:
		_opps.append(o.position)

func _is_open(h, m) -> bool:
	_fill_opps(h.team)
	return Reads.wide_open(m.position, game.attack_hoop(h.team), game.ball.position, _opps)

# the wide-open teammate with the most room (the nearest opponent furthest off), or null
func _most_open(h):
	_fill_opps(h.team)
	var hoop: Vector2 = game.attack_hoop(h.team)
	var bp: Vector2 = game.ball.position
	var best = null
	var best_ft := -1.0
	for m in game.teams[h.team]:
		if m == h:
			continue
		if not Reads.wide_open(m.position, hoop, bp, _opps):
			continue
		var ft: float = Reads.open_ft(m.position, _opps)
		if ft > best_ft:
			best_ft = ft
			best = m
	return best

# ---------------- drawing ----------------

func _draw() -> void:
	if _mate == null or game == null:
		return
	var team: int = clampi(int(_mate.team), 0, 1)
	var tex: ImageTexture = _bubble_tex(team)
	# viewport pixels: undo the camera (and the layer) so the bubble keeps its screen size at any zoom
	var to_vp: Transform2D = get_global_transform_with_canvas()
	draw_set_transform_matrix(to_vp.affine_inverse())
	var vis: Rect2 = get_viewport_rect()
	var head: Vector2 = to_vp * (game.player_head_screen(_mate) + Vector2(0, BC_HEAD_DROP * View.size_at(_mate.position)))
	if not View.angled():
		head = to_vp * (View.to_screen(_mate.position) - Vector2(0, BC_FLAT_HEAD))
	var k: float = _pop_scale()
	var wob := 0.0
	if _age >= BC_POP_SECS and int(floorf(_age / BC_WOBBLE_SECS)) % 2 == 1:
		wob = 1.0
	var px: float = BC_ART_PX * k
	var size: Vector2 = Vector2(tex.get_width(), tex.get_height()) * px
	var anchor: Vector2 = head + Vector2(1.0, -BC_HEAD_GAP - wob) * BC_ART_PX   # the tail points at his head
	var top_left: Vector2 = anchor - _tip * px
	# kept inside the view (fx.gd's popup rule), under the score bar
	if vis.size.x > size.x + BC_EDGE * 2.0:
		top_left.x = clampf(top_left.x, vis.position.x + BC_EDGE, vis.end.x - BC_EDGE - size.x)
	if vis.size.y > size.y + BC_TOP + BC_EDGE:
		top_left.y = clampf(top_left.y, vis.position.y + BC_TOP, vis.end.y - BC_EDGE - size.y)
	top_left = top_left.round()
	draw_texture_rect(tex, Rect2(top_left, size), false)
	if _age < BC_TICK_SECS and _out_t < 0.0:
		_draw_ticks(top_left, size, team)
	draw_set_transform_matrix(Transform2D.IDENTITY)

# 0.3 -> 1.25 -> 1 over BC_POP_SECS, then 1; shrinking out to 0.3 over BC_OUT_SECS
func _pop_scale() -> float:
	if _out_t >= 0.0:
		return lerpf(1.0, 0.3, clampf(_out_t / BC_OUT_SECS, 0.0, 1.0))
	if _age >= BC_POP_SECS:
		return 1.0
	var u: float = _age / BC_POP_SECS
	if u < 0.6:
		return 0.3 + (1.25 - 0.3) * (u / 0.6)
	return 1.25 - 0.25 * ((u - 0.6) / 0.4)

# five short strokes fanning out over the bubble while it pops
func _draw_ticks(top_left: Vector2, size: Vector2, team: int) -> void:
	var c: Vector2 = top_left + size * 0.5 - Vector2(0, 3.0 * BC_ART_PX)
	var r: float = size.x * 0.5 + (3.0 + 6.0 * (_age / BC_TICK_SECS)) * BC_ART_PX
	for ang in [-150.0, -110.0, -70.0, -30.0, 10.0]:
		var a: float = deg_to_rad(ang)
		var d := Vector2(cos(a), sin(a) * 0.55)
		var p0: Vector2 = c + d * r
		var p1: Vector2 = c + d * (r + 4.0 * BC_ART_PX)
		draw_line(p0, p1, BC_DARK, 3.0 * BC_ART_PX * 0.67)
		draw_line(p0, p1, BC_TEAM_LIGHT[team], BC_ART_PX * 0.67)

# ---------------- the bubble sprite (art px), built once per team ----------------

func _bubble_tex(team: int) -> ImageTexture:
	if _tex[team] != null:
		return _tex[team]
	var text: Array = _text_mask("BALL!")
	var tw: int = (text[0] as Array).size()
	var th: int = text.size()
	var bw: int = tw + 10
	var bh: int = th + 8
	var w: int = bw
	var h: int = bh + BC_TAIL
	var mid: int = bw >> 1
	var tail := PackedVector2Array([Vector2(mid - 6, bh - 2), Vector2(mid + 1, bh - 2), Vector2(mid - 8, h - 1)])
	var sw: int = w + BC_PAD * 2
	var sh: int = h + BC_PAD * 2
	var body := []      # [y][x] bool over the sprite
	for y in sh:
		var row := []
		for x in sw:
			row.append(_in_body(x - BC_PAD, y - BC_PAD, bw, bh, tail))
		body.append(row)
	var img: Image = Image.create(sw, sh, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in sh:
		for x in sw:
			if body[y][x]:
				var col: Color = BC_WHITE
				var bx: int = x - BC_PAD
				var by: int = y - BC_PAD
				if by >= bh - 3 and by <= bh - 2 and bx >= 2 and bx <= bw - 3:
					col = BC_SHADE
				var tx: int = bx - 5
				var ty: int = by - 4
				if _mask_at(text, tx, ty):
					col = BC_TEAM_MAIN[team]
				elif _mask_near(text, tx, ty, 1):
					col = BC_DARK
				img.set_pixel(x, y, col)
			elif _near(body, x, y, BC_OUTLINE):
				img.set_pixel(x, y, BC_DARK)
	_tip = Vector2(BC_PAD + mid - 8, BC_PAD + h - 1) + Vector2(0.5, 0.5)
	_tex[team] = ImageTexture.create_from_image(img)
	return _tex[team]

func _in_body(x: int, y: int, bw: int, bh: int, tail: PackedVector2Array) -> bool:
	if x >= 0 and y >= 0 and x < bw and y < bh:
		var cx: float = clampf(float(x) + 0.5, float(BC_RADIUS), float(bw - BC_RADIUS))
		var cy: float = clampf(float(y) + 0.5, float(BC_RADIUS), float(bh - BC_RADIUS))
		return Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(Vector2(cx, cy)) <= float(BC_RADIUS) + 0.25
	return Geometry2D.is_point_in_polygon(Vector2(float(x) + 0.5, float(y) + 0.5), tail)

# the word in the 5 x 7 font as rows of bools, each font pixel BC_BOLD x BC_BOLD
func _text_mask(word: String) -> Array:
	var rows := []
	for j in 7:
		var row := []
		for ci in word.length():
			var glyph: Array = BC_FONT[word[ci]]
			var line: String = glyph[j]
			for i in line.length():
				for _b in BC_BOLD:
					row.append(line[i] == "1")
			if ci < word.length() - 1:
				for _b in BC_BOLD:
					row.append(false)
		for _b in BC_BOLD:
			rows.append(row)
	return rows

func _mask_at(m: Array, x: int, y: int) -> bool:
	if y < 0 or y >= m.size() or x < 0 or x >= (m[0] as Array).size():
		return false
	return m[y][x]

func _mask_near(m: Array, x: int, y: int, r: int) -> bool:
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if _mask_at(m, x + dx, y + dy):
				return true
	return false

func _near(grid: Array, x: int, y: int, r: int) -> bool:
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var yy: int = y + dy
			var xx: int = x + dx
			if yy >= 0 and yy < grid.size() and xx >= 0 and xx < (grid[0] as Array).size() and grid[yy][xx]:
				return true
	return false

# ---------------- test only: -- --ballcall-shots DIR (xvfb) ----------------

func _test_shot() -> void:
	if _shots_dir == "" or _mate == null or _shot_taken or _age < BC_SHOT_AGE or _shot_clock < BC_SHOT_GAP:
		return
	_shot_taken = true
	_shot_clock = 0.0
	_shots_done += 1
	var path: String = _shots_dir.path_join("hoops_ballcall_%d.png" % _shots_done)
	get_viewport().get_texture().get_image().save_png(path)
	print("BALLCALL SHOT %s (mate %d of team %d, view %s)" % [path, game.teams[_mate.team].find(_mate), _mate.team,
			"angled" if View.angled() else "flat"])
	if _shots_done >= BC_SHOT_COUNT:
		get_tree().quit()
