class_name SkyView
extends Node2D
## Cielo (chapter 8; docs/brief-juego-completo.md §6): letting go. Not everything is fought; some of it
## is breathed. The light floats in a blue sky of watercolour clouds, on the wind, breathing; every
## barrier is a wall of cloud ahead that thins as its phrase is played. Among the notes come notes to
## let go (PhraseLine kind "s"): hollow rings. Let pass, they dissolve into the sky and sound on their
## own; touched, they crumple and come round again. The chapter's last wall is made only of them: it
## falls only if you do not touch it. Then the clouds part, the sky opens and the light lets the wind
## carry it up: `opened`.
## The owner (main.gd) sets `climb` (0..1, the chapter), `wall` (0..1, this barrier's phrase) and
## `notes` (PhraseLine.upcoming) and calls tap(caught), release(), grab(), part() on every barrier and
## open_sky() on the last.

signal opened

const LIGHT_AT := Vector2(0.33, 0.54)
const NOTE_PX := 40.0        # px per beat (at 720 high), the notes coming on the wind
const TRAVEL := 4.0          # screen heights the chapter goes
const BREATH := 8.0          # beats a breath takes
const HINTS := 4             # how many times "let it pass" shows
const OPEN_TIME := 12.0

var layer := 3
var shown := 0.0
var climb := 0.0
var wall := 0.0
var notes: Callable
var _t := 0.0
var _canvas: CanvasLayer
var _root: Node2D
var _sky: ColorRect
var _mat: ShaderMaterial
var _climb := 0.0
var _wall := 0.0
var _kick := 0.0
var _rings: Array[Dictionary] = []   # {p, t, kind}: 0 caught, 1 let go, 2 grabbed
var _puffs: Array[Dictionary] = []   # a wall coming apart
var _hints := HINTS
var _open := -1.0
var _done := false
var _font: Font
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer
	add_child(_canvas)
	_sky = ColorRect.new()
	_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/sky_clouds.gdshader")
	_sky.material = _mat
	_canvas.add_child(_sky)
	_root = Node2D.new()
	_root.draw.connect(_draw_view)
	_canvas.add_child(_root)
	_climb = climb
	_font = UIStyle.italic()
	_rng.seed = 8


func tap(caught: bool) -> void:
	if _open >= 0.0:
		return
	_kick = maxf(_kick, 1.0 if caught else 0.35)
	if caught:
		_rings.append({"p": _light_pos(), "t": 0.0, "kind": 0})


## A note let go: it dissolves into the sky.
func release() -> void:
	_rings.append({"p": _light_pos(), "t": 0.0, "kind": 1})
	_hints -= 1
	for k in 5:
		_puffs.append(_puff(_light_pos(), 10.0, 0.6))


## A note to let go, touched: it crumples.
func grab() -> void:
	_rings.append({"p": _light_pos(), "t": 0.0, "kind": 2})
	_kick = 1.2


## A barrier broken: its wall of cloud comes apart, drifting away.
func part() -> void:
	var at := _wall_x()
	var vp := get_viewport_rect().size
	for k in 26:
		_puffs.append(_puff(Vector2(at + _rng.randf_range(-70.0, 70.0) * _unit(), _rng.randf_range(0.0, 1.0) * vp.y), 46.0, 2.6))
	_wall = 0.0


## The chapter's last barrier: the sky opens.
func open_sky() -> void:
	if _open >= 0.0:
		return
	part()
	_open = 0.0
	Music.choir_swell()


func _puff(at: Vector2, size: float, life: float) -> Dictionary:
	return {"p": at, "v": Vector2(_rng.randf_range(10.0, 70.0), _rng.randf_range(-40.0, 20.0)), "t": 0.0,
		"life": life * _rng.randf_range(0.8, 1.3), "r": size * _rng.randf_range(0.6, 1.4)}


func _process(delta: float) -> void:
	_t += delta
	_kick *= exp(-4.0 * delta)
	_climb = lerpf(_climb, climb, 1.0 - exp(-1.5 * delta))
	_wall = lerpf(_wall, wall, 1.0 - exp(-3.0 * delta))
	for r in _rings:
		r.t += delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return r.t < 1.6)
	for i in range(_puffs.size() - 1, -1, -1):
		var m: Dictionary = _puffs[i]
		m.t += delta
		m.p += m.v * delta
		m.r += delta * 12.0
		if m.t > m.life:
			_puffs.remove_at(i)
	if _open >= 0.0:
		var was := _open
		_open += delta
		if was < 3.0 and _open >= 3.0:
			Music.resolve_chord()
		if was < 6.0 and _open >= 6.0:
			Music.choir_swell()
		if _open >= OPEN_TIME and not _done:
			_done = true
			opened.emit()
	var vp := get_viewport_rect().size
	_mat.set_shader_parameter("aspect", vp.x / vp.y)
	_mat.set_shader_parameter("travel", _climb * TRAVEL + _t * 0.02 + (_open * 0.12 if _open > 0.0 else 0.0))
	_mat.set_shader_parameter("open", smoothstep(0.0, 4.0, _open) if _open >= 0.0 else 0.0)
	_mat.set_shader_parameter("time", _t)
	var a := clampf(shown, 0.0, 1.0)
	_sky.modulate.a = a
	_root.modulate.a = a
	_root.queue_redraw()


func _unit() -> float:
	return get_viewport_rect().size.y / 720.0


func _breath() -> float:
	var beats := Music._heard_time() / maxf(0.2, Music._s16() * 4.0)
	return sin(TAU * beats / BREATH)


## The wind's line, at screen x: the light floats on it, the notes come along it.
func _wind(x: float) -> float:
	var vp := get_viewport_rect().size
	var u := _unit()
	var wx := (x + _climb * TRAVEL * vp.y) / u
	return vp.y * LIGHT_AT.y + 26.0 * u * sin(wx * 0.006 - _t * 0.5) + 10.0 * u * sin(wx * 0.017 + _t * 0.3)


func _light_pos() -> Vector2:
	var vp := get_viewport_rect().size
	var x := vp.x * LIGHT_AT.x
	var p := Vector2(x, _wind(x) + _breath() * 10.0 * _unit())
	if _open > 3.5:
		# carried up by the wind, out of the sky's top
		var k := smoothstep(3.5, 10.0, _open)
		p += Vector2(k * 0.25 * vp.x, -k * k * 0.75 * vp.y)
	return p


## Where this barrier's wall of cloud stands: far off at first, nearer as its phrase is played.
func _wall_x() -> float:
	var vp := get_viewport_rect().size
	return lerpf(vp.x * 1.08, vp.x * 0.62, smoothstep(0.0, 1.0, _wall))


func _draw_view() -> void:
	var vp := get_viewport_rect().size
	var u := _unit()
	if _open < 0.0:
		_draw_wall(vp, u)
	for m in _puffs:
		var k: float = m.t / m.life
		for j in 3:
			_root.draw_circle(m.p, m.r * u * (1.3 - 0.2 * j), Color(0.97, 0.98, 1.0, (0.06 + 0.05 * j) * (1.0 - k)))
	# the wind, faint, ahead of the light
	if _open < 0.0:
		var pts := PackedVector2Array()
		var lx := vp.x * LIGHT_AT.x
		for i in 41:
			var x := lerpf(lx, vp.x, i / 40.0)
			pts.append(Vector2(x, _wind(x) + _breath() * 10.0 * u))
		_root.draw_polyline(pts, Color(1.0, 1.0, 1.0, 0.35), 2.0 * u, true)
		if notes.is_valid():
			_draw_notes(vp, u)
	for r in _rings:
		var k: float = r.t / 1.6
		match int(r.kind):
			0:
				_root.draw_arc(r.p, lerpf(8.0, 40.0, 1.0 - pow(1.0 - k, 3.0)) * u, 0.0, TAU, 40, Color(Palette.GOLD, 0.8 * (1.0 - k)), 2.0 * u, true)
			1:   # let go: a wide, soft ring opening into the sky
				_root.draw_arc(r.p, lerpf(14.0, 90.0, 1.0 - pow(1.0 - k, 2.0)) * u, 0.0, TAU, 56, Color(1.0, 1.0, 1.0, 0.7 * (1.0 - k)), 3.0 * u, true)
			2:   # grabbed: a small tight ring, shaking
				var sh := Vector2(sin(r.t * 60.0), cos(r.t * 50.0)) * 3.0 * (1.0 - k) * u
				_root.draw_arc(r.p + sh, lerpf(18.0, 10.0, k) * u, 0.0, TAU, 24, Color(0.25, 0.32, 0.45, 0.7 * (1.0 - k)), 2.0 * u, true)
	_draw_light(u)
	if _open >= 0.0:
		var w := smoothstep(OPEN_TIME - 2.5, OPEN_TIME, _open)
		if w > 0.0:
			_root.draw_rect(Rect2(Vector2.ZERO, vp), Color(1.0, 0.985, 0.95, w))


## The wall of cloud: a bank of soft puffs, uneven, each a few washes deep, thinning as its phrase is
## played and drifting a little.
func _draw_wall(vp: Vector2, u: float) -> void:
	var x := _wall_x()
	var thin := 1.0 - 0.55 * _wall
	var rng := RandomNumberGenerator.new()
	rng.seed = GameState.stage * 31
	for i in 34:
		var y := rng.randf() * vp.y * 1.1 - vp.y * 0.05
		var off := (rng.randf() - 0.3) * 120.0 * u
		var r := rng.randf_range(34.0, 96.0) * u
		var wob := 12.0 * u * sin(_t * (0.3 + rng.randf() * 0.4) + i)
		var c := Vector2(x + off + wob, y)
		for k in 3:
			_root.draw_circle(c, r * (1.3 - 0.2 * k), Color(0.97, 0.98, 1.0, (0.08 + 0.06 * k) * thin))
	# its shaded underside, a faint wash
	for i in 10:
		var y := (i + 0.5) / 10.0 * vp.y
		_root.draw_circle(Vector2(x - 40.0 * u, y), 60.0 * u, Color(0.7, 0.78, 0.88, 0.05 * thin))


## The notes on the wind: the ones to play as drops of light, the ones to let go as hollow rings with a
## soft halo, and the first few times "let it pass" beside them.
func _draw_notes(vp: Vector2, u: float) -> void:
	var lx := vp.x * LIGHT_AT.x
	var b := _breath() * 10.0 * u
	var hinted := false
	for n in notes.call():
		var ahead: float = n.ahead
		var near := 1.0 - clampf(ahead / 5.0, 0.0, 1.0)
		var a := smoothstep(0.0, 0.3, near) * (0.3 if n.state == 1 else 1.0)
		var x := lx + ahead * NOTE_PX * u
		if x > vp.x + 20.0:
			continue
		var p := Vector2(x, _wind(x) + b)
		var still: bool = n.get("still", false)
		if still:
			var r := (8.0 + 2.0 * sin(_t * 3.0 + ahead)) * u
			_root.draw_circle(p, r * 2.2, Color(1.0, 1.0, 1.0, 0.12 * a))
			_root.draw_arc(p, r, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.9 * a), 2.0 * u, true)
			if _hints > 0 and not hinted and ahead < 3.0 and ahead > 0.0 and n.state == 0:
				hinted = true
				var text := Loc.t("let_go")
				var size := int(18 * u)
				var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
				_root.draw_string(_font, p + Vector2(-w * 0.5, -22.0 * u), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.2, 0.28, 0.4, 0.85 * a))
			continue
		var col := Color(0.95, 0.97, 1.0).lerp(Palette.GOLD, smoothstep(0.55, 0.95, near))
		if n.len > 0.0:
			var x1: float = lx + (ahead + n.len) * NOTE_PX * u
			var from := lx if n.state == 2 else x
			var pts := PackedVector2Array()
			for k in 13:
				var xx := lerpf(from, x1, k / 12.0)
				pts.append(Vector2(xx, _wind(xx) + b))
			_root.draw_polyline(pts, Color(col, 0.55 * a), 7.0 * u, true)
			if n.state == 2:
				continue
		_root.draw_circle(p, 14.0 * u, Color(col, 0.2 * a))
		_root.draw_circle(p, 5.8 * u, Color(0.2, 0.28, 0.4, 0.5 * a))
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
