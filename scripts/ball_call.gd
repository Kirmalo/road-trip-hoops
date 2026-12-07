extends Node2D
# P13-24: the ball call (owner Q3, look A after P13-23: docs/art/ball_call_v1.*, tools/art/make_ball_call.py).
# While the HUMAN holds the ball, a CPU teammate who is wide open (Reads.wide_open()) calls for it: a comic BALL!
# bubble in his team color pops in over his head. At most one bubble (the most open mate), with a short hold both
# ways so it does not flicker. No sound.
#
# Drawing only: this node reads positions and the ball, and writes nothing into the simulation (its only write
# outside itself is the "ball_calls" stats counter). main.gd adds it to the overlay layer in human games only.
# The bubble is drawn in viewport pixels (the camera's zoom undone), at BC_ART_PX screen pixels per art pixel like
# the preview, and kept inside the view and off the A / B buttons; the tail is drawn to the caller (P13-B6).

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
const BC_TAIL := 7                # tail length under the body (the bubble sits this far over the tip when it can)
const BC_TAIL_BASE := 7.0         # P13-B6: the tail's width where it leaves the body (the art's mid-6 .. mid+1)
const BC_TAIL_SLANT := 5.5        # ... its base this much right of the tip, so it slants down-left like the art
const BC_TAIL_INSET := 0.5        # ... and starts this far inside the body, over its outline (no seam)
const BC_SIDE_GAP := 8.0         # art px: a bubble beside him (no room above) sits this much further out, off his head
const BC_A_RADIUS := 90.0         # screen px: touch_controls.gd's A button (75) with its lit STEAL ring (86 + 4)
const BC_B_RADIUS := 72.0         # ... and B (58) with its lit CALL ring (68 + 4)
const BC_BUTTON_GAP := 6.0        # screen px: the bubble stays this far off them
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
var _tail_x := 0.0                # the art's tail tip x over the body (art px from the body's left)
var _body_h := 0.0                # the body's height (art px)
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
	# P13-B6: the tail tip stays on the caller (his head point, kept inside the view: off screen it points at the
	# edge on his side); only the body is placed and clamped, and the tail is drawn from the body to the tip.
	var tip: Vector2 = head + Vector2(1.0, -BC_HEAD_GAP) * BC_ART_PX
	tip.x = clampf(tip.x, vis.position.x + BC_EDGE, vis.end.x - BC_EDGE)
	tip.y = clampf(tip.y, vis.position.y + BC_TOP, vis.end.y - BC_EDGE)
	var top_left: Vector2 = _place_body(tip, size, px, vis)
	top_left.y -= wob * BC_ART_PX
	top_left = top_left.round()
	var body := Rect2(top_left + Vector2(BC_PAD, BC_PAD) * px, size - Vector2(BC_PAD, BC_PAD) * 2.0 * px)
	var tail: PackedVector2Array = _tail_poly(body, tip, px)
	if tail.size() > 0:
		for outline in Geometry2D.offset_polygon(tail, BC_OUTLINE * px, Geometry2D.JOIN_SQUARE):
			draw_colored_polygon(outline, BC_DARK)
	draw_texture_rect(tex, Rect2(top_left, size), false)
	if tail.size() > 0:
		draw_colored_polygon(tail, BC_WHITE)   # over the body's outline where the tail joins it
	if _age < BC_TICK_SECS and _out_t < 0.0:
		_draw_ticks(top_left, size, team)
	draw_set_transform_matrix(Transform2D.IDENTITY)

# the sprite's top-left (viewport px) for a tail tip at `tip`: over him with the tail slanting down as in the art;
# beside him when there is no room above (under the score bar); then kept inside the view and off the A / B buttons
func _place_body(tip: Vector2, size: Vector2, px: float, vis: Rect2) -> Vector2:
	var tl: Vector2 = tip - Vector2(BC_PAD + _tail_x, BC_PAD + _body_h + BC_TAIL) * px
	if tl.y < vis.position.y + BC_TOP:
		tl.y = tip.y - size.y * 0.5
		if tip.x > vis.get_center().x:
			tl.x = tip.x - size.x - (BC_TAIL + BC_SIDE_GAP - BC_PAD) * px
		else:
			tl.x = tip.x + (BC_TAIL + BC_SIDE_GAP - BC_PAD) * px
	tl = _clamp_body(tl, size, vis)
	var btn: Array = _button_circles()
	if not _hits_buttons(Rect2(tl, size), btn):
		return tl
	# the nearest spot clear of both buttons: over, left of or right of either one (kept inside the view)
	var best: Vector2 = _clamp_body(Vector2(tl.x, minf(btn[0][0].y - btn[0][1], btn[1][0].y - btn[1][1]) - size.y), size, vis)
	var best_d := INF
	for c in btn:
		var cen: Vector2 = c[0]
		var rad: float = c[1]
		for cand in [Vector2(tl.x, cen.y - rad - size.y), Vector2(cen.x - rad - size.x, tl.y), Vector2(cen.x + rad, tl.y)]:
			var q: Vector2 = _clamp_body(cand, size, vis)
			var d: float = q.distance_to(tl)
			if d < best_d and not _hits_buttons(Rect2(q, size), btn):
				best_d = d
				best = q
	return best

func _hits_buttons(r: Rect2, btn: Array) -> bool:
	for c in btn:
		if _rect_hits_circle(r, c[0], c[1]):
			return true
	return false

# kept inside the view (fx.gd's popup rule), under the score bar
func _clamp_body(tl: Vector2, size: Vector2, vis: Rect2) -> Vector2:
	if vis.size.x > size.x + BC_EDGE * 2.0:
		tl.x = clampf(tl.x, vis.position.x + BC_EDGE, vis.end.x - BC_EDGE - size.x)
	if vis.size.y > size.y + BC_TOP + BC_EDGE:
		tl.y = clampf(tl.y, vis.position.y + BC_TOP, vis.end.y - BC_EDGE - size.y)
	return tl

# the touch A and B buttons as [center, radius] in viewport px (touch_controls.gd; its mirror_x() handles
# left-handed), with BC_BUTTON_GAP room; none when the controls are hidden
func _button_circles() -> Array:
	var tc = game.controls
	if tc == null or not tc.visible:
		return []
	return [[tc.a_center(), BC_A_RADIUS + BC_BUTTON_GAP], [tc.b_center(), BC_B_RADIUS + BC_BUTTON_GAP]]

func _rect_hits_circle(r: Rect2, c: Vector2, rad: float) -> bool:
	var q := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
	return q.distance_to(c) < rad

# the tail (viewport px): a BC_TAIL_BASE wide base on the body side facing the tip, slid along that side (kept off
# the round corners), and the tip; empty when the tip is under the body
func _tail_poly(body: Rect2, tip: Vector2, px: float) -> PackedVector2Array:
	var ox: float = maxf(body.position.x - tip.x, tip.x - body.end.x)
	var oy: float = maxf(body.position.y - tip.y, tip.y - body.end.y)
	if ox <= 0.0 and oy <= 0.0:
		return PackedVector2Array()
	var half: float = BC_TAIL_BASE * 0.5 * px
	var inset: float = BC_TAIL_INSET * px
	var m: float = BC_RADIUS * px + half
	if oy >= ox:
		var lo_x: float = body.position.x + m
		var hi_x: float = maxf(lo_x, body.end.x - m)
		var cx: float = clampf(tip.x + BC_TAIL_SLANT * px, lo_x, hi_x)
		var y: float = body.end.y - inset if tip.y > body.end.y else body.position.y + inset
		return PackedVector2Array([Vector2(cx - half, y), Vector2(cx + half, y), tip])
	var lo_y: float = body.position.y + m
	var hi_y: float = maxf(lo_y, body.end.y - m)
	var cy: float = clampf(tip.y, lo_y, hi_y)
	var x: float = body.end.x - inset if tip.x > body.end.x else body.position.x + inset
	return PackedVector2Array([Vector2(x, cy - half), Vector2(x, cy + half), tip])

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
	var c: Vector2 = top_left + size * 0.5 - Vector2(0, 0.5 * BC_ART_PX)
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
	var h: int = bh   # P13-B6: the body only; _draw() draws the tail to the caller
	var mid: int = bw >> 1
	var sw: int = w + BC_PAD * 2
	var sh: int = h + BC_PAD * 2
	var body := []      # [y][x] bool over the sprite
	for y in sh:
		var row := []
		for x in sw:
			row.append(_in_body(x - BC_PAD, y - BC_PAD, bw, bh))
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
	_tail_x = float(mid) - 8.0 + 0.5   # where the art's tail tip sits over the body (art px from its left)
	_body_h = float(bh)
	_tex[team] = ImageTexture.create_from_image(img)
	return _tex[team]

func _in_body(x: int, y: int, bw: int, bh: int) -> bool:
	if x >= 0 and y >= 0 and x < bw and y < bh:
		var cx: float = clampf(float(x) + 0.5, float(BC_RADIUS), float(bw - BC_RADIUS))
		var cy: float = clampf(float(y) + 0.5, float(BC_RADIUS), float(bh - BC_RADIUS))
		return Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(Vector2(cx, cy)) <= float(BC_RADIUS) + 0.25
	return false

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
