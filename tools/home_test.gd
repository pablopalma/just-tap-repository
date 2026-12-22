extends Node
## Luz's chapter in the game (chapter 12): jumps to a barrier of it and plays its phrases like a good
## player (every note on time, the long ones held), logging the forms coming back round the great
## light, the way home, and the ending after it: the Father's words, the city, the letter.
## godot --path . --write-movie x.avi --fixed-fps 30 res://tools/home_test.tscn -- 118
## (the number: the barrier to start from, 111 by default)

const LIMIT := 900.0

var _main: Node
var _t := 0.0
var _from := 111
var _release := -1.0
var _pressed := {}
var _ended := false
var _done := false
var _flags := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			_from = int(a)
	SaveSystem.enabled = false
	SaveSystem.lang = "es"
	GameState.new_game()
	_main = load("res://scenes/main.tscn").instantiate()
	add_child(_main)
	GameState.gate_broken.connect(func(n: int) -> void:
		_log("barrera %d rota · subida %.2f" % [n, _main.home.climb if _main.home else -1.0]))
	get_tree().create_timer(0.5).timeout.connect(func() -> void: _main._on_dev("jump", _from))


func _log(s: String) -> void:
	print("[%6.1f s] %s" % [_t, s])


func _process(delta: float) -> void:
	_t += delta
	if _t > LIMIT:
		print("FALLA: se acabó el tiempo en la barrera %d" % GameState.stage)
		get_tree().quit(1)
		return
	if _main.home and not _seen("home"):
		_log("aparece el camino a casa")
	if _main._home_end and not _ended:
		_ended = true
		_log("la 120: la luz vuelve a casa")
	if _ended and not _main._home_end and not _done:
		_done = true
		_log("en la luz: sigue el final")
	if _main._grand and not _seen("grand"):
		_log("todo lo construido (\"Creaste todo esto\")")
	if _main._letter_shown and not _seen("letter"):
		_log("la carta")
		get_tree().create_timer(3.0).timeout.connect(func() -> void:
			print("OK")
			get_tree().quit(0))
	_play()


func _seen(k: String) -> bool:
	if _flags.has(k):
		return true
	_flags[k] = true
	return false


## Taps each note as it lands (as heard), holding the long ones for their length.
func _play() -> void:
	if _release >= 0.0 and _t >= _release:
		Input.action_release("tap")
		_release = -1.0
	var pl: PhraseLine = _main.phrase_line
	if pl == null or not pl.active:
		return
	for n in pl.upcoming():
		if n.state != 0 or n.ahead > 0.02 or n.ahead < -0.15:
			continue
		var key := snappedf(pl._now() + n.ahead, 0.01)
		if _pressed.has(key):
			continue
		_pressed[key] = true
		_main._press()
		if n.len > 0.0:
			Input.action_press("tap")
			_release = _t + (n.len + 0.1) * pl._beat_len()
