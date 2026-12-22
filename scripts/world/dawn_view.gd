class_name DawnView
extends Node2D
## Alba (chapter 11; docs/brief-juego-completo.md §6): the jumps up. Out of the night the light climbs
## into the dawn, jumping from one floating stone to the next, zigzagging up the sky. It does not go on
## its own: every note caught is one jump. The stones ahead are the phrase's notes, a ring closing on
## each one as its beat comes, so the eye knows when; a long note is a stream of light up from its stone.
## With every barrier the night pales and the sun comes up behind the hills; breaking the last, the light
## jumps on into the open sky and the sun rises whole, its rays taking everything: `risen`.
## The owner (main.gd) sets `dawn` (0..1, the chapter's barriers) and `notes` (PhraseLine.upcoming) and
## calls jump() on every note caught, step() on every barrier, rise() on the last.

signal risen

const GAP := 0.14          # between two stones, in screen heights
const SIDE := 0.17         # how far the zigzag swings, in the screen's smaller side
const LIGHT_AT := 0.64     # where the light rests on the screen, from the top
const JUMP_TIME := 0.34    # seconds a jump takes
const HORIZON := 0.8
const RISE_TIME := 11.0    # the sunrise at the end, to the warm white
const SUN_FROM := 1.02     # the sun's centre (screen heights from the top), at night...
const SUN_TO := 0.83       # ...and at the chapter's last barrier, just breaking the horizon

## The canvas layer it draws on: over the world, under the colour waves and the HUD.
var layer := 3
## How much of it shows (it fades in and out over the game).
var shown := 0.0
## How far into the dawn the chapter is (0..1).
var dawn := 0.0
var notes: Callable
var _t := 0.0
var _canvas: CanvasLayer
var _root: Node2D
var _sky: ColorRect
var _mat: ShaderMaterial
var _ledge := 0            # the stone the light is on, or jumping to
var _from := 0
var _jump := 1.0           # 0..1 through the current jump
var _cam := 0.0            # the camera, in stones climbed (easing after the light)
var _dawn := 0.0           # dawn, eased
var _lit := {}             # stone -> seconds since the light landed on it
var _rings: Array[Dictionary] = []   # {i, t, big}
var _steps := {}           # stone -> true where a barrier broke
var _rise := -1.0          # seconds into the sunrise, or -1
var _done := false
var _kick := 0.0


func _ready() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer
	add_child(_canvas)
	_sky = ColorRect.new()
	_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/dawn_sky.gdshader")
	_sky.material = _mat
	_canvas.add_child(_sky)
	_root = Node2D.new()
	_root.draw.connect(_draw_view)
	_canvas.add_child(_root)
	_dawn = dawn


## A note caught: the light jumps to the next stone.
func jump() -> void:
	if _rise >= 0.0:
		return
	_from = _ledge
	_ledge += 1
	_jump = 0.0
	_lit[_ledge] = 0.0


## A barrier broken: the stone it lands on rings, and the dawn takes a step.
func step() -> void:
	if _rise >= 0.0:
		return
	_steps[_ledge] = true
	_rings.append({"i": _ledge, "t": 0.0, "big": true})
	_kick = 1.0


## The chapter's last barrier: the sun rises.
func rise() -> void:
	if _rise >= 0.0:
		return
	_rise = 0.0
	Music.choir_swell()


func _process(delta: float) -> void:
	_t += delta
	_kick *= exp(-4.0 * delta)
	_dawn = lerpf(_dawn, dawn, 1.0 - exp(-1.2 * delta))
	if _jump < 1.0:
		_jump = minf(1.0, _jump + delta / JUMP_TIME)
		if _jump >= 1.0:
			_rings.append({"i": _ledge, "t": 0.0, "big": false})
	for k in _lit:
		_lit[k] += delta
	for r in _rings:
		r.t += delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return r.t < 1.6)
	if _rise >= 0.0:
		_process_rise(delta)
	_cam = lerpf(_cam, _light_k(), 1.0 - exp(-3.0 * delta))
	var vp := get_viewport_rect().size
	var sun_y := lerpf(SUN_FROM, SUN_TO, smoothstep(0.0, 1.0, _dawn))
	var over := 0.0
	var sun_r := 0.075
	if _rise >= 0.0:
		var k := smoothstep(0.5, 7.0, _rise)
		sun_y = lerpf(SUN_TO, 0.42, k)
		sun_r = lerpf(0.075, 0.13, k)
		over = smoothstep(4.0, RISE_TIME - 1.0, _rise)
	_mat.set_shader_parameter("dawn", _dawn + over)
	_mat.set_shader_parameter("sun", Vector2(0.5, sun_y))
	_mat.set_shader_parameter("sun_r", sun_r)
	_mat.set_shader_parameter("aspect", vp.x / vp.y)
	_mat.set_shader_parameter("drift", _cam * 0.22 + _t * 0.01)
	_mat.set_shader_parameter("horizon", HORIZON)
	var a := clampf(shown, 0.0, 1.0)
	_sky.modulate.a = a
	_root.modulate.a = a
	_root.queue_redraw()


## The sunrise: the light jumps on, up through the stones that are left, into the sky; the sun comes
## up whole, its rays open and a warm white takes everything.
func _process_rise(delta: float) -> void:
	var was := _rise
	_rise += delta
	# three more jumps on its own, on the beat, then it floats up to the sun
	for i in 3:
		var at := 0.4 + i * 0.75
		if was < at and _rise >= at:
			jump()
			Music.play_celesta(2 + i * 2)
	if was < 3.0 and _rise >= 3.0:
		Music.resolve_chord()
		_kick = 1.5
	if was < 5.0 and _rise >= 5.0:
		Music.choir_swell()
	if _rise >= RISE_TIME and not _done:
		_done = true
		risen.emit()


## Where the light is, in stones climbed (fractional in a jump).
func _light_k() -> float:
	var e := _ease(_jump)
	var k := lerpf(float(_from), float(_ledge), e)
	if _rise > 3.0:
		k += smoothstep(3.0, 8.0, _rise) * 3.0   # floating on up, towards the sun
	return k


func _ease(x: float) -> float:
	return 1.0 - pow(1.0 - x, 2.4)


## Stone i on the screen: the zigzag swings by a wandering amount, never the same twice.
func _stone(i: float) -> Vector2:
	var vp := get_viewport_rect().size
	var m := minf(vp.x, vp.y * 1.4)
	var x := SIDE * m * (sin(i * 1.9) * 0.75 + sin(i * 0.53 + 1.0) * 0.45)
	var y := vp.y * LIGHT_AT + (_cam - i) * GAP * vp.y
	return Vector2(vp.x * 0.5 + x, y)


func _unit() -> float:
	return get_viewport_rect().size.y / 720.0


func _draw_view() -> void:
	var vp := get_viewport_rect().size
	var u := _unit()
	_draw_hills(vp, u)
	var gold := Palette.GOLD
	# the stones, from what is below the screen to what is above it
	var first := int(floor(_cam - (1.0 - LIGHT_AT) / GAP)) - 1
	var last := int(ceil(_cam + LIGHT_AT / GAP)) + 1
	var coming := _coming()
	for i in range(maxi(first, 0), last + 1):
		var p := _stone(i)
		var lit: float = _lit[i] if _lit.has(i) else -1.0
		var ahead: float = coming.get(i, -1.0)
		_draw_stone(p, u, i, lit, ahead)
	# a long note: a stream of light up from its stone, as long as it lasts
	for n in _list():
		if n.len <= 0.0:
			continue
		var i: int = n.stone
		var p := _stone(i)
		var top := p + Vector2(0, -n.len * 0.5 * GAP * vp.y)
		var held: bool = n.state == 2
		var al := 0.95 if held else 0.55
		draw_line_soft(p, top, Color(gold, 0.3 * al), 10.0 * u)
		draw_line_soft(p, top, Color(1.0, 0.97, 0.86, al), 3.0 * u)
	for r in _rings:
		var k: float = r.t / 1.6
		var p := _stone(float(r.i))
		var rr: float = lerpf(10.0, 120.0 if r.big else 46.0, 1.0 - pow(1.0 - k, 3.0)) * u
		_root.draw_arc(p, rr, 0.0, TAU, 56, Color(gold, (0.9 if r.big else 0.6) * (1.0 - k)), (4.0 if r.big else 2.0) * u, true)
	_draw_light(u)
	if _rise >= 0.0:
		_draw_rays(vp, u)
		var w := smoothstep(RISE_TIME - 3.5, RISE_TIME, _rise)
		if w > 0.0:
			_root.draw_rect(Rect2(Vector2.ZERO, vp), Color(1.0, 0.97, 0.88, w))


func draw_line_soft(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	_root.draw_line(a, b, col, w, true)
	_root.draw_circle(b, w * 0.5, col)


## The phrase's coming notes, each on its stone: the next one coming on the next stone, and so on.
func _list() -> Array:
	var out: Array = []
	if not notes.is_valid() or _rise >= 0.0:
		return out
	var k := 0
	var list: Array = notes.call()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.ahead < b.ahead)
	for n in list:
		if n.state == 1:
			continue   # missed: it comes round again
		if n.state == 2:
			out.append({"stone": _ledge, "ahead": 0.0, "len": n.len, "state": 2})
			continue
		k += 1
		out.append({"stone": _ledge + k, "ahead": n.ahead, "len": n.len, "state": 0})
	return out


func _coming() -> Dictionary:
	var out := {}
	for n in _list():
		if n.state == 0:
			out[n.stone] = n.ahead
	return out


## A floating stone, watercolour: a soft wash under it, its top lit gold once the light has been on it.
## A coming note's stone glows as its beat nears, a ring closing on it.
func _draw_stone(p: Vector2, u: float, i: int, lit: float, ahead: float) -> void:
	var d := clampf(_dawn, 0.0, 1.0)
	var body := Color(0.24, 0.24, 0.42).lerp(Color(0.62, 0.48, 0.52), d)
	var top := Color(0.5, 0.52, 0.72).lerp(Color(1.0, 0.86, 0.66), d)
	var w := (38.0 + 10.0 * sin(i * 2.7)) * u * (1.25 if _steps.has(i) else 1.0)
	var h := 9.0 * u
	# the wash under it, and its body hanging down like a little cloud of stone
	_root.draw_circle(p + Vector2(0, h * 1.6), w * 0.9, Color(body, 0.08))
	var pts := PackedVector2Array()
	for k in 18:
		var a := PI * k / 17.0
		var r := 1.0 + 0.12 * sin(a * 5.0 + i)
		pts.append(p + Vector2(cos(a) * w * r, sin(a) * h * 2.4 * r))
	_root.draw_colored_polygon(pts, Color(body, 0.92))
	var flat := PackedVector2Array()
	for k in 18:
		var a := PI + PI * k / 17.0
		flat.append(p + Vector2(cos(a) * w, sin(a) * h * 0.6))
	for k in 18:
		var a := PI * k / 17.0
		flat.append(p + Vector2(cos(a) * w, sin(a) * h * 0.5))
	_root.draw_colored_polygon(flat, top)
	if lit >= 0.0:
		var g := 0.55 + 0.45 * exp(-lit * 1.5)
		_root.draw_colored_polygon(flat, Color(Palette.GOLD.lightened(0.25), g))
		_root.draw_circle(p, w * 0.9, Color(Palette.GOLD, 0.06 * g))
	if ahead >= 0.0:
		var near := 1.0 - clampf(ahead / 4.0, 0.0, 1.0)
		var col := Color(1.0, 0.96, 0.85).lerp(Palette.GOLD, smoothstep(0.5, 1.0, near))
		var r := (16.0 + ahead * 26.0) * u
		_root.draw_arc(p + Vector2(0, -h), r, 0.0, TAU, 48, Color(col, 0.85 * smoothstep(0.0, 0.35, near)), 2.2 * u, true)
		_root.draw_circle(p + Vector2(0, -h), 5.0 * u, Color(col, 0.9 * smoothstep(0.0, 0.25, near)))


## The light, in the air in its arc between two stones, or resting on one.
func _draw_light(u: float) -> void:
	var a := _stone(float(_from))
	var b := _stone(float(_ledge))
	var e := _ease(_jump)
	var p := a.lerp(b, e) + Vector2(0, -sin(e * PI) * GAP * get_viewport_rect().size.y * 0.55)
	p += Vector2(0, -16.0 * u)
	if _rise > 3.0:
		var vp := get_viewport_rect().size
		var k := smoothstep(3.0, 8.5, _rise)
		p = p.lerp(Vector2(vp.x * 0.5, vp.y * 0.42), k)
	var beat := pow(1.0 - minf(1.0, fposmod(Music.heard_phase() + 0.06, 1.0) / 0.3), 2.0)
	var s := 1.0 + 0.3 * _kick
	for i in 6:
		var k := i / 5.0
		_root.draw_circle(p, lerpf(56.0, 10.0, k) * u * s, Color(Palette.GOLD.lightened(0.4), (0.06 + 0.03 * beat) * (0.5 + k)))
	_root.draw_circle(p, 8.0 * u * s, Color(1.0, 0.98, 0.9))
	_root.draw_circle(p, 4.0 * u * s, Palette.GOLD.darkened(0.15))


## The hills, three planes of wash at the foot of the sky; as the light climbs they sink away below.
func _draw_hills(vp: Vector2, u: float) -> void:
	var d := clampf(_dawn, 0.0, 1.0)
	var cols := [
		[Color(0.33, 0.3, 0.5), Color(0.93, 0.72, 0.62)],
		[Color(0.24, 0.22, 0.4), Color(0.8, 0.56, 0.5)],
		[Color(0.15, 0.14, 0.28), Color(0.62, 0.4, 0.4)],
	]
	for l in 3:
		var sink := _cam * GAP * vp.y * (0.018 + 0.022 * l)   # slowly: they stay at the foot all the way up
		var base := vp.y * (HORIZON + 0.02 + 0.06 * l) + sink
		if base > vp.y + 40.0:
			continue
		var pts := PackedVector2Array()
		var n := 40
		for k in n + 1:
			var x := vp.x * k / float(n)
			var y := base - (sin(x / vp.x * (4.0 + l * 1.7) + l * 2.0) * 0.5 + 0.5) * vp.y * (0.05 + 0.02 * l) \
				- sin(x / vp.x * 13.0 + l) * vp.y * 0.008
			pts.append(Vector2(x, y))
		pts.append(Vector2(vp.x, vp.y + 2000.0))
		pts.append(Vector2(0, vp.y + 2000.0))
		var c: Color = (cols[l][0] as Color).lerp(cols[l][1], d)
		if _rise >= 0.0:
			c = c.lerp(Color(1.0, 0.86, 0.66), 0.4 * smoothstep(2.0, 8.0, _rise))
		_root.draw_colored_polygon(pts, c)


## The sun's rays, opening from it as it rises.
func _draw_rays(vp: Vector2, u: float) -> void:
	var k := smoothstep(2.5, 7.0, _rise)
	if k <= 0.0:
		return
	var c := Vector2(vp.x * 0.5, vp.y * lerpf(SUN_TO, 0.42, smoothstep(0.5, 7.0, _rise)))
	var reach := vp.length() * 1.2 * k
	for i in 18:
		var a := TAU * i / 18.0 + _t * 0.03
		var wdt := 0.07 + 0.04 * sin(i * 2.3)
		var p1 := c + Vector2.from_angle(a - wdt) * reach
		var p2 := c + Vector2.from_angle(a + wdt) * reach
		var col := Color(1.0, 0.93, 0.7, 0.09 * k)
		_root.draw_primitive(PackedVector2Array([c, p1, p2]), PackedColorArray([col, Color(col, 0.0), Color(col, 0.0)]), PackedVector2Array())
