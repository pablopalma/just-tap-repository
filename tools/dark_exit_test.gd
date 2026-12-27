extends Node
## Flor in the full game (chapter 5): jumps to a barrier and plays like a good player (every note on
## time, the long ones held; `miss` skips the first few), logging the dark, the now, the whale, the shoot
## out of the dark (46–50) and the way on into Fruto. Run it with `fullgame`, or the demo ends at 45.
## godot --path . --write-movie x.avi --fixed-fps 30 res://tools/dark_exit_test.tscn -- fullgame 41
## (the number: the barrier to start from, 41 by default; `edge`: break it at once, to see it end;
## 40 with `edge`: the way into the dark)

const LIMIT := 260.0

var _main: Node
var _t := 0.0
var _from := 41
var _miss := 0
var _release := -1.0
var _pressed := {}
var _flags := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			_from = int(a)
		if a == "miss":
			_miss = 3
	SaveSystem.enabled = false
	SaveSystem.lang = "es"
	GameState.new_game()
	_main = load("res://scenes/main.tscn").instantiate()
	add_child(_main)
	GameState.gate_broken.connect(func(n: int) -> void:
		_log("barrera %d rota" % n))
	get_tree().create_timer(0.5).timeout.connect(func() -> void: _main._on_dev("edge" if "edge" in OS.get_cmdline_user_args() else "jump", _from))


func _log(s: String) -> void:
	print("[%6.1f s] %s" % [_t, s])


func _process(delta: float) -> void:
	_t += delta
	if _t > LIMIT:
		print("FALLA: se acabó el tiempo en la barrera %d" % GameState.stage)
		get_tree().quit(1)
		return
	if _main._story:
		for c in _main.subtitle.get_parent().get_children():
			if c.has_method("_tell") and not c._telling and not _seen("story"):
				_log("la historia")
				get_tree().create_timer(2.0).timeout.connect(c._tell)
			if c.has_method("_offer_continue") and c._continue and c._continue.is_visible_in_tree():
				c._continue.pressed.emit()
	if _main._dark and not _seen("dark"):
		_log("la oscuridad")
	if _main._now and not _seen("now"):
		_log("el ahora")
	if _main._settling and not _seen("settle"):
		_log("la oscuridad se ordena")
	if _main.whale.active and not _seen("whale"):
		_log("la ballena")
	if _main.braid and not _seen("shoot"):
		_log("el brote (brote %s, oscuro %s, música %s)" % [_main.braid.shoot, _main._dark, Music.track])
	if _main._braid_end and not _seen("end"):
		_log("la 50 se rompe: nace la tercera")
	if _main.braid and not _main.braid.shoot and not _seen("fruto"):
		_log("en Fruto, barrera %d, tres ramas" % GameState.stage)
		get_tree().create_timer(4.0).timeout.connect(func() -> void:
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
		if _miss > 0:
			_miss -= 1
			continue
		_main._press()
		if n.len > 0.0:
			Input.action_press("tap")
			_release = _t + (n.len + 0.1) * pl._beat_len()
