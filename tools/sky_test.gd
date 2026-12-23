extends Node
## Cielo's chapter in the game (chapter 8): jumps to a barrier of it and plays its phrases like a good
## player (every note on time, the long ones held, the ones to let go left alone; `-- grab` touches the
## first few of those, to see them come back), logging the walls, the sky opening and the way on into
## Noche. Stops once the dive into chapter 9 is over.
## godot --path . --write-movie x.avi --fixed-fps 30 res://tools/sky_test.tscn -- 78
## (the number: the barrier to start from, 71 by default)

const LIMIT := 900.0

var _main: Node
var _t := 0.0
var _from := 71
var _grab := 0
var _release := -1.0
var _pressed := {}
var _ended := false
var _done := false
var _flags := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			_from = int(a)
		if a == "grab":
			_grab = 3
	SaveSystem.enabled = false
	SaveSystem.lang = "es"
	GameState.new_game()
	_main = load("res://scenes/main.tscn").instantiate()
	add_child(_main)
	GameState.gate_broken.connect(func(n: int) -> void:
		_log("barrera %d rota · cielo %.2f" % [n, _main.sky.climb if _main.sky else -1.0]))
	get_tree().create_timer(0.5).timeout.connect(func() -> void: _main._on_dev("jump", _from))


func _log(s: String) -> void:
	print("[%6.1f s] %s" % [_t, s])


func _process(delta: float) -> void:
	_t += delta
	if _t > LIMIT:
		print("FALLA: se acabó el tiempo en la barrera %d" % GameState.stage)
		get_tree().quit(1)
		return
	if _main.sky and not _seen("sky"):
		_log("aparece el cielo")
	if _main._sky_end and not _ended:
		_ended = true
		_log("la 80 se suelta: se abre el cielo")
	if _ended and not _main._sky_end and not _done:
		_done = true
		_log("la luz: sale a la zona %d" % Zones.of(GameState.stage))
	if _done and not _main.droste.is_playing() and Zones.of(GameState.stage) == 9 and _t > 2.0:
		if not _seen("noche"):
			_log("en Noche, barrera %d" % GameState.stage)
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
		if n.get("still", false):
			if _grab <= 0:
				continue   # let it pass
			_grab -= 1
		var key := snappedf(pl._now() + n.ahead, 0.01)
		if _pressed.has(key):
			continue
		_pressed[key] = true
		_main._press()
		if n.len > 0.0:
			Input.action_press("tap")
			_release = _t + (n.len + 0.1) * pl._beat_len()
