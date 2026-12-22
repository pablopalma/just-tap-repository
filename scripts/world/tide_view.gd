class_name TideView
extends Node2D
## Bosque (chapter 7; docs/brief-juego-completo.md §6): the tide. Sadness comes in waves. The light
## rides on the sea's surface, and the lines of the water undulate and breathe, swelling and settling
## like a slow breath; they grow towards the middle of the chapter and calm by its end. Every barrier
## broken sends a big wave rolling across. The phrase's notes ride the front wave towards the light.
## Breaking the last, the tide goes out and shows what was buried in the sand: a giant turtle, asleep
## (patience). The sand slides off its shell, it opens its eye, the tide comes back in, and it swims
## away with the light on its shell, into the blue: `ebbed`.
## The owner (main.gd) sets `climb` (0..1, the chapter) and `notes` (PhraseLine.upcoming) and calls
## tap(caught), swell() on every barrier and ebb() on the last.

signal ebbed

const HORIZON := 0.38
const LEVEL := 0.56          # the front wave's mean height, from the top
const LINES := 5             # the water's lines, from the far one to the front
const LIGHT_X := 0.34
const TRAVEL := 5200.0       # px the chapter goes, at 720 high
const NOTE_PX := 38.0        # px per beat (at 720 high), for the notes along the front wave
const BREATH := 8.0          # beats a breath of the sea takes
const SAND := 0.74
const EBB_TIME := 17.0
## The turtle, asleep in the sand (screen units: x of the width, y of the height; its size of the height).
const TURTLE_AT := Vector2(0.56, 0.755)
const TURTLE_SIZE := 0.5

var layer := 3
var shown := 0.0
var climb := 0.0
var notes: Callable
var _t := 0.0
var _canvas: CanvasLayer
var _root: Node2D
var _sky: ColorRect
var _mat: ShaderMaterial
var _climb := 0.0
var _swells: Array[Dictionary] = []   # {t}
var _rings: Array[Dictionary] = []    # {p, t}
var _kick := 0.0
var _ebb := -1.0                      # seconds into the ebb, or -1
var _done := false
var _grains: Array[Dictionary] = []   # sand sliding off the shell
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer
	add_child(_canvas)
	_sky = ColorRect.new()
	_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/tide_sky.gdshader")
	_sky.material = _mat
	_canvas.add_child(_sky)
	_root = Node2D.new()
	_root.draw.connect(_draw_view)
	_canvas.add_child(_root)
	_climb = climb
	_rng.seed = 21


func tap(caught: bool) -> void:
	if _ebb >= 0.0:
		return
	_kick = maxf(_kick, 1.0 if caught else 0.4)
	if caught:
		_rings.append({"p": _light_pos(), "t": 0.0})


## A barrier broken: a big wave rolls across.
func swell() -> void:
	if _ebb >= 0.0:
		return
	_swells.append({"t": 0.0})
	_kick = 1.5


## The last barrier: the tide goes out.
func ebb() -> void:
	if _ebb >= 0.0:
		return
	_ebb = 0.0
	Music.choir_swell()


func _process(delta: float) -> void:
	_t += delta
	_kick *= exp(-4.0 * delta)
	_climb = lerpf(_climb, climb, 1.0 - exp(-1.5 * delta))
	for s in _swells:
		s.t += delta
	_swells = _swells.filter(func(s: Dictionary) -> bool: return s.t < 6.0)
	for r in _rings:
		r.t += delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return r.t < 1.4)
	if _ebb >= 0.0:
		_process_ebb(delta)
	for i in range(_grains.size() - 1, -1, -1):
		var g: Dictionary = _grains[i]
		g.t += delta
		g.v.y += 260.0 * delta
		g.p += g.v * delta
		if g.t > g.life:
			_grains.remove_at(i)
	var vp := get_viewport_rect().size
	_mat.set_shader_parameter("aspect", vp.x / vp.y)
	_mat.set_shader_parameter("drift", _travel() / vp.y)
	_mat.set_shader_parameter("horizon", HORIZON)
	_mat.set_shader_parameter("sand", SAND)
	_mat.set_shader_parameter("light", _brighten())
	var a := clampf(shown, 0.0, 1.0)
	_sky.modulate.a = a
	_root.modulate.a = a
	_root.queue_redraw()


func _process_ebb(delta: float) -> void:
	var was := _ebb
	_ebb += delta
	var vp := get_viewport_rect().size
	if was < 5.0 and _ebb >= 5.0:
		Music.play_celesta(0)
	# the sand slides off the shell
	if _ebb > 4.5 and _ebb < 8.0 and int(was * 20.0) != int(_ebb * 20.0):
		var c := _turtle_c()
		for k in 3:
			var x := c.x + _rng.randf_range(-0.42, 0.42) * TURTLE_SIZE * vp.y
			_grains.append({"p": Vector2(x, c.y - _rng.randf_range(0.02, 0.12) * vp.y), "t": 0.0, "life": _rng.randf_range(0.6, 1.2),
				"v": Vector2(signf(x - c.x) * _rng.randf_range(20.0, 80.0), _rng.randf_range(-30.0, 10.0)), "r": _rng.randf_range(1.5, 3.5)})
	if was < 8.5 and _ebb >= 8.5:
		Music.resolve_chord()   # it opens its eye
		Music.choir_swell()
	if was < 11.0 and _ebb >= 11.0:
		Music.play_celesta(4)
	if _ebb >= EBB_TIME and not _done:
		_done = true
		ebbed.emit()


## A little brighter as the chapter goes, and after the ebb.
func _brighten() -> float:
	return clampf(_climb * 0.5 + (smoothstep(4.0, 12.0, _ebb) * 0.5 if _ebb >= 0.0 else 0.0), 0.0, 1.0)


func _unit() -> float:
	return get_viewport_rect().size.y / 720.0


func _travel() -> float:
	return (_climb * TRAVEL + _t * 18.0) * _unit()


## How big the waves are: sadness comes in waves, biggest towards the middle, calm at the end; and
## the sea breathes, slowly, in and out.
func _amp() -> float:
	var env := 0.45 + 0.75 * sin(PI * clampf(_climb, 0.0, 1.0))
	var beats := Music._heard_time() / maxf(0.2, Music._s16() * 4.0)
	var breath := 0.6 + 0.4 * sin(TAU * beats / BREATH)
	var calm := 1.0 - (smoothstep(0.0, 4.0, _ebb) * 0.85 if _ebb >= 0.0 else 0.0)
	return env * breath * calm


## The water's surface: where it is (from the top) as the tide goes out and comes back.
func _level() -> float:
	if _ebb < 0.0:
		return LEVEL
	var out := smoothstep(0.0, 5.0, _ebb)
	var back := smoothstep(10.0, 15.0, _ebb)
	return lerpf(lerpf(LEVEL, 1.12, out), 0.5, back)


## Line i of the water (0 the far one by the horizon, LINES - 1 the front) at screen x.
func _wave(i: int, x: float) -> float:
	var vp := get_viewport_rect().size
	var u := _unit()
	var k := i / float(LINES - 1)
	var base := lerpf(HORIZON + 0.015, _level(), pow(k, 0.8)) * vp.y
	var par := lerpf(0.15, 1.0, k)
	var wx := (x + _travel() * par) / u
	var amp := _amp() * lerpf(3.0, 22.0, k) * u
	var y := base + amp * sin(wx * 0.011 - _t * 0.9 + i * 1.7) + amp * 0.45 * sin(wx * 0.027 + _t * 0.5 + i)
	# the big waves of the barriers, rolling across from the left
	for s in _swells:
		var at: float = -0.2 * vp.x + s.t * vp.x * 0.32 * lerpf(0.6, 1.0, k)
		var w := 0.12 * vp.x
		y -= 34.0 * u * lerpf(0.3, 1.0, k) * exp(-pow((x - at) / w, 2.0)) * (1.0 - s.t / 6.0)
	return y


func _light_pos() -> Vector2:
	var vp := get_viewport_rect().size
	var x := vp.x * LIGHT_X
	var p := Vector2(x, _wave(LINES - 1, x) - 6.0 * _unit())
	if _ebb >= 0.0:
		# down with the water onto the sand by the turtle; then onto its shell, and away with it
		var sand_y := SAND * vp.y + 4.0 * _unit()
		p.y = minf(p.y, sand_y)
		var on := smoothstep(9.0, 10.5, _ebb)
		if on > 0.0:
			var top := _turtle_c() + Vector2(-0.02, -0.17) * TURTLE_SIZE * vp.y
			var hop := Vector2(0, -sin(on * PI) * 60.0 * _unit())
			p = p.lerp(top, on) + hop
	return p


## The turtle's centre on the screen: in the sand, then swimming up and away.
func _turtle_c() -> Vector2:
	var vp := get_viewport_rect().size
	var c := Vector2(TURTLE_AT.x * vp.x, TURTLE_AT.y * vp.y)
	if _ebb > 11.0:
		var k := smoothstep(11.0, EBB_TIME, _ebb)
		c += Vector2(k * k * 0.75 * vp.x, -k * 0.32 * vp.y)
	return c


func _draw_view() -> void:
	var vp := get_viewport_rect().size
	var u := _unit()
	if _ebb >= 4.0:
		_draw_turtle(vp, u)
	_draw_water(vp, u)
	if _ebb < 0.0 and notes.is_valid():
		_draw_notes(vp, u)
	for r in _rings:
		var k: float = r.t / 1.4
		_root.draw_arc(r.p, lerpf(8.0, 42.0, 1.0 - pow(1.0 - k, 3.0)) * u, 0.0, TAU, 40, Color(Palette.GOLD, 0.75 * (1.0 - k)), 2.0 * u, true)
	for g in _grains:
		_root.draw_circle(g.p, g.r * u, Color(0.72, 0.68, 0.6, 1.0 - g.t / g.life))
	_draw_light(u)
	if _ebb >= 0.0:
		var w := smoothstep(EBB_TIME - 2.5, EBB_TIME, _ebb)
		if w > 0.0:
			_root.draw_rect(Rect2(Vector2.ZERO, vp), Color(1.0, 0.985, 0.95, w))


## The sea: a wash of blue from each line down, deeper for the nearer ones; the lines themselves in ink.
func _draw_water(vp: Vector2, u: float) -> void:
	var step := 16.0 * u
	var n := int(vp.x / step) + 2
	for i in LINES:
		var k := i / float(LINES - 1)
		# the far lines' water ends on the sand (the sea floor); the front one's goes on down over it
		var floor_y := vp.y + 12.0 if i == LINES - 1 else SAND * vp.y + 8.0 * u
		var pts := PackedVector2Array()
		for j in n:
			var x := j * step
			pts.append(Vector2(x, minf(_wave(i, x), floor_y - 8.0)))
		var top_col := Color(0.5, 0.66, 0.8).lerp(Color(0.33, 0.5, 0.7), k)
		var poly := pts.duplicate()
		poly.append(Vector2(pts[pts.size() - 1].x, floor_y))
		poly.append(Vector2(0, floor_y))
		var cols := PackedColorArray()
		for j in pts.size():
			cols.append(Color(top_col, lerpf(0.22, 0.4, k)))
		var deep := 0.92 if i == LINES - 1 else lerpf(0.3, 0.55, k)   # the front: the deep sea over the sand
		cols.append(Color(top_col.darkened(0.35), deep))
		cols.append(Color(top_col.darkened(0.35), deep))
		_root.draw_polygon(poly, cols)
		_root.draw_polyline(pts, Color(Color(0.16, 0.24, 0.36), lerpf(0.35, 0.8, k)), lerpf(1.2, 2.6, k) * u, true)
		# a pale crest on the front line
		if i == LINES - 1:
			_root.draw_polyline(pts, Color(0.92, 0.95, 1.0, 0.25), 6.0 * u, true)


func _draw_notes(vp: Vector2, u: float) -> void:
	var lx := vp.x * LIGHT_X
	for n in notes.call():
		var ahead: float = n.ahead
		var near := 1.0 - clampf(ahead / 5.0, 0.0, 1.0)
		var a := smoothstep(0.0, 0.3, near) * (0.3 if n.state == 1 else 1.0)
		var col := Color(0.95, 0.97, 1.0).lerp(Palette.GOLD, smoothstep(0.55, 0.95, near))
		var x := lx + ahead * NOTE_PX * u
		if x > vp.x + 20.0:
			continue
		if n.len > 0.0:
			var x1: float = lx + (ahead + n.len) * NOTE_PX * u
			var from := lx if n.state == 2 else x
			var pts := PackedVector2Array()
			for k in 13:
				var xx := lerpf(from, x1, k / 12.0)
				pts.append(Vector2(xx, _wave(LINES - 1, xx) - 6.0 * u))
			_root.draw_polyline(pts, Color(col, 0.55 * a), 7.0 * u, true)
			if n.state == 2:
				continue
		var p := Vector2(x, _wave(LINES - 1, x) - 6.0 * u)
		_root.draw_circle(p, 14.0 * u, Color(col, 0.2 * a))
		_root.draw_circle(p, 5.8 * u, Color(0.16, 0.24, 0.36, 0.5 * a))
		_root.draw_circle(p, 4.6 * u, Color(col, 0.95 * a))


func _draw_light(u: float) -> void:
	var p := _light_pos()
	var s := (1.0 + 0.3 * _kick) * u
	var gold := Palette.GOLD
	for i in 6:
		var k := i / 5.0
		_root.draw_circle(p, lerpf(48.0, 9.0, k) * s, Color(gold.lightened(0.3), 0.07 * (0.5 + k)))
	_root.draw_circle(p, 7.5 * s, Color(1.0, 0.98, 0.9))
	_root.draw_circle(p, 3.6 * s, gold.darkened(0.15))


# --- The turtle ---------------------------------------------------------------

## The giant turtle, side on, facing right: its shell domed and parted into plates, its head and
## front flipper, its eye. Buried at first under a mound of sand that slides away; the plates' seams
## turn gold as it wakes; swimming, its flippers row.
func _draw_turtle(vp: Vector2, u: float) -> void:
	var c := _turtle_c()
	var S := TURTLE_SIZE * vp.y
	var awake := smoothstep(8.0, 10.0, _ebb)
	var swim := smoothstep(11.0, 12.5, _ebb)
	var row := sin(_t * 2.2) * swim
	var body := Color(0.27, 0.38, 0.52)
	var plate := Color(0.36, 0.5, 0.66)
	var seam := Color(0.7, 0.8, 0.9).lerp(Palette.GOLD, awake)
	var lift := smoothstep(8.5, 10.5, _ebb)
	# flippers: the far one behind, the near one in front, both rowing when it swims
	_root.draw_colored_polygon(_flipper(c + Vector2(0.18, -0.02) * S, S * 0.9, -0.3 + row * 0.5, true), body.darkened(0.25))
	_root.draw_colored_polygon(_flipper(c + Vector2(-0.3, 0.02) * S, S * 0.45, 0.4 - row * 0.4, false), body.darkened(0.15))
	# the head, lifting as it wakes
	var neck := c + Vector2(0.42, -0.04 - 0.07 * lift) * S
	var head := PackedVector2Array()
	for k in 25:
		var a := TAU * k / 24.0
		head.append(neck + Vector2(cos(a) * 0.13, sin(a) * 0.075).rotated(-0.25 * lift) * S + Vector2(0.06, 0) * S)
	_root.draw_colored_polygon(head, body)
	var eye := neck + Vector2(0.13, -0.025).rotated(-0.25 * lift) * S
	if awake > 0.05:
		_root.draw_circle(eye, 0.018 * S * awake, Color(0.08, 0.1, 0.14))
		_root.draw_circle(eye + Vector2(-0.004, -0.005) * S, 0.006 * S * awake, Color(1.0, 0.96, 0.85, awake))
	else:
		_root.draw_line(eye - Vector2(0.015, 0) * S, eye + Vector2(0.015, 0.004) * S, Color(0.08, 0.1, 0.14), 2.0 * u, true)
	# the shell: a dome, its plates
	var shell := PackedVector2Array()
	for k in 41:
		var a := PI + PI * k / 40.0
		shell.append(c + Vector2(cos(a) * 0.48, sin(a) * 0.26) * S)
	shell.append(c + Vector2(0.46, 0.03) * S)
	shell.append(c + Vector2(-0.46, 0.03) * S)
	_root.draw_colored_polygon(shell, plate)
	_root.draw_polyline(shell + PackedVector2Array([shell[0]]), Color(0.14, 0.2, 0.3), 2.5 * u, true)
	for row_i in 2:
		var ry := -0.08 - 0.1 * row_i
		var count := 5 - row_i
		for k in count:
			var x0 := lerpf(-0.36 + row_i * 0.06, 0.36 - row_i * 0.06, (k + 0.5) / count)
			var hex := PackedVector2Array()
			for j in 7:
				var a := TAU * j / 6.0 + PI / 6.0
				hex.append(c + Vector2(x0 + cos(a) * 0.07, ry + sin(a) * 0.05) * S)
			_root.draw_polyline(hex, Color(seam, 0.85), (1.6 + 1.2 * awake) * u, true)
	# the sand over it, a mound on the sea floor, sliding off as the tide goes
	var buried := 1.0 - smoothstep(4.5, 8.0, _ebb)
	if buried > 0.03:
		var mound := PackedVector2Array()
		for k in 41:
			var x := lerpf(-0.66, 0.72, k / 40.0)
			var h := (0.34 * (1.0 - pow(absf(x - 0.03) / 0.69, 2.0)) + 0.012 * sin(k * 1.7)) * buried
			mound.append(c + Vector2(x, 0.03 - maxf(0.0, h)) * S)
		var a := minf(1.0, buried * 1.5)
		_root.draw_colored_polygon(mound, Color(0.78, 0.75, 0.68, a))
		_root.draw_polyline(mound, Color(0.55, 0.52, 0.47, 0.6 * a), 2.0 * u, true)


func _flipper(root: Vector2, length: float, angle: float, near: bool) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var w := 0.11 if near else 0.08
	for k in 13:
		var t := k / 12.0
		pts.append(root + Vector2(t * 0.62, -w * sin(t * PI) * (1.0 - t * 0.3)).rotated(angle) * length)
	for k in 13:
		var t := 1.0 - k / 12.0
		pts.append(root + Vector2(t * 0.62, w * 0.4 * sin(t * PI)).rotated(angle) * length)
	return pts
