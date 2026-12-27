class_name LoopView
extends Node2D
## Tallo's last stretch (chapter 3; docs/brief-juego-completo.md §6): the loop. Anger goes round and
## round. The light is caught in a ring and runs along it, one lap every time the barrier's phrase comes
## round; the notes stand still on the ring and are played as the light goes over them, and each one
## caught breaks the stretch of ring after it. With the ring broken another closes round it, wider and
## heavier ("it keeps coming back around"). The third does not fly apart: its stretches loosen, and with
## the last one they open outwards and are petals, with the light in the middle: `bloomed`.
## The owner (main.gd) sets `lap` (PhraseLine.lap) and `ring` (0, 1, 2) and calls tap(caught),
## break_ring() on the first two barriers and open_petals() on the last.

signal bloomed

const CENTRE := Vector2(0.5, 0.42)       # above the subtitles; the flower opens lower, in the middle
const CENTRE_BLOOM := Vector2(0.5, 0.5)
const RADII := [0.23, 0.265, 0.295]     # of each ring, in screen heights
const WIDTHS := [13.0, 17.0, 21.0]       # px at 720 high
const EARLY := 0.25                      # beats: a note caught this early still breaks its own stretch
const CLOSE_TIME := 1.4                  # seconds a new ring takes to close
const BLOOM_TIME := 13.0
const LAYERS := 3                        # of petals
const DEEP := Color("#8f2f2c")

var layer := 3
var shown := 0.0
var ring := 0
var lap: Callable
var _t := 0.0
var _canvas: CanvasLayer
var _root: Node2D
var _paper: ColorRect
var _mat: ShaderMaterial
var _angle := -PI / 2.0
var _off := 0.0                    # what is left of a jump in the light's place, easing away
var _running := false
var _stage := -1
var _hits := 0
var _segs: Array[Dictionary] = []  # {a, b (angles from the top), broken, t (since it broke)}
var _now := {}                     # this frame's lap
var _close := 0.0
var _kick := 0.0
var _shake := 0.0
var _radius := 0.0                 # eased, in screen heights
var _heat := 0.3
var _turn := 0.0
var _rings: Array[Dictionary] = []
var _shards: Array[Dictionary] = []
var _trail: Array[Dictionary] = [] # {a, t}
var _dust: Array[Dictionary] = []
var _bloom := -1.0
var _notes_played := 0
var _done := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer
	add_child(_canvas)
	_paper = ColorRect.new()
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/loop_paper.gdshader")
	_paper.material = _mat
	_canvas.add_child(_paper)
	_root = Node2D.new()
	_root.draw.connect(_draw_view)
	_canvas.add_child(_root)
	_radius = RADII[ring]
	_rng.seed = 3


func tap(caught: bool) -> void:
	if _bloom >= 0.0:
		return
	_kick = maxf(_kick, 1.0 if caught else 0.3)
	if caught:
		_rings.append({"p": _light_pos(), "t": 0.0})


## A ring broken whole: what is left of it flies apart.
func break_ring() -> void:
	for s in _segs:
		if not s.broken:
			_break(s, true)
	_segs.clear()
	_stage = -1
	_shake = 1.0
	_rings.append({"p": _centre(), "t": 0.0, "big": true})


## The last ring: its stretches open outwards into petals.
func open_petals() -> void:
	if _bloom >= 0.0:
		return
	if _segs.is_empty():   # jumped straight to the end
		_make_segs([], 24.0)
	for s in _segs:
		if not s.broken:
			s.broken = true
			s.t = 0.0
	_bloom = 0.0
	Music.choir_swell()


func _process(delta: float) -> void:
	_t += delta
	_kick *= exp(-4.5 * delta)
	_shake *= exp(-3.5 * delta)
	_heat = lerpf(_heat, 0.3 + 0.35 * ring, 1.0 - exp(-1.2 * delta))
	_radius = lerpf(_radius, RADII[ring], 1.0 - exp(-2.0 * delta))
	if _bloom < 0.0:
		_run(delta)
	else:
		_tend_bloom(delta)
	for s in _segs:
		s.t += delta
	for list in [_rings, _shards, _trail, _dust]:
		for i in range(list.size() - 1, -1, -1):
			var m: Dictionary = list[i]
			m.t += delta
			if m.has("v"):
				m.p += m.v * delta
				m.v = m.v * exp(-0.9 * delta) + Vector2(0.0, m.get("g", 0.0)) * delta
			if m.t > m.get("life", 1.4):
				list.remove_at(i)
	var vp := get_viewport_rect().size
	var open := smoothstep(0.5, 6.0, _bloom)
	_turn += delta * lerpf(0.12 + 0.3 * _heat, 0.04, open)
	_mat.set_shader_parameter("aspect", vp.x / vp.y)
	_mat.set_shader_parameter("centre", _place())
	_mat.set_shader_parameter("radius", _radius)
	_mat.set_shader_parameter("turn", -_turn)
	_mat.set_shader_parameter("heat", _heat)
	_mat.set_shader_parameter("open", open)
	var a := clampf(shown, 0.0, 1.0)
	_paper.modulate.a = a
	_root.modulate.a = a
	_root.queue_redraw()


## The light on its lap: where the phrase is, it is. Between phrases it coasts, and a new phrase's place
## is reached by easing, never by a jump.
func _run(delta: float) -> void:
	_now = lap.call() if lap.is_valid() else {}
	if _now.is_empty():
		_angle += delta * 0.7
		_running = false
		return
	var at: float = -PI / 2.0 + TAU * _now.phase
	if _stage != _now.stage:
		_stage = _now.stage
		_hits = 0
		_make_segs(_now.notes, _now.total)
		_close = 0.0
		_running = false
	if not _running:
		_off = wrapf(_angle - at, -PI, PI)
		_running = true
	_off *= exp(-3.5 * delta)
	_angle = at + _off
	_close = minf(1.0, _close + delta / CLOSE_TIME)
	while _hits < int(_now.hits):
		_hits += 1
		_break_near(fposmod(float(_now.phase) + EARLY / float(_now.total), 1.0))
	if _trail.is_empty() or absf(wrapf(_angle - float(_trail[-1].a), -PI, PI)) > 0.03:
		_trail.append({"a": _angle, "t": 0.0, "life": 1.1})


## The ring's stretches: each goes from a note to the next, so a note caught breaks what comes after it.
func _make_segs(notes: Array, _total: float) -> void:
	_segs.clear()
	var at: Array[float] = []
	for n in notes:
		at.append(float(n.at))
	if at.size() < 3:
		at.clear()
		for i in 21:
			at.append(i / 21.0)
	for i in at.size():
		var b: float = at[i + 1] if i + 1 < at.size() else at[0] + 1.0
		_segs.append({"a": at[i], "b": b, "broken": false, "t": 0.0})


func _break_near(k: float) -> void:
	var best: Dictionary = {}
	var far := 9.0
	for s in _segs:
		if s.broken:
			continue
		var d := 0.0
		if not (k >= s.a and k < s.b or k + 1.0 < s.b):
			d = minf(absf(wrapf(k - s.a, -0.5, 0.5)), absf(wrapf(k - s.b, -0.5, 0.5)))
		if d < far:
			far = d
			best = s
	if not best.is_empty():
		_break(best, ring < 2)


## A stretch of ring breaks: it comes off in pieces, or (the last ring) only loosens, waiting.
func _break(s: Dictionary, off: bool) -> void:
	s.broken = true
	s.t = 0.0
	_shake = maxf(_shake, 0.45)
	var u := _unit()
	var c := _centre()
	var r: float = _radius * get_viewport_rect().size.y
	var n := maxi(2, roundi((s.b - s.a) * TAU * r / (26.0 * u)))
	for i in n:
		var k: float = lerpf(s.a, s.b, (i + 0.5) / n)
		var dir := Vector2.from_angle(-PI / 2.0 + TAU * k)
		if off:
			_shards.append({"p": c + dir * r, "v": (dir * _rng.randf_range(90.0, 260.0) + dir.orthogonal() * _rng.randf_range(-150.0, -20.0)) * u,
				"g": 160.0 * u, "t": 0.0, "life": _rng.randf_range(1.0, 1.9), "len": (s.b - s.a) * TAU * r / n * 0.45,
				"rot": dir.angle() + PI / 2.0, "spin": _rng.randf_range(-4.0, 4.0), "w": WIDTHS[ring] * u * _rng.randf_range(0.6, 1.0)})
		for j in 2:
			_dust.append({"p": c + dir * (r + _rng.randf_range(-8.0, 8.0) * u), "v": dir.rotated(_rng.randf_range(-0.8, 0.8)) * _rng.randf_range(20.0, 130.0) * u,
				"t": 0.0, "life": _rng.randf_range(0.7, 1.7), "r": _rng.randf_range(1.2, 3.4) * u, "gold": _rng.randf() < 0.4})


func _tend_bloom(delta: float) -> void:
	var was := _bloom
	_bloom += delta
	_angle += delta * 1.6 * (1.0 - smoothstep(0.0, 4.5, _bloom))
	# a note for every few petals as they open
	var due := int(clampf((_bloom - 1.6) / 0.42, 0.0, 8.0))
	while _notes_played < due:
		Music.play_celesta([5, 7, 8, 10, 8, 10, 12, 13][_notes_played])
		_notes_played += 1
	if was < 5.5 and _bloom >= 5.5:
		Music.resolve_chord()
	if was < 7.0 and _bloom >= 7.0:
		Music.choir_swell()
	if _bloom > 4.0 and _rng.randf() < delta * 9.0:   # pollen
		var d := Vector2.from_angle(_rng.randf() * TAU)
		var u := _unit()
		_dust.append({"p": _centre() + d * _rng.randf_range(20.0, 200.0) * u, "v": (d * 24.0 + Vector2(0.0, -26.0)) * u, "t": 0.0,
			"life": _rng.randf_range(2.0, 3.6), "r": _rng.randf_range(1.4, 3.0) * u, "gold": true})
	if _bloom >= BLOOM_TIME and not _done:
		_done = true
		bloomed.emit()


func _unit() -> float:
	return get_viewport_rect().size.y / 720.0


func _place() -> Vector2:
	return CENTRE.lerp(CENTRE_BLOOM, smoothstep(0.5, 5.0, _bloom))


func _centre() -> Vector2:
	var c := get_viewport_rect().size * _place()
	if _shake > 0.01:
		c += Vector2(sin(_t * 71.0), cos(_t * 57.0)) * 5.0 * _shake * _unit()
	return c


func _light_pos() -> Vector2:
	var r: float = _radius * get_viewport_rect().size.y
	if _bloom >= 0.0:
		r *= 1.0 - smoothstep(0.4, 4.0, _bloom)   # let go of the ring, it winds in to the middle
	return _centre() + Vector2.from_angle(_angle) * r


func _draw_view() -> void:
	var vp := get_viewport_rect().size
	var u := _unit()
	var c := _centre()
	var r := _radius * vp.y
	if _bloom < 0.0:
		_root.draw_arc(c, r, 0.0, TAU, 128, Color(Palette.INK, 0.12), 2.0 * u, true)
		_draw_ring(c, r, u)
		_draw_trail(c, r, u)
		_draw_notes(c, r, u)
	else:
		_draw_petals(c, r, u)
	for m in _shards:
		var k: float = m.t / m.life
		var d := Vector2.from_angle(m.rot + m.spin * m.t) * float(m.len) * (1.0 - 0.4 * k)
		_root.draw_line(m.p - d, m.p + d, Color(DEEP.lerp(Palette.chapter_color(1), k), 0.9 * (1.0 - k * k)), m.w * (1.0 - 0.5 * k), true)
	for m in _dust:
		var k: float = m.t / m.life
		var col: Color = Palette.GOLD if m.gold else Palette.chapter_color(1)
		_root.draw_circle(m.p, m.r * (1.0 - 0.4 * k), Color(col, 0.8 * sin(PI * minf(1.0, k + 0.3))))
	for m in _rings:
		var k: float = m.t / 1.4
		var big: bool = m.has("big")
		var e := 1.0 - pow(1.0 - k, 3.0)
		_root.draw_arc(m.p, lerpf(r if big else 10.0 * u, r * 2.4 if big else 44.0 * u, e), 0.0, TAU, 96 if big else 40,
			Color(Palette.GOLD, 0.8 * (1.0 - k)), (4.0 if big else 2.0) * u, true)
	_draw_light(u)
	if _bloom >= 0.0:
		var w := smoothstep(BLOOM_TIME - 2.0, BLOOM_TIME, _bloom)
		if w > 0.0:
			_root.draw_rect(Rect2(Vector2.ZERO, vp), Color(1.0, 0.985, 0.95, w))


## The ring: a heavy brush stroke in stretches, uneven, closing from the light both ways when it is new.
func _draw_ring(c: Vector2, r: float, u: float) -> void:
	var w: float = WIDTHS[ring] * u
	var red := Palette.chapter_color(1)
	var from := fposmod((_angle + PI / 2.0) / TAU, 1.0)
	var reach := 0.5 * smoothstep(0.0, 1.0, _close)
	var beat := 0.5 + 0.5 * cos(TAU * Music._heard_time() / maxf(0.2, Music._s16() * 4.0))
	for s in _segs:
		if s.broken and ring < 2:
			continue
		var gap := 0.0022
		var loose := 0.0
		if s.broken:   # the last ring's: loosened, leaning out, with gold in the break
			loose = 1.0 - exp(-3.0 * float(s.t))
			gap += 0.004 * loose
		var pts := PackedVector2Array()
		var steps := maxi(3, int((s.b - s.a) * 360.0))
		for i in steps + 1:
			var k := lerpf(s.a + gap, s.b - gap, i / float(steps))
			if absf(wrapf(k - from, -0.5, 0.5)) > reach and reach < 0.499:
				if pts.size() > 1:
					_stroke(pts, w, red, loose, beat)
				pts = PackedVector2Array()
				continue
			var rough := (sin(k * TAU * 9.0) + sin(k * TAU * 23.0 + 2.0)) * 1.0 * u
			var lean := loose * (9.0 + 8.0 * sin(PI * i / float(steps))) * u
			pts.append(c + Vector2.from_angle(-PI / 2.0 + TAU * k) * (r + rough + lean))
		if pts.size() > 1:
			_stroke(pts, w, red, loose, beat)


func _stroke(pts: PackedVector2Array, w: float, red: Color, loose: float, beat: float) -> void:
	var dark := DEEP.lerp(red, 0.5 * loose)
	_root.draw_polyline(pts, Color(red, 0.16 + 0.08 * beat), w * 2.1, true)
	_root.draw_polyline(pts, Color(dark, 0.92), w, true)
	_root.draw_polyline(pts, Color(red.lerp(Palette.GOLD, loose), 0.55), w * 0.38, true)


func _draw_trail(c: Vector2, r: float, u: float) -> void:
	for m in _trail:
		var k: float = 1.0 - m.t / 1.1
		_root.draw_circle(c + Vector2.from_angle(m.a) * r, lerpf(2.0, 10.0, k) * u, Color(Palette.GOLD.lightened(0.25), 0.22 * k))


## The notes standing on the ring: each lights as the light comes, with a ring closing on it that
## arrives when it does.
func _draw_notes(c: Vector2, r: float, u: float) -> void:
	if _now.is_empty():
		return
	var total: float = _now.total
	for n in _now.notes:
		var ahead: float = (float(n.at) - float(_now.phase)) * total
		var state: int = n.state
		if ahead < -0.5 and state != 2:   # gone by: it waits for the next lap
			ahead += total
			state = 0
		if state == 3:
			continue
		var near := 1.0 - clampf(ahead / 4.0, 0.0, 1.0)
		var a := _close * (0.35 if state == 1 else lerpf(0.55, 1.0, near))
		var ang: float = -PI / 2.0 + TAU * float(n.at)
		var p := c + Vector2.from_angle(ang) * r
		var col := Color(1.0, 0.95, 0.87).lerp(Palette.GOLD.lightened(0.2), near)
		if n.len > 0.0:
			var from := _angle if state == 2 else ang
			var to: float = ang + TAU * float(n.len)
			if to > from or state != 2:
				_root.draw_arc(c, r, from, to, 32, Color(col, (0.95 if state == 2 else 0.6) * a), (9.0 if state == 2 else 6.0) * u, true)
			if state == 2:
				continue
		_root.draw_circle(p, 9.0 * u, Color(DEEP.darkened(0.35), 0.75 * a))
		_root.draw_circle(p, 6.2 * u, Color(col, a))
		if ahead > 0.0 and ahead < 2.0 and state == 0:
			_root.draw_arc(p, (12.0 + 17.0 * ahead) * u, 0.0, TAU, 40, Color(Palette.GOLD.darkened(0.1), 0.75 * (1.0 - ahead / 2.0)), 2.0 * u, true)


## The stretches of ring turning into petals: each one's outline goes from the thick arc it was to a
## petal rooted in the middle, in three layers, the outer ones first.
func _draw_petals(c: Vector2, r: float, u: float) -> void:
	var n := _segs.size()
	var spin := 0.35 * (1.0 - exp(-_bloom * 0.35)) + 0.012 * sin(_t * 0.7)
	for l in LAYERS:
		for i in range(l, n, LAYERS):
			var s: Dictionary = _segs[i]
			var k := smoothstep(0.0, 1.0, clampf((_bloom - 0.8 - 0.75 * l - 0.09 * (i / LAYERS)) / 3.2, 0.0, 1.0))
			var mid: float = -PI / 2.0 + TAU * (s.a + s.b) * 0.5
			var even := -PI / 2.0 + TAU * (i + 0.5) / n
			_petal(c, r, u, mid + wrapf(even - mid, -PI, PI) * k + spin, (s.b - s.a) * TAU * 0.5, k, l, i)


func _petal(c: Vector2, r: float, u: float, ang: float, half: float, k: float, l: int, i: int) -> void:
	const STEPS := 22
	var breath := 1.0 + 0.02 * sin(_t * 1.3 + i * 0.7)
	var length: float = r * [1.5, 1.14, 0.76][l] * breath * (1.0 + 0.012 * _bloom)
	var wide: float = length * [0.27, 0.29, 0.33][l]
	var w: float = WIDTHS[2] * u
	var out := Vector2.from_angle(ang)
	var side := -out.orthogonal()   # the way the angles go, so the outline never crosses itself
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var rim := PackedVector2Array()
	var red := Palette.chapter_color(1)
	var tip_col: Color = [DEEP.lerp(red, 0.55), red, red.lerp(Color("#eda48f"), 0.6)][l]
	var root_col := Color("#f3cf8e")
	var was_col := DEEP.lerp(red, 0.5).lerp(Palette.GOLD, 0.25)   # the loosened stretch it comes from
	for j in STEPS + 1:
		var q := j / float(STEPS) * 2.0 - 1.0   # -1 .. 1 across
		var arc := ang + half * 0.94 * q
		var a_out := Vector2.from_angle(arc) * (r + w * 0.5 + 12.0 * u)
		var a_in := Vector2.from_angle(arc) * (r - w * 0.5 + 12.0 * u)
		var x := 1.0 - absf(q)
		x = 1.0 - pow(1.0 - x, 1.6)    # rounder at the tip
		var y := signf(q) * _girth(x)
		var p_out := out * length * x + side * wide * y
		var p_in := out * length * 0.05
		pts.append(c + a_out.lerp(p_out, k))
		pts.append(c + a_in.lerp(p_in, k))
		rim.append(pts[-2])
		var shade := 0.93 + 0.07 * sin(q * 9.0 + i)
		cols.append(Color(was_col.lerp(root_col.lerp(tip_col, smoothstep(0.1, 0.9, x)) * shade, k), lerpf(0.92, 0.8, k)))
		cols.append(Color(was_col.lerp(root_col, k), lerpf(0.92, 0.85, k)))
		if j < STEPS:
			var b := j * 2
			idx.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	RenderingServer.canvas_item_add_triangle_array(_root.get_canvas_item(), idx, pts, cols)
	# where the wash dried, darker at the edge, and a few veins
	_root.draw_polyline(rim, Color(DEEP, 0.5 * k), 1.8 * u, true)
	if k > 0.3:
		for v in [-0.45, 0.0, 0.45]:
			var line := PackedVector2Array()
			for j in 9:
				var x := lerpf(0.14, 0.82 - absf(v) * 0.25, j / 8.0)
				line.append(c + out * length * x + side * wide * _girth(x) * v)
			_root.draw_polyline(line, Color(DEEP, 0.2 * smoothstep(0.3, 1.0, k)), 1.3 * u, true)


## A petal's half width along it (0 the root .. 1 the tip): narrow at the root, widest past the middle.
func _girth(x: float) -> float:
	return pow(maxf(0.0, sin(PI * pow(clampf(x, 0.0, 1.0), 1.45))), 0.75)


func _draw_light(u: float) -> void:
	var p := _light_pos()
	var s := (1.0 + 0.35 * _kick + 0.9 * smoothstep(3.0, 7.0, _bloom)) * u
	var gold := Palette.GOLD
	for i in 6:
		var k := i / 5.0
		_root.draw_circle(p, lerpf(44.0, 10.0, k) * s, Color(gold.lightened(0.35), 0.09 * (0.5 + k)))
	_root.draw_circle(p, 9.0 * s, Color(1.0, 0.98, 0.9))
	_root.draw_circle(p, 4.2 * s, gold.darkened(0.1))
