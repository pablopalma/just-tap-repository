extends Node
## One clean shot of the game for a trailer: jumps to a barrier and plays it like a good player, with no
## HUD, titles, subtitles, voice or bars, and stops after some seconds. tools/trailer_v7.py cuts them.
## godot --path . --write-movie x.avi --fixed-fps 30 --resolution 1920x1080 res://tools/trailer_shot.tscn -- 70 26 [edge]
## (barrier, seconds; `edge` breaks the barrier at once, for the chapters' ends)

var _main: Node
var _t := 0.0
var _args: Array[int] = []
var _release := -1.0
var _pressed := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			_args.append(int(a))
	var edge := "edge" in OS.get_cmdline_user_args()
	SaveSystem.enabled = false
	SaveSystem.lang = "es"
	GameState.new_game()
	for n in VoiceLines.ON_REACH:
		GameState.cinemas[n] = true   # no story cinematic stops the shot
	GameState.cinemas["story1"] = true
	Narrator.auto = false
	_main = load("res://scenes/main.tscn").instantiate()
	add_child(_main)
	get_tree().create_timer(0.5).timeout.connect(func() -> void: _main._on_dev("edge" if edge else "jump", _args[0]))


func _process(delta: float) -> void:
	_t += delta
	if _t > _args[1]:
		get_tree().quit()
		return
	for c in [_main.hud, _main.zone_title, _main.cinema, _main.subtitle, _main.intro]:
		if is_instance_valid(c):
			c.visible = false
	if _main.sky:
		_main.sky._hints = 0
	if _main.monument:
		_main.monument._subs.visible = false
	if _release >= 0.0 and _t >= _release:
		Input.action_release("tap")
		_release = -1.0
	var pl: PhraseLine = _main.phrase_line
	if pl == null or not pl.active:
		return
	for n in pl.upcoming():
		if n.state != 0 or n.ahead > 0.02 or n.ahead < -0.15 or n.get("still", false):
			continue
		var key := snappedf(pl._now() + n.ahead, 0.01)
		if _pressed.has(key):
			continue
		_pressed[key] = true
		_main._press()
		if n.len > 0.0:
			Input.action_press("tap")
			_release = _t + (n.len + 0.1) * pl._beat_len()
