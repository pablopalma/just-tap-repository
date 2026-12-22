class_name HomeView
extends Node2D
## Luz (chapter 12; docs/brief-juego-completo.md §6): the way home. A warm golden sky, and high in it a
## great light, the Father, growing nearer with every barrier. The line climbs up to it, the phrase's
## notes coming down it to the little light. Around the great light the journey comes back, one form
## for every barrier, drawn in gold as the barrier breaks: the rings of the beat, the stem's spiral, the
## star of the orchestra, the whale's sea, the three braided branches, the tide, the mesh, the Mother's
## mended cracks, the bird's spiral arms. Together they make one living mandala round the light: the
## colossus, the last barrier. Breaking it, the forms fold into the light, the little light flies up
## into it, and everything turns to light: `home`.
## The owner (main.gd) sets `climb` (0..1, the chapter) and `notes` (PhraseLine.upcoming) and calls
## tap(caught), form() on every barrier and go_home() on the last.

signal home

const LIGHT_AT := Vector2(0.5, 0.32)   # the Father, on the screen
const FORMS := 10                      # nine forms, then the colossus
const DRAW_TIME := 3.2                 # seconds a form takes to draw itself
const NOTE_PX := 34.0                  # screen px of line (at 720 high) per beat, for the notes
const HOME_TIME := 12.0                # the way into the light, to the white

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
var _formed: Array[float] = []      # seconds since each form began to draw, -1 not yet
var _kick := 0.0
var _rings: Array[Dictionary] = []  # {p, t}
var _home := -1.0                   # seconds into the way home, -1 before
var _done := false
var _shapes: Array = []             # each form: an Array of PackedVector2Array strokes, in units


func _ready() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = layer
	add_child(_canvas)
	_sky = ColorRect.new()
	_sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/dawn_sky.gdshader")   # the morning, gone on into gold
	_sky.material = _mat
	_canvas.add_child(_sky)
	_root = Node2D.new()
	_root.draw.connect(_draw_view)
	_canvas.add_child(_root)
	_climb = climb
	for i in FORMS:
		_formed.append(-1.0)
		_shapes.append(_shape(i))


## The forms already there (arriving mid-chapter: a save, a jump), whole at once.
func restore(count: int) -> void:
	for i in mini(count, FORMS):
		_formed[i] = DRAW_TIME


## A tap: the little light kicks; a note caught sends a ring up the line.
func tap(caught: bool) -> void:
	if _home >= 0.0:
		return
	_kick = maxf(_kick, 1.0 if caught else 0.4)
	if caught:
		_rings.append({"p": _light_pos(), "t": 0.0})


## A barrier broken: its form comes back round the great light.
func form() -> void:
	for i in FORMS:
		if _formed[i] < 0.0:
			_formed[i] = 0.0
			Music.choir_swell()
			return


## The last barrier: home.
func go_home() -> void:
	if _home >= 0.0:
		return
	for i in FORMS:
		if _formed[i] < 0.0:
			_formed[i] = 0.0
	_home = 0.0
	Music.choir_swell()


func _process(delta: float) -> void:
	_t += delta
	_kick *= exp(-4.0 * delta)
	_climb = lerpf(_climb, climb, 1.0 - exp(-2.0 * delta))
	for i in FORMS:
		if _formed[i] >= 0.0:
			_formed[i] += delta
	for r in _rings:
		r.t += delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return r.t < 1.4)
	if _home >= 0.0:
		var was := _home
		_home += delta
		if was < 4.0 and _home >= 4.0:
			Music.resolve_chord()
		if was < 7.5 and _home >= 7.5:
			Music.choir_swell()
		if _home >= HOME_TIME and not _done:
			_done = true
			home.emit()
	var vp := get_viewport_rect().size
	var near := _near()
	_mat.set_shader_parameter("dawn", 1.05 + 0.35 * near + (0.6 * smoothstep(5.0, HOME_TIME, _home) if _home >= 0.0 else 0.0))
	_mat.set_shader_parameter("sun", LIGHT_AT)
	_mat.set_shader_parameter("sun_r", 0.0)   # the light itself is drawn over it
	_mat.set_shader_parameter("aspect", vp.x / vp.y)
	_mat.set_shader_parameter("drift", _t * 0.03)
	_mat.set_shader_parameter("horizon", 1.4)   # no ground: only sky, all the way down
	var a := clampf(shown, 0.0, 1.0)
	_sky.modulate.a = a
	_root.modulate.a = a
	_root.queue_redraw()


## How near the great light has come (0..1).
func _near() -> float:
	return clampf(_climb, 0.0, 1.0)


func _unit() -> float:
	var vp := get_viewport_rect().size
	return minf(vp.y, vp.x * 0.75) / 720.0


func _centre() -> Vector2:
	return get_viewport_rect().size * LIGHT_AT


## The line, from below the screen (s 0) up to the edge of the forms round the light (s 1), swaying.
func _line(s: float) -> Vector2:
	var vp := get_viewport_rect().size
	var c := _centre()
	var top := c.y + 120.0 * _unit()
	var y := lerpf(vp.y * 1.05, top, s)
	var x := c.x + vp.x * 0.13 * sin(s * 7.0 + 0.6) * (1.0 - s) + vp.x * 0.05 * sin(s * 15.0) * (1.0 - s)
	return Vector2(x, y)


func _light_s() -> float:
	return lerpf(0.06, 0.97, _near())


func _light_pos() -> Vector2:
	var p := _line(_light_s())
	if _home > 0.0:
		var k := smoothstep(1.5, 7.0, _home)
		p = p.lerp(_centre(), k)
	return p


func _line_len() -> float:
	var n := 0.0
	var prev := _line(0.0)
	for i in range(1, 41):
		var q := _line(i / 40.0)
		n += prev.distance_to(q)
		prev = q
	return n


func _draw_view() -> void:
	var u := _unit()
	var c := _centre()
	var gold := Palette.GOLD
	var near := _near()
	var fold := smoothstep(2.0, 7.0, _home) if _home >= 0.0 else 0.0
	# the great light: its glow grows as it nears, and swallows everything at the end
	var glow := (1.0 + 1.2 * near + 6.0 * smoothstep(5.0, HOME_TIME, maxf(_home, 0.0))) * u
	for i in 10:
		var k := i / 9.0
		_root.draw_circle(c, lerpf(260.0, 30.0, k) * glow, Color(1.0, 0.95, 0.8, 0.05 + 0.05 * k))
	# the forms round it, each drawing itself, turning slowly; at the end they fold into it
	for i in FORMS:
		var f := _formed[i]
		if f < 0.0:
			continue
		var reveal := clampf(f / DRAW_TIME, 0.0, 1.0)
		var turn := _t * (0.05 + 0.02 * i) * (1.0 if i % 2 == 0 else -1.0)
		var scale := u * (1.0 - fold * 0.97)
		var colossus := 1.0 if i == FORMS - 1 else 0.0
		var pulse := 0.5 + 0.5 * sin(_t * 2.0 + i)
		var a := (0.55 + 0.25 * pulse) * (1.0 - smoothstep(0.7, 1.0, fold))
		var col := gold.lerp(Color(1.0, 0.96, 0.85), 0.35 * pulse)
		for stroke: PackedVector2Array in _shapes[i]:
			var n := int(ceil(stroke.size() * reveal))
			if n < 2:
				continue
			var pts := PackedVector2Array()
			for k in n:
				pts.append(c + stroke[k].rotated(turn) * scale)
			_root.draw_polyline(pts, Color(col, a * 0.35), (5.0 + 3.0 * colossus) * u, true)
			_root.draw_polyline(pts, Color(col, a), (1.8 + 1.0 * colossus) * u, true)
	# the line up to it, and the notes coming down it
	if fold < 1.0:
		var pts := PackedVector2Array()
		var ls := _light_s()
		for i in 61:
			pts.append(_line(i / 60.0))
		_root.draw_polyline(pts, Color(Palette.INK, 0.35 * (1.0 - fold)), 3.0 * u, true)
		var lit := PackedVector2Array()
		for i in 41:
			lit.append(_line(ls * i / 40.0))
		_root.draw_polyline(lit, Color(gold.darkened(0.1), 0.85 * (1.0 - fold)), 4.0 * u, true)
		if notes.is_valid() and _home < 0.0:
			_draw_notes(u)
	for r in _rings:
		var k: float = r.t / 1.4
		_root.draw_arc(r.p, lerpf(8.0, 44.0, 1.0 - pow(1.0 - k, 3.0)) * u, 0.0, TAU, 40, Color(gold, 0.8 * (1.0 - k)), 2.0 * u, true)
	# the great light's heart
	var beat := pow(1.0 - minf(1.0, fposmod(Music.heard_phase() + 0.06, 1.0) / 0.3), 2.0)
	_root.draw_circle(c, (22.0 + 10.0 * near + 3.0 * beat) * u, Color(1.0, 0.98, 0.92))
	# the little light
	var lp := _light_pos()
	var s := (1.0 + 0.3 * _kick) * u
	for i in 6:
		var k := i / 5.0
		_root.draw_circle(lp, lerpf(46.0, 9.0, k) * s, Color(gold.lightened(0.3), 0.07 * (0.5 + k)))
	_root.draw_circle(lp, 7.5 * s, Color(1.0, 0.98, 0.9))
	_root.draw_circle(lp, 3.6 * s, gold.darkened(0.15))
	# into the light: everything white
	if _home >= 0.0:
		var w := smoothstep(HOME_TIME - 4.0, HOME_TIME, _home)
		if w > 0.0:
			_root.draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(1.0, 0.985, 0.95, w))


## The phrase's notes, a beat apart along the line ahead of the little light.
func _draw_notes(u: float) -> void:
	var len := _line_len()
	var ls := _light_s()
	for n in notes.call():
		var ahead: float = n.ahead
		var near := 1.0 - clampf(ahead / 5.0, 0.0, 1.0)
		var a := smoothstep(0.0, 0.3, near) * (0.3 if n.state == 1 else 1.0)
		var col := Color(1.0, 0.97, 0.88).lerp(Palette.GOLD.darkened(0.1), smoothstep(0.5, 0.95, near))
		var s := ls + ahead * NOTE_PX * u / len
		if s > 1.0:
			continue
		var p := _line(maxf(s, 0.0))
		if n.len > 0.0:
			var to := minf(1.0, ls + (ahead + n.len) * NOTE_PX * u / len)
			var pts := PackedVector2Array()
			for k in 13:
				pts.append(_line(lerpf(maxf(s, ls) if n.state == 2 else s, to, k / 12.0)))
			_root.draw_polyline(pts, Color(col, 0.5 * a), 7.0 * u, true)
			if n.state == 2:
				continue
		_root.draw_circle(p, 13.0 * u, Color(col, 0.2 * a))
		_root.draw_circle(p, 5.5 * u, Color(Palette.INK, 0.35 * a))
		_root.draw_circle(p, 4.5 * u, Color(col, 0.95 * a))


# --- The forms of the journey, in units (720 px high) round the great light ---------------

## Form i: its strokes. They nest outwards, each a ring of its own, so together they are one mandala.
func _shape(i: int) -> Array:
	var r := 40.0 + i * 14.0
	match i:
		0:   # the rings of the beat
			return _beads(r, 8, 9.0)
		1:   # the stem's spiral
			return [_spiral(r - 30.0, r + 10.0, 2.2)]
		2:   # the star of the orchestra: seven points
			return [_star(r, 7, 3)]
		3:   # the whale's sea: a wave round
			return [_wave(r, 9, 7.0, 0.0)]
		4:   # three braided branches
			return [_wave(r, 6, 6.0, 0.0), _wave(r, 6, 6.0, TAU / 3.0), _wave(r, 6, 6.0, TAU * 2.0 / 3.0)]
		5:   # the tide: rings breathing
			return [_wave(r - 5.0, 14, 2.5, 0.0), _wave(r + 5.0, 14, 2.5, 1.5)]
		6:   # the mesh: spokes and a ring
			return _mesh(r)
		7:   # the Mother's mended cracks: a broken ring, mended
			return [_cracked(r)]
		8:   # the bird's spiral arms
			return _arms(r)
		_:   # the colossus: a flower of life round all of it
			return _flower(r + 10.0)


func _circle(r: float, n := 72) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in n + 1:
		pts.append(Vector2.from_angle(TAU * k / n) * r)
	return pts


func _beads(r: float, count: int, size: float) -> Array:
	var out: Array = []
	for k in count:
		var c := Vector2.from_angle(TAU * k / count) * r
		var pts := PackedVector2Array()
		for j in 25:
			pts.append(c + Vector2.from_angle(TAU * j / 24.0) * size)
		out.append(pts)
	return out


func _spiral(r0: float, r1: float, turns: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 161:
		var t := k / 160.0
		pts.append(Vector2.from_angle(t * turns * TAU) * lerpf(r0, r1, t))
	return pts


func _star(r: float, points: int, step: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in points + 1:
		var a := TAU * (k * step % points) / points - PI / 2.0
		pts.append(Vector2.from_angle(a) * r)
	# each edge in a few pieces, so it draws itself smoothly
	var out := PackedVector2Array()
	for k in pts.size() - 1:
		for j in 8:
			out.append(pts[k].lerp(pts[k + 1], j / 8.0))
	out.append(pts[pts.size() - 1])
	return out


func _wave(r: float, waves: int, amp: float, phase: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 145:
		var a := TAU * k / 144.0
		pts.append(Vector2.from_angle(a) * (r + amp * sin(a * waves + phase)))
	return pts


func _mesh(r: float) -> Array:
	var out: Array = [_circle(r), _circle(r - 12.0)]
	for k in 16:
		var d := Vector2.from_angle(TAU * k / 16.0)
		out.append(PackedVector2Array([d * (r - 20.0), d * (r + 8.0)]))
	return out


func _cracked(r: float) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var pts := PackedVector2Array()
	for k in 49:
		var a := TAU * k / 48.0
		pts.append(Vector2.from_angle(a) * (r + (rng.randf() - 0.5) * 10.0 if k < 48 else r))
	pts[48] = pts[0]
	return pts


func _arms(r: float) -> Array:
	var out: Array = []
	for k in 4:
		var pts := PackedVector2Array()
		for j in 41:
			var t := j / 40.0
			pts.append(Vector2.from_angle(TAU * k / 4.0 + t * 1.6) * lerpf(r - 22.0, r + 14.0, t))
		out.append(pts)
	return out


func _flower(r: float) -> Array:
	var out: Array = [_circle(r + 26.0, 96)]
	for k in 12:
		var c := Vector2.from_angle(TAU * k / 12.0) * r
		out.append(_shift(_circle(26.0, 40), c))
	return out


func _shift(pts: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + by)
	return out
