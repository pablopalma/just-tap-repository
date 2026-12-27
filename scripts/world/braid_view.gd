class_name BraidView
extends Node2D
## Fruto (chapter 6; docs/brief-juego-completo.md §6): growing, more than one thing at once. The light is
## three lights, each at the tip of its own branch, and the branches grow upwards braiding with one
## another: the notes come down along all three, now on one, now on another, and every note caught sprouts
## a leaf on its branch. Every barrier broken draws the three together for a moment, and the braid grows
## wider with the chapter. Breaking the last, the lights meet, and from where they met the branches weave
## a flower round the light, which ripens in the middle into a fruit: `ripened`.
## Before it, `shoot` (Flor's second half, 46–50): out of the dark comes one green shoot; its first barrier
## broken splits it in two, green and gold, and the light grows with them. The last draws the two lights
## together, and the third is born there: `ripened`, and Fruto begins with three.
## The owner (main.gd) sets `climb` (0..1) and `notes` (PhraseLine.upcoming) and calls tap(caught),
## knot() on every barrier and bloom() on the last.

signal ripened

const LIGHT_Y := 0.64
const PX := 62.0             # px a beat grows (at 720 high)
const TURN := 8.0            # beats of a whole turn of the braid
const WIDE := Vector2(44.0, 128.0)  # px from the middle to a branch at its widest: at first, at the end
const LEAF := 56.0           # px
const END_TIME := 15.0
const SHOOT_END := 6.5       # the shoot's end, shorter: the two meet and the third is born
const MEET := 2.8            # seconds the lights take to come together
const PETALS := 5            # of each branch in each ring of the flower
const RINGS := [285.0, 205.0, 128.0]

var layer := 3
var shoot := false
var split := false           # the shoot has already split in two
var _count := 3
var _split_at := -INF        # the beat it splits
var _dim := 0.0              # how much of the dark is left
var shown := 0.0
var climb := 0.0
var notes: Callable
var _t := 0.0
var _canvas: CanvasLayer
var _root: Node2D
var _air: ColorRect
var _mat: ShaderMaterial
var _b := 0.0                      # beats grown
var _climb := 0.0
var _near: Array = []              # last frame's notes, to know which one a tap caught
var _glow := [0.0, 0.0, 0.0]
var _leaves: Array[Dictionary] = []  # {s, b, side, t, size}
var _knots: Array[float] = []      # where the branches come together (beats)
var _rings: Array[Dictionary] = []
var _dust: Array[Dictionary] = []
var _end := -1.0
var _sung := 0
var _done := false
var _cols: Array[Color] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer
	add_child(_canvas)
	_air = ColorRect.new()
	_air.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_air.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/grove.gdshader")
	_air.material = _mat
	_canvas.add_child(_air)
	_root = Node2D.new()
	_root.draw.connect(_draw_view)
	_canvas.add_child(_root)
	_climb = climb
	_dim = 1.0 - climb if shoot else 0.0
	if shoot:
		_count = 2
		_split_at = -INF if split else INF
	_rng.seed = 6
	_cols = [Color("#4f8a5e"), Color("#c99a3c"), Color("#4a7fa6")]
	# it comes in already grown a little, with leaves on what is below
	for i in (3 if shoot else 7):
		_leaves.append(_leaf(i % _count, -0.7 * i - 0.8, 2.0))


## How much of the dark is left (the shoot), 1..0.
func dim() -> float:
	return _dim


func tap(caught: bool) -> void:
	if _end >= 0.0:
		return
	if not caught:
		return
	var best := {}
	for n in _near:
		if n.state == 0 and (best.is_empty() or absf(n.ahead) < absf(best.ahead)):
			best = n
	var s: int = _strand_of(best) if not best.is_empty() else 0
	_glow[s] = 1.0
	_leaves.append(_leaf(s, _b, 0.0))
	_rings.append({"p": _at(s, _b), "t": 0.0, "s": s})


## A barrier broken: the shoot splits, the first time; after that, the branches come together just ahead, and a breath of leaves goes off.
func knot() -> void:
	if shoot and _split_at == INF:
		_split_at = _b
		_rings.append({"p": _at(0, _b), "t": 0.0, "s": 1, "big": true})
		_scatter(_at(0, _b), 22, Palette.GOLD)
		Music.choir_swell()
		return
	_knots.append(_b + 2.6)
	if _knots.size() > 6:
		_knots.pop_front()
	Music.choir_swell()
	for s in _count:
		_glow[s] = 1.0
		_scatter(_at(s, _b), 6, _cols[s])


## The last barrier broken: the lights meet and the branches weave the flower.
func bloom() -> void:
	if _end >= 0.0:
		return
	_end = 0.0
	Music.choir_swell()


func _leaf(s: int, b: float, t: float) -> Dictionary:
	return {"s": s, "b": b, "t": t, "side": 1.0 if _rng.randf() < 0.5 else -1.0, "size": LEAF * _rng.randf_range(0.8, 1.35)}


func _scatter(p: Vector2, n: int, col: Color) -> void:
	for i in n:
		_dust.append({"p": p, "v": Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(30.0, 130.0) * _unit(), "t": 0.0,
			"life": _rng.randf_range(0.9, 2.0), "r": _rng.randf_range(1.5, 3.6) * _unit(), "col": col})


func _process(delta: float) -> void:
	_t += delta
	_climb = lerpf(_climb, climb, 1.0 - exp(-1.2 * delta))
	_dim = 1.0 - _climb if shoot else 0.0
	var beat := maxf(0.2, Music._s16() * 4.0)
	_b += delta / beat * (1.0 if _end < 0.0 else 1.0 - smoothstep(0.0, MEET, _end))
	for i in 3:
		_glow[i] = maxf(0.0, _glow[i] - delta * 1.8)
	_near = notes.call() if notes.is_valid() and _end < 0.0 else []
	for l in _leaves:
		l.t += delta
	if not _leaves.is_empty() and _leaves[0].b < _b - 12.0:
		_leaves.pop_front()
	for list in [_rings, _dust]:
		for i in range(list.size() - 1, -1, -1):
			var m: Dictionary = list[i]
			m.t += delta
			if m.has("v"):
				m.p += m.v * delta
				m.v = m.v * exp(-1.1 * delta) + Vector2(0.0, 14.0) * _unit() * delta
			if m.t > m.get("life", 1.3):
				list.remove_at(i)
	if _end >= 0.0:
		_tend_end(delta)
	var vp := get_viewport_rect().size
	_mat.set_shader_parameter("aspect", vp.x / vp.y)
	_mat.set_shader_parameter("travel", _b * PX / 720.0)
	_mat.set_shader_parameter("time", _t)
	_mat.set_shader_parameter("open", smoothstep(MEET, 9.0, _end))
	_mat.set_shader_parameter("dim", _dim)
	var a := clampf(shown, 0.0, 1.0)
	_air.modulate.a = a
	_root.modulate.a = a
	_root.queue_redraw()


func _tend_end(delta: float) -> void:
	var was := _end
	_end += delta
	if was < MEET and _end >= MEET:   # they are one
		_rings.append({"p": _heart(), "t": 0.0, "s": 1, "big": true})
		_scatter(_heart(), 24, Palette.GOLD)
		Music.resolve_chord()
	if shoot:
		if _end >= SHOOT_END and not _done:
			_done = true
			ripened.emit()
		return
	# each branch sings as its petals go round, one after another, then all together
	var due := int(clampf((_end - MEET - 0.3) / 0.5, 0.0, 9.0))
	while _sung < due:
		Music.play_celesta([5, 7, 8, 7, 8, 10, 8, 10, 12][_sung])
		_sung += 1
	if was < 9.0 and _end >= 9.0:
		Music.choir_swell()
	if _end > 7.0 and _rng.randf() < delta * 10.0:
		var u := _unit()
		var d := Vector2.from_angle(_rng.randf() * TAU)
		_dust.append({"p": _heart() + d * _rng.randf_range(30.0, 260.0) * u, "v": Vector2(_rng.randf_range(-12.0, 12.0), -34.0) * u, "t": 0.0,
			"life": _rng.randf_range(2.0, 3.4), "r": _rng.randf_range(1.5, 3.2) * u, "col": Palette.GOLD})
	if _end >= END_TIME and not _done:
		_done = true
		ripened.emit()


func _unit() -> float:
	return get_viewport_rect().size.y / 720.0


func _light_y() -> float:
	var y := LIGHT_Y
	if _end >= 0.0:
		y = lerpf(LIGHT_Y, 0.46, smoothstep(0.5, MEET + 2.0, _end))
	return y * get_viewport_rect().size.y


func _heart() -> Vector2:
	return Vector2(get_viewport_rect().size.x * 0.5, _light_y())


## Which branch a note comes down: by its place in the bar, so it never changes while it comes.
func _strand_of(n: Dictionary) -> int:
	var beat := Music._heard_time() / maxf(0.2, Music._s16() * 4.0) + float(n.ahead)
	if _count == 2:
		return posmod(floori(beat + 0.05), 2)
	return posmod(roundi(beat * 2.0), 3)


## How wide the braid is at beat b: drawn together at the knots, and at the end where the lights meet.
func _wide(b: float) -> float:
	var w := lerpf(WIDE.x, WIDE.y, _climb * (0.6 if shoot else 1.0))
	if shoot:
		w *= smoothstep(0.0, 2.2, b - _split_at) if _split_at < INF else 0.0
	for k in _knots:
		w *= 1.0 - 0.94 * exp(-pow((b - k) / 0.8, 2.0))
	if _end >= 0.0:
		w *= 1.0 - smoothstep(0.0, MEET, _end) * exp(-pow((b - _b) / 2.6, 2.0))
	return w * _unit()


func _phase(s: int, b: float) -> float:
	return TAU * (b / TURN + s / float(_count))


## Branch s at beat b: up the screen as it grows.
func _at(s: int, b: float) -> Vector2:
	var sway := sin(b * 0.21 + _t * 0.25) * 14.0 * _unit()
	if _end >= 0.0:
		sway *= 1.0 - smoothstep(0.0, MEET, _end)
	return Vector2(_heart().x + sway + _wide(b) * sin(_phase(s, b)), _light_y() - (b - _b) * PX * _unit())


## Branch s's colour at beat b: before the split there is only the green one.
func _col(s: int, b: float) -> Color:
	if not shoot:
		return _cols[s]
	return _cols[0].lerp(_cols[s], smoothstep(0.0, 2.0, b - _split_at) if _split_at < INF else 0.0).lightened(0.25 * _dim)


func _draw_view() -> void:
	var vp := get_viewport_rect().size
	var u := _unit()
	var fade := 1.0 - smoothstep(0.0, 1.6, _end)
	# the way ahead, faint
	if fade > 0.0:
		for s in _count:
			var pts := PackedVector2Array()
			for i in 45:
				pts.append(_at(s, _b + i * 0.25))
			_root.draw_polyline(pts, Color(_col(s, _b), (0.26 + 0.2 * _dim) * fade), 1.8 * u, true)
	for l in _leaves:
		_draw_leaf(l, u)
	_draw_grown(vp, u)
	if _end < 0.0:
		_draw_notes(u)
	if _end > MEET and not shoot:
		_draw_flower(u)
	elif _end > MEET:
		_draw_third(u)
	for m in _dust:
		var k: float = m.t / m.life
		_root.draw_circle(m.p, m.r * (1.0 - 0.4 * k), Color(m.col, 0.8 * (1.0 - k)))
	for m in _rings:
		var k: float = m.t / 1.3
		var e := 1.0 - pow(1.0 - k, 3.0)
		var big: bool = m.has("big")
		_root.draw_arc(m.p, lerpf(10.0, 320.0 if big else 46.0, e) * u, 0.0, TAU, 90 if big else 40, Color(Palette.GOLD if big else _cols[m.s], 0.85 * (1.0 - k)), (3.5 if big else 2.2) * u, true)
	_draw_lights(u)
	if _end >= 0.0:
		var w := smoothstep((SHOOT_END if shoot else END_TIME) - (1.4 if shoot else 2.2), SHOOT_END if shoot else END_TIME, _end)
		if w > 0.0:
			_root.draw_rect(Rect2(Vector2.ZERO, vp), Color(1.0, 0.985, 0.95, w))


## What has grown: short stretches drawn from the farthest to the nearest, each with a pale edge, so the
## branches pass over and under each other.
func _draw_grown(vp: Vector2, u: float) -> void:
	var from := _b - (vp.y - _light_y()) / (PX * u) - 0.5
	var step := 0.25
	var b := floorf(from / step) * step   # stretches fixed to the branch, so nothing shimmers
	while b < _b:
		var b1 := minf(b + step, _b)
		var order := range(_count)
		order.sort_custom(func(x: int, y: int) -> bool: return cos(_phase(x, b)) < cos(_phase(y, b)))
		for s in order:
			var near: float = 0.5 + 0.5 * cos(_phase(s, b))
			var pts := PackedVector2Array()
			for i in 5:
				pts.append(_at(s, lerpf(b - 0.03, b1 + 0.03, i / 4.0)))
			var w := lerpf(4.0, 7.5, near) * u
			_root.draw_polyline(pts, Color(Color(0.93, 0.94, 0.86).lerp(Color(0.05, 0.1, 0.09), _dim), 0.85), w + 4.5 * u, true)
			_root.draw_polyline(pts, _col(s, b).lightened(0.22 * (1.0 - near)), w, true)
			_root.draw_polyline(pts, Color(_col(s, b).lightened(0.45), 0.5), w * 0.3, true)
		b += step


func _draw_leaf(l: Dictionary, u: float) -> void:
	var p := _at(l.s, l.b)
	if p.y > get_viewport_rect().size.y + 60.0 * u:
		return
	var k: float = 1.0 - exp(-3.0 * float(l.t))
	var along := (_at(l.s, l.b + 0.1) - _at(l.s, l.b - 0.1)).normalized()
	var side: float = l.side
	var ang := along.angle() + side * lerpf(0.25, 0.95, k) + 0.06 * sin(_t * 1.4 + l.b)
	var d := Vector2.from_angle(ang)
	var n := d.orthogonal()
	var size: float = l.size * u * k
	if size < 2.0:
		return
	var pts := PackedVector2Array()
	for i in 9:
		var x := i / 8.0
		pts.append(p + d * size * x + n * size * 0.24 * sin(PI * pow(x, 0.75)))
	for i in range(7, 0, -1):
		var x := i / 8.0
		pts.append(p + d * size * x - n * size * 0.24 * sin(PI * pow(x, 0.75)))
	var col: Color = _col(l.s, l.b)
	_root.draw_colored_polygon(pts, Color(col.lightened(0.25), 0.72))
	pts.append(pts[0])
	_root.draw_polyline(pts, Color(col.darkened(0.2), 0.6), 1.3 * u, true)
	_root.draw_line(p, p + d * size * 0.85, Color(col.darkened(0.25), 0.5), 1.2 * u, true)


## The notes coming down the branches, each in its branch's colour, turning gold as it lands.
func _draw_notes(u: float) -> void:
	for n in _near:
		var ahead: float = n.ahead
		var s := _strand_of(n)
		var near := 1.0 - clampf(ahead / 5.0, 0.0, 1.0)
		var a := smoothstep(0.0, 0.25, near) * (0.3 if n.state == 1 else 1.0)
		var col: Color = _col(s, _b + ahead).lerp(Palette.GOLD, smoothstep(0.6, 0.97, near))
		if n.len > 0.0:
			var from := _b if n.state == 2 else _b + ahead
			var to: float = _b + ahead + n.len
			var pts := PackedVector2Array()
			for i in 17:
				pts.append(_at(s, lerpf(from, maxf(from, to), i / 16.0)))
			_root.draw_polyline(pts, Color(col, 0.6 * a), 13.0 * u, true)
			_root.draw_polyline(pts, Color(1.0, 0.97, 0.86, 0.9 * a), 5.0 * u, true)
			if n.state == 2:
				_glow[s] = 1.0
				continue
		var p := _at(s, _b + ahead)
		_root.draw_circle(p, 17.0 * u, Color(col, 0.16 * a))
		_root.draw_circle(p, 9.5 * u, Color(col.darkened(0.1), a))
		_root.draw_circle(p, 5.5 * u, Color(1.0, 0.97, 0.88, a))


func _draw_lights(u: float) -> void:
	var one := smoothstep(MEET - 0.6, MEET, _end)
	for s in _count:
		var g: float = _glow[s]
		var p := _at(s, _b) if _end < MEET else _heart()
		var col: Color = _col(s, _b).lerp(Palette.GOLD, 0.35 + 0.65 * maxf(g, one))
		for i in 5:
			var k := i / 4.0
			_root.draw_circle(p, lerpf(34.0 + 18.0 * g, 10.0, k) * u, Color(col.lightened(0.3), 0.09 * (0.5 + k)))
		if _end < 0.0:   # where its notes land
			_root.draw_arc(p, 14.0 * u, 0.0, TAU, 36, Color(_col(s, _b), 0.7), 2.0 * u, true)
		_root.draw_circle(p, (7.0 + 2.5 * g) * u, Color(1.0, 0.98, 0.9))
		_root.draw_circle(p, 3.6 * u, col.darkened(0.1))
	# the light ripens: a round fruit of gold in the heart of the flower
	var ripe := smoothstep(7.5, 11.5, _end) if not shoot else 0.0
	if ripe > 0.0:
		var c := _heart()
		var r := lerpf(8.0, 50.0, ripe) * (1.0 + 0.025 * sin(_t * 2.6)) * u
		for i in 8:
			var k := i / 7.0
			_root.draw_circle(c, lerpf(r * 3.0, r * 1.1, k), Color(1.0, 0.9, 0.6, 0.05 + 0.03 * k))
		for i in 14:   # its roundness, lit from above
			var k := i / 13.0
			_root.draw_circle(c + Vector2(-0.22, -0.28) * r * k, r * (1.0 - 0.88 * k), Color("#d98f35").lerp(Color("#fff3cf"), pow(k, 0.8)))


## The shoot's end: from where the two lights met, three branches open upwards, the blue one new.
func _draw_third(u: float) -> void:
	var c := _heart()
	var p := smoothstep(0.0, 1.0, clampf((_end - MEET) / 2.6, 0.0, 1.0))
	for s in 3:
		var pts := PackedVector2Array()
		for i in 33:
			var k := p * i / 32.0
			pts.append(c + Vector2((s - 1) * 95.0 * sin(PI * 0.5 * k) + 16.0 * sin(k * 5.0 + s * 2.0) * k, -230.0 * k) * u)
		var col := _cols[[0, 2, 1][s]]
		_root.draw_polyline(pts, Color(0.96, 0.96, 0.88, 0.8), 10.0 * u, true)
		_root.draw_polyline(pts, col, 6.0 * u, true)
		_root.draw_circle(pts[-1], 13.0 * u, Color(col.lightened(0.3), 0.3))
		_root.draw_circle(pts[-1], 7.0 * u, Color(1.0, 0.98, 0.9))
		_root.draw_circle(pts[-1], 3.6 * u, col.darkened(0.1))


## The flower: in each ring, every branch goes round once as a line of petals, drawn both ways from the
## stem at the same time, so the three weave through each other; behind the lines, their washes.
func _draw_flower(u: float) -> void:
	var c := _heart()
	for l in RINGS.size():
		var p := smoothstep(0.0, 1.0, clampf((_end - MEET - 0.15 - 0.9 * l) / 3.4, 0.0, 1.0))
		if p <= 0.0:
			continue
		var r: float = RINGS[l] * u * lerpf(0.25, 1.0, 1.0 - pow(1.0 - p, 2.0)) * (1.0 + 0.015 * sin(_t * 1.1 + l))
		var turn := (0.05 if l % 2 == 0 else -0.05) * sin(_t * 0.35)
		for s in 3:
			_draw_round(c, r, p, turn + TAU / PETALS * (s / 3.0 + l / 6.0), _cols[s], l, u)


func _draw_round(c: Vector2, r: float, p: float, turn: float, col: Color, l: int, u: float) -> void:
	const N := 150
	var pts := PackedVector2Array([c])
	var cols := PackedColorArray([Color(1.0, 0.9, 0.62, 0.75 * p)])
	var line := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in N + 1:
		var th := PI * 0.5 + PI * p * (i / float(N) * 2.0 - 1.0)
		var lobe := pow(absf(cos(PETALS * 0.5 * (th - turn))), 0.62)
		var at := c + Vector2.from_angle(th) * r * (0.2 + 0.8 * lobe)
		line.append(at)
		pts.append(at)
		cols.append(Color(col.lightened(0.18 + 0.12 * l), 0.42 * p))
		if i < N:
			idx.append_array([0, i + 1, i + 2])
	RenderingServer.canvas_item_add_triangle_array(_root.get_canvas_item(), idx, pts, cols)
	_root.draw_polyline(line, Color(0.96, 0.96, 0.88, 0.7), 5.5 * u, true)
	_root.draw_polyline(line, Color(col, 0.95), 2.6 * u, true)
