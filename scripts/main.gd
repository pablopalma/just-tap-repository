extends Node2D
## Builds the layers, routes taps to GameState and drives the camera through events (§11, §13).
## Input is never blocked: the player can keep tapping during every cinematic.

enum Mode { INTRO, PLAY, EVENT, FINAL }

const EVENT_TIME := 6.0
const FINAL_DELAY := 6.4
const END_DELAY := 5.0
## The bird also shows up on its own every few minutes of play.
const BIRD_EVERY := Vector2(150.0, 240.0)

var path := PathData.new()
var mode := Mode.INTRO

# Untyped on purpose: they carry scripts attached at runtime.
var washes
var path_view
var gates
var tip
var figure
## In the demo's dark, cymatics in paint instead of the sacred geometry (scripts/world/cymatics_figure.gd).
var cymatics: CymaticsFigure
## The watercolour the light leaves on the line as it climbs (scripts/world/paint_trail.gd).
var paint_trail: PaintTrail
var shapes
var star
var forks
var fx
var spark
## Between zones: the Droste dive into the tip (scripts/world/droste.gd).
var droste
var _droste_zone := 0
## The voice has stopped the game to tell a story (scripts/ui/story.gd).
var _story := false
## The starry night (scripts/world/night.gd): zone NIGHT_ZONE, just before the dark.
var night
const NIGHT_ZONE := 4
## Beings asleep along the way that wake when their barriers break (scripts/world/creature.gd).
var creatures: Array = []
var camera
var hud
var tree_panel
## Prototype: the tree beside the line instead of the panel (BuildFlags.TREE_INLINE, F1 switches it).
var inline_tree
var tree_inline := BuildFlags.TREE_INLINE
var zone_title: Screens.ZoneTitle
var end_screen: Screens.EndScreen
var intro: Screens.Intro
var subtitle: Screens.Subtitle
var cinema: Screens.Cinema
## Story cinematics (§22.1). A director (the trailer) turns them off.
var cinematics_enabled := true
const CINE_DELAY := 0.6
const CINE_TAIL := 2.6
const CINE_MAX := 16.0
var _cine := false
## Panoramas (a few seconds of pulled-back camera over the city being built).
const PANO_TIME := 6.0
## How far a panorama pulls back, against the normal zoom: far enough that the distant landscape and the
## tower line up (the landscape's parallax factor), so each structure stands beside its own zone.
const PANO_ZOOM := 0.13
var _pano := 0.0
var _cine_t := 0.0
var _cine_tail := -1.0
var _cine_gate := 0
var _cine_beat := 0.0
## The demo's "now" cinematic (the end of the dark): the tip breaks the last barriers on its own, on
## the beat, in one continuous run, while the voice talks about this moment.
var _now := false
var _now_t := 0.0
var _now_beat := 0.0
var _now_note := 0
## Holding the button (or space) down taps on its own, once every half beat, after HOLD_DELAY:
## gentler than tapping, but the arm rests (JUST_TAP_GODOT.md §1, "tocar con la música").
const HOLD_DELAY := 0.4
var _holding := false
var _hold_t := 0.0
var _hold_half := 0
## The lesson: from barrier LESSON_FROM to LESSON_TO the beat is taught so nobody has to guess it.
## The voice says it, the hint says it, the beat is heard (Music.pulse_on: zone 1 has no rhythm of
## its own) and the tip's beat ring is drawn bold. It ends with a run of LESSON_RUN, or after
## LESSON_TO; then the beat is still heard while a run lasts in a zone with no rhythmic layer.
const LESSON_FROM := 2
const LESSON_TO := 4
const LESSON_RUN := 4
## Holding is offered once, from this barrier, if it has not been tried.
const HOLD_LESSON_FROM := 12
var lesson := false
var _lesson_done := false
## A new player's warm-up before the climb (scripts/world/warmup.gd): while it is on, taps go to it.
var warmup: Warmup
## Before it, on a first run, the prologue (scripts/ui/prologue.gd): taps go to it while it lasts.
var prologue: Prologue
## Every barrier a musical phrase (BuildFlags.PHRASES).
var phrase_line: PhraseLine
## The black hole's chapter (Estrella): its view covers the world while its barriers are played, the
## hole drawing nearer with each one; breaking the last, the fall (scripts/world/spacetime_view.gd).
const HOLE_ZONE := 10
const HOLE_LAYER := 3       # over the world, under the colour waves, the dive and the HUD
const HOLE_FADE := 2.5
const SPIRAL_FROM := 7      # the chapter's 7th barrier on is the orbit, down the spiral well
var hole: SpacetimeView
## The monument's chapter (Noche): the stone Mother covers the world while its barriers are played, the
## light climbing her with each one; breaking the last, she breaks, comes back together standing and
## speaks to the light (scripts/world/monument_view.gd). In a SubViewport of its own: it has its camera.
const MONUMENT_ZONE := 9
var monument: MonumentView
var _monument_host: CanvasLayer
var _monument_box: SubViewportContainer
var _monument_end := false
## Tallo's last three barriers: the loop, a ring the light goes round, one lap a phrase; broken, another
## closes; the third opens into petals (scripts/world/loop_view.gd).
const LOOP_ZONE := 3
const LOOP_FROM := 28
var loop: LoopView
var _loop_end := false
## Fruto's chapter: the braid, three branches growing at once with the notes among them; breaking the
## last, they weave a flower and the light ripens in it (scripts/world/braid_view.gd).
const BRAID_ZONE := 6
## Where it is born: Flor's second half, out of the dark. One shoot that splits in two (its `shoot`).
const SHOOT_ZONE := 5
const SHOOT_LAYER := 7       # over the darkness it comes out of, under the HUD
const HUD_PALE := 4.6        # the HUD's ink times this is paper: read on a dark view
var braid: BraidView
## The dark is over (its last barrier broke): the chaos settles and the whale wakes and leaves.
var _settling := false
var _braid_end := false
## Bosque's chapter: the tide, the waves breathing, growing and calming; breaking the last, the tide
## goes out and shows the giant turtle buried in the sand (scripts/world/tide_view.gd).
const TIDE_ZONE := 7
var tide: TideView
var _tide_end := false
## Cielo's chapter: letting go, in a sky of clouds; its last barrier falls only if you do not touch it
## (scripts/world/sky_view.gd, PhraseLine's notes to let go).
const SKY_ZONE := 8
var sky: SkyView
var _sky_end := false
## Alba's chapter: the jumps up into the dawn, one stone for every note caught, the sun coming up with
## the barriers; breaking the last, the sunrise (scripts/world/dawn_view.gd).
const DAWN_ZONE := 11
var dawn: DawnView
var _dawn_end := false
## Luz's chapter: the way home, up to the great light, the forms of the journey coming back round it;
## breaking the last, the little light goes into it (scripts/world/home_view.gd).
const HOME_ZONE := 12
var home: HomeView
var _home_end := false
var _hole_fall := false
var _hole_colour := -1      # the colour that comes back at the chapter's end waits for the white
const NOW_START := 1.6  # seconds of bars and silence before the first hit
var depth: DepthBackground
var bird: GiantBird
var landscape: Landscape
var colour_wave: ColourWave
var darkness: Darkness
## The demo's dark stretch (BuildFlags.DARK_FROM..DEMO_LAST): chaos behind, the tower crumbling,
## and at its end the whale.
var chaos: Chaos
var crumble
var whale: CelestialWhale
var _dark := false
var flash: ColorRect
## Only in debug builds (editor, debug exports).
var dev_menu: DevMenu

var _event_t := 0.0
var _event_center := Vector2.ZERO
var _event_zoom := 1.0
var _final_pending := -1.0
var _final_t := 0.0
var _end_shown := false
var _letter_shown := false
## The ending's grand reveal has started ("You made all of this").
var _grand := false
var _grand_t := 0.0
var _grand_wait := false
## The demo ended at its last barrier (BuildFlags.DEMO): its own ending runs instead of the game's.
var _demo_end := false
## Give up waiting for the voice after this long in the ending.
const LETTER_MAX_WAIT := 60.0
var _bird_wait := 0.0
var _flash_tween: Tween


func _ready() -> void:
	Pad.setup()
	_build()
	GameState.hit.connect(_on_hit)
	GameState.gate_broken.connect(_on_gate_broken)
	GameState.zone_completed.connect(_on_zone_completed)
	GameState.chapter_unlocked.connect(_on_chapter_unlocked)
	GameState.game_finished.connect(_on_finished)
	GameState.demo_finished.connect(_on_demo_finished)
	GameState.reborn.connect(_on_reborn)
	camera.target_pos = Vector2(0, PathData.START_Y - 260)
	camera.target_zoom = _base_zoom()
	camera.snap()
	_bird_wait = randf_range(BIRD_EVERY.x, BIRD_EVERY.y)
	# The title theme plays on the menu, until the first tap (a director keeps its own score).
	if not Music.locked:
		Music.play_theme()


func _build() -> void:
	var paper_layer := CanvasLayer.new()
	paper_layer.layer = -10
	add_child(paper_layer)
	var paper := ColorRect.new()
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/paper.gdshader")
	paper.material = mat
	paper_layer.add_child(paper)

	depth = DepthBackground.new()
	add_child(depth)
	landscape = Landscape.new()
	add_child(landscape)
	colour_wave = ColourWave.new()
	add_child(colour_wave)
	darkness = Darkness.new()
	add_child(darkness)
	bird = GiantBird.new()
	add_child(bird)
	chaos = Chaos.new()
	add_child(chaos)
	chaos.settled.connect(_on_chaos_settled)
	whale = CelestialWhale.new()
	add_child(whale)
	whale.passing.connect(_on_whale_passing)
	whale.gone.connect(_on_whale_gone)
	bird.passed_close.connect(_on_bird_close)

	var font := UIStyle.font()
	washes = _node("Washes", "res://scripts/world/washes.gd")
	shapes = _node("MusicShapes", "res://scripts/world/music_shapes.gd")
	figure = _node("BarrierFigure", "res://scripts/world/barrier_figure.gd")
	figure.path = path
	cymatics = _node("Cymatics", "res://scripts/world/cymatics_figure.gd")
	cymatics.path = path
	paint_trail = _node("PaintTrail", "res://scripts/world/paint_trail.gd")
	paint_trail.path = path
	path_view = _node("Path", "res://scripts/world/path_view.gd")
	path_view.setup(path)
	gates = _node("Gates", "res://scripts/world/gates.gd")
	gates.path = path
	gates.font = font
	forks = _node("Forks", "res://scripts/world/forks.gd")
	forks.path = path
	forks.font = font
	forks.split_burst.connect(_on_split_burst)
	forks.join_burst.connect(_on_join_burst)
	star = _node("Star", "res://scripts/world/star_circuit.gd")
	star.path = path
	star.burst.connect(_on_star_burst)
	tip = _node("Tip", "res://scripts/world/tip.gd")
	tip.path = path
	paint_trail.tip = tip
	fx = _node("FX", "res://scripts/world/fx.gd")
	fx.font = UIStyle.italic()
	tip.font = fx.font
	spark = _node("Spark", "res://scripts/world/spark.gd")
	if BuildFlags.PHRASES:
		phrase_line = _node("PhraseLine", "res://scripts/world/phrase_line.gd")
		phrase_line.path = path
		phrase_line.tip = tip
		phrase_line.z_index = 4
		phrase_line.phrase_done.connect(_on_phrase_done)
		phrase_line.released.connect(func() -> void:
			if sky:
				sky.release())
		phrase_line.grabbed.connect(func() -> void:
			if sky:
				sky.grab())
		phrase_line.lesson_done.connect(func() -> void:
			if warmup:
				warmup.lesson_done(phrase_line._hits >= phrase_line._need))
		phrase_line.note_played.connect(func(deg: int) -> void:
			cymatics.note(deg)
			paint_trail.bloom()
			if hole:
				hole.tap(true)
			if monument:
				monument.tap(true)
			if loop:
				loop.tap(true)
			if braid:
				braid.tap(true)
			if tide:
				tide.tap(true)
			if sky:
				sky.tap(true)
			if dawn:
				dawn.jump()
			if home:
				home.tap(true))
	spark.tip = tip
	spark.visible = false
	spark.landed.connect(_on_spark_landed)
	droste = load("res://scripts/world/droste.gd").new()
	add_child(droste)
	droste.turned.connect(_on_droste_turned)
	droste.done.connect(_on_droste_done)
	night = load("res://scripts/world/night.gd").new()
	night.path = path
	night.first = (NIGHT_ZONE - 1) * 10 + 1
	night.last = NIGHT_ZONE * 10
	add_child(night)
	# What you connect gives life: a firefly in the first zone, a deer of stars in the night (the
	# whale, in the dark, is the third).
	creatures = [
		_creature("firefly", [3, 5, 7, 9], Vector2(0.8, 0.3), 0.1),
		_creature("deer", [31, 33, 35, 37, 39], Vector2(0.24, 0.32), 0.19),
	]
	creatures[1].inverted = true  # it lives in the night, under the world's negative
	crumble = _node("Crumble", "res://scripts/world/crumble.gd")
	crumble.path = path
	crumble.quaked.connect(_on_quake)
	inline_tree = _node("InlineTree", "res://scripts/world/inline_tree.gd")
	inline_tree.tip = tip
	inline_tree.path = path
	inline_tree.fx = fx
	inline_tree.font = font

	camera = Camera2D.new()
	camera.set_script(load("res://scripts/world/camera.gd"))
	add_child(camera)
	camera.make_current()
	spark.camera = camera
	inline_tree.camera = camera

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = UIStyle.theme()
	ui_layer.add_child(ui)

	flash = ColorRect.new()
	flash.color = Color(1.0, 0.985, 0.95, 0.0)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(flash)

	hud = Control.new()
	hud.set_script(load("res://scripts/ui/hud.gd"))
	hud.modulate.a = 0.0
	ui.add_child(hud)
	var pad_focus := Control.new()
	pad_focus.set_script(load("res://scripts/ui/pad_focus.gd"))
	ui.add_child(pad_focus)
	zone_title = Screens.ZoneTitle.new()
	ui.add_child(zone_title)
	cinema = Screens.Cinema.new()
	ui.add_child(cinema)
	subtitle = Screens.Subtitle.new()
	ui.add_child(subtitle)
	Narrator.line_started.connect(_on_line)
	end_screen = Screens.EndScreen.new(BuildFlags.DEMO)
	end_screen.rebirth_pressed.connect(GameState.rebirth)
	end_screen.new_game_pressed.connect(_restart)
	ui.add_child(end_screen)
	tree_panel = Control.new()
	tree_panel.set_script(load("res://scripts/ui/tree_panel.gd"))
	ui.add_child(tree_panel)
	hud.tree_pressed.connect(tree_panel.open_panel)
	tree_panel.visibility_changed.connect(func() -> void: Telemetry.tree_visible(tree_panel.visible))
	_set_tree_inline(tree_inline)
	if OS.is_debug_build():
		dev_menu = DevMenu.new()
		dev_menu.action.connect(_on_dev)
		ui.add_child(dev_menu)
	intro = Screens.Intro.new(SaveSystem.had_progress)
	intro.continue_pressed.connect(_start)
	intro.new_game_pressed.connect(_new_game)
	ui.add_child(intro)


func _node(node_name: String, script_path: String) -> Node2D:
	var n := Node2D.new()
	n.name = node_name
	n.set_script(load(script_path))
	add_child(n)
	return n


## Every input, before the GUI: the prompts follow the device in use (a gamepad's, or the screen's).
func _input(e: InputEvent) -> void:
	Pad.note(e)


func _unhandled_input(e: InputEvent) -> void:
	var pressed := false
	if e is InputEventMouseButton:
		pressed = e.is_pressed() and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	elif e is InputEventScreenTouch:
		# The first finger arrives as an emulated mouse click; extra fingers count on their own.
		pressed = e.is_pressed() and (e as InputEventScreenTouch).index > 0
	elif dev_menu and e is InputEventKey and e.is_pressed() and (e as InputEventKey).keycode == KEY_F1:
		dev_menu.toggle()
		return
	elif dev_menu and e is InputEventKey and e.is_pressed() and (e as InputEventKey).keycode == KEY_F9:
		# For recording: replay the colour coming back where the camera is.
		colour_wave.reveal(camera.position, Palette.chapter_color(randi_range(1, 4)))
		return
	elif e is InputEventKey:
		pressed = e.is_pressed() and not e.is_echo() and (e as InputEventKey).keycode == KEY_SPACE
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if not e is InputEventKey and inline_tree.try_tap(e.get("position")):
		return  # a node of the tree: bought, never a hit
	_press()


## A gamepad: A or a trigger taps (unless a menu's button has the focus: A presses that), the
## shoulders and the d-pad walk the tree's nodes, X buys the one in focus.
func _process_pad() -> void:
	if get_viewport().gui_get_focus_owner() != null:
		return
	if Input.is_action_just_pressed("tap"):
		_press()
	if Input.is_action_just_pressed("tree_next"):
		inline_tree.pad_step(1)
	if Input.is_action_just_pressed("tree_prev"):
		inline_tree.pad_step(-1)
	if Input.is_action_just_pressed("tree_buy"):
		inline_tree.pad_buy()


## A tap on the screen, the space bar or the gamepad's button.
func _press() -> void:
	if _cine or _now or _story:
		return  # in a cinematic the tip plays on its own; in a story, we listen
	if mode == Mode.INTRO:
		_start()
	elif prologue:
		prologue.tap()
	elif warmup and warmup.phase == 1 and phrase_line:
		phrase_line.tap()   # the lesson: the real phrase, slow
	elif warmup:
		warmup.tap()
	elif phrase_line and phrase_line.active:
		if hole:
			hole.tap(false)   # a note caught makes it a strong one (note_played)
		if monument:
			monument.tap(false)
		if loop:
			loop.tap(false)
		if tide:
			tide.tap(false)
		if sky:
			sky.tap(false)
		if home:
			home.tap(false)
		phrase_line.tap()
	elif BuildFlags.PHRASES:
		return   # between phrases (a cinematic, the dive): taps wait
	else:
		GameState.tap("tap", Music.beat_at_tap())
		_holding = true
		_hold_t = 0.0
		_hold_half = Music.half_beat()


func _process_lesson() -> void:
	var g := GameState
	if not cinematics_enabled:
		return  # a director (the trailer) shows the game its own way
	var playing: bool = mode == Mode.PLAY and g.running and not g.finished and not g.cinematic \
		and not _cine and not _now and not _story and not droste.is_playing()
	if not _lesson_done and g.stage > LESSON_TO:
		_lesson_done = true  # not learned yet: the HUD still hints it for a while (hud.gd)
	var was := lesson
	lesson = playing and not _lesson_done and g.stage >= LESSON_FROM
	if lesson and not was:
		Narrator.say("beat_1")
	if lesson and g.beat_streak >= LESSON_RUN:
		_lesson_done = true
		lesson = false
		hud.praise()
		Narrator.say("beat_2")
	# only once the tapping really adds up (3/11/2026: at barrier 6 it came less than a minute in)
	if playing and g.stage >= HOLD_LESSON_FROM and not hud.hold_learned and g.taps_at_gate > 60:
		Narrator.say("hold_1")
	var warm := warmup.phase if warmup else -1
	Music.pulse_on = lesson or warm == 1 or (playing and Music.layers == 0 and g.beat_streak >= 2)
	hud.warm = warm
	tip.lesson = lesson or warm == 1   # the warm-up's beat part shows the game's own notes, bold
	hud.lesson = lesson
	tip.hold_k = clampf(_hold_t / HOLD_DELAY, 0.0, 1.0) if _holding else 0.0


## While the tap that started it is still held: one soft tap on every half beat.
func _process_hold(delta: float) -> void:
	if not _holding or BuildFlags.PHRASES:
		return   # with phrases, holding is for the long notes (PhraseLine)
	var down := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_SPACE) 		or Input.is_action_pressed("tap")
	if not down or mode != Mode.PLAY or _cine or _now or _story or droste.is_playing():
		_holding = false
		return
	_hold_t += delta
	var half := Music.half_beat()
	if half != _hold_half:
		_hold_half = half
		if _hold_t >= HOLD_DELAY:
			GameState.tap("tap", -1, true)


## The intro fades in 3 s, the spark comes down onto the tip, the HUD appears in 2 s and the line
## climbs from below to the first barrier.
func _start() -> void:
	if intro == null:
		return
	intro.dismiss()
	intro = null
	var first_run := cinematics_enabled and not SaveSystem.had_progress and GameState.stage == 1 		and GameState.total_taps == 0 and not GameState.cinemas.has("warmup")
	var with_prologue := BuildFlags.PROLOGUE and first_run and not GameState.cinemas.has("prologue")
	if not with_prologue:
		spark.play()
		create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(0.6)
	Music.start()
	Music.stop_theme()
	_demo_end = BuildFlags.DEMO and GameState.finished and GameState.stage >= BuildFlags.DEMO_LAST
	_face_zone()  # a save inside a zone that runs its own way
	# The voice greets once the line has started climbing (in the prologue, the Father's last words).
	if not with_prologue:
		get_tree().create_timer(2.5).timeout.connect(_greet.bind(SaveSystem.had_progress))
	if GameState.finished:
		_enter_final(true)
		return
	mode = Mode.PLAY
	GameState.running = true
	if BuildFlags.is_dark(GameState.stage):
		_enter_dark(true)  # a save from inside the dark
	if with_prologue:
		prologue = Prologue.new()
		prologue.tip = tip
		prologue.finished.connect(_on_prologue_done)
		# under the subtitles, so the Father's words show over the white
		subtitle.get_parent().add_child(prologue)
		subtitle.get_parent().move_child(prologue, subtitle.get_index())
	elif first_run:
		_begin_warmup()


## A phrase played whole: the barrier breaks.
func _on_phrase_done(n: int, misses: int) -> void:
	Telemetry.event("phrase", {"n": n, "misses": misses})
	GameState.break_phrase()


## The prologue is over (or skipped): the world shows, the HUD comes in and the warm-up begins.
func _on_prologue_done(skipped: bool) -> void:
	GameState.cinemas["prologue"] = true
	Telemetry.event("prologue", {"skipped": skipped})
	prologue = null
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0)
	_begin_warmup()


func _begin_warmup() -> void:
	warmup = Warmup.new()
	warmup.tip = tip
	warmup.cam = camera
	warmup.finished.connect(_on_warmup_done)
	add_child(warmup)


## The warm-up is over: the beat is learned if enough taps landed on it, and the climb begins.
func _on_warmup_done(on_beat: int, taps: int) -> void:
	GameState.cinemas["warmup"] = true
	_lesson_done = on_beat >= Warmup.BEAT_TAPS
	Telemetry.event("warmup", {"on_beat": on_beat, "taps": taps})
	warmup.queue_free()
	warmup = null


## The spark has become the tip: a soft wave of gold from it, and a note.
func _on_spark_landed() -> void:
	colour_wave.pass_wave(tip.position, Palette.GOLD, 0.3)
	Music.play_celesta(0)


func _on_line(id: String, text: String, duration: float) -> void:
	subtitle.show_line(text, duration)
	if id == "made":
		if mode == Mode.FINAL:
			_begin_grand()
		else:
			_grand_wait = true   # said on the way home: everything built shows once the ending begins


## Start over from the intro: erase the save, rebuild the world from barrier 1 and begin.
func _new_game() -> void:
	GameState.new_game()
	SaveSystem.had_progress = false
	SaveSystem.save_game()
	tip.lit = 0.0
	gates.reset()
	landscape.reset()
	fx.clear()
	washes.clear()
	for c in creatures:
		c.reset()
	_start()


# --- Panoramas ----------------------------------------------------------------

## The camera pulls back for a few seconds and the distant landscape comes closer and takes some
## colour: the city being built, seen whole for a moment. Taps keep working all along.
func _panorama() -> void:
	if not cinematics_enabled or mode != Mode.PLAY or _cine or star.is_active() or GameState.finished:
		return
	_pano = PANO_TIME


# --- Story cinematics (§22.1) -------------------------------------------------

## Reaching a barrier the voice talks about plays it as a cinematic, once per run.
func _maybe_cinematic(n: int) -> void:
	if not cinematics_enabled or not VoiceLines.ON_REACH.has(n) or GameState.cinemas.has(n) or BuildFlags.is_dark(n) 			or n in VoiceLines.SPOKEN_ONLY:
		return
	if GameState.finished or mode != Mode.PLAY:
		return
	GameState.cinemas[n] = true
	get_tree().create_timer(CINE_DELAY).timeout.connect(_begin_cinematic.bind(n))


## Bars in, HUD out, subtitles into the bottom bar; the tip taps on its own on every beat.
func _begin_cinematic(n: int) -> void:
	if GameState.stage != n or GameState.finished or _cine:
		return
	_cine = true
	_cine_t = 0.0
	_cine_tail = -1.0
	_cine_gate = n
	_cine_beat = Music.beat_phase()
	GameState.cinematic = true
	cinema.show_bars(true)
	subtitle.cinema = true
	tip.trail = true
	create_tween().tween_property(hud, "modulate:a", 0.0, 1.0)


func _process_cinematic(delta: float) -> void:
	_cine_t += delta
	if _cine_tail >= 0.0:
		_cine_tail -= delta
		if _cine_tail < 0.0:
			_stop_cinematic(false)
		return
	if GameState.stage != _cine_gate or GameState.finished:
		_cine_tail = CINE_TAIL
		return
	# One hit on every beat, once the bars are in: the ball plays a little melody.
	var phase := Music.beat_phase()
	if phase < _cine_beat and _cine_t > 1.0:
		GameState.tap("cine")
		fx.ring(tip.position, Palette.line_col(GameState.stage), 46.0, 0.9)
	_cine_beat = phase
	if _cine_t > CINE_MAX:
		GameState.hp = 0.0
		GameState.tap("cine")


func _stop_cinematic(instant: bool) -> void:
	if not _cine and not instant:
		return
	_cine = false
	GameState.cinematic = false
	subtitle.cinema = false
	tip.trail = false
	if instant:
		cinema.amount = 0.0
		return
	if mode != Mode.EVENT:
		cinema.show_bars(false, 1.2)
	if mode == Mode.PLAY:
		create_tween().tween_property(hud, "modulate:a", 1.0, 1.2)


func _greet(returning: bool) -> void:
	if returning:
		Narrator.say("00b", false)
	else:
		Narrator.say("00")


func _process(delta: float) -> void:
	if _cine:
		_process_cinematic(delta)
	if _now:
		_process_now(delta)
	_process_pad()
	_process_hold(delta)
	_process_lesson()
	path_view.lit = tip.lit
	tip.scale = Vector2.ONE * path.grow_at(tip.lit)  # grows towards the spiral's centre
	if phrase_line:
		phrase_line.active = mode == Mode.PLAY and GameState.running and not GameState.finished \
			and not GameState.cinematic and not _cine and not _now and not _story and not droste.is_playing() \
			and (warmup == null or warmup.phase == 1) and prologue == null and _pano <= 0.0
		phrase_line.lesson = warmup != null and warmup.phase == 1
		phrase_line.owns_air = warmup == null and prologue == null and not BuildFlags.is_dark(GameState.stage) and not _dark \
			and not GameState.finished and not _hole_fall and not _monument_end and not _loop_end and not _braid_end and not _tide_end and not _sky_end and not _dawn_end and not _home_end   # the cinematics have the theme
	_tend_loop(delta)
	_tend_braid(delta)
	_tend_hud_ink()
	_tend_tide(delta)
	_tend_sky(delta)
	_tend_monument(delta)
	_tend_dawn(delta)
	_tend_home(delta)
	_tend_hole(delta)
	inline_tree.active = not BuildFlags.PHRASES and tree_inline and GameState.running and not GameState.finished \
		and mode == Mode.PLAY and not _cine and not _now and _pano <= 0.0 and not droste.is_playing() \
		and not _story
	subtitle.high = inline_tree.active and inline_tree.is_narrow()
	shapes.focus = camera.position
	path_view.width_scale = maxf(1.0, 0.9 / camera.zoom.x)
	paint_trail.width_scale = path_view.width_scale
	droste.tip_screen = tip.get_global_transform_with_canvas().origin
	_tend_creatures()
	if whale.sleeping:
		# its threads run down to the dark's barriers, wherever they are on screen
		var ct := get_viewport().get_canvas_transform()
		var at := PackedVector2Array()
		for i in CelestialWhale.NODES.size():
			at.append(ct * path.gate_pos(BuildFlags.DARK_FROM + i))
		whale.anchors = at
	match mode:
		Mode.INTRO, Mode.PLAY:
			camera.k = 2.2
			if droste.is_playing():
				# Falling into the tip (and, turned, out into the next zone).
				camera.k = 9.0
				camera.target_pos = tip.position
				camera.target_zoom = _base_zoom() * droste.zoom_mul()
			elif star.is_active():
				# The whole star in view.
				camera.target_pos = star.center() + Vector2(0, -20)
				camera.target_zoom = _base_zoom() * 0.72
			elif forks.is_active():
				var f: Vector2 = forks.focus()
				camera.target_pos = Vector2(f.x * 0.5, f.y - 70.0)
				camera.target_zoom = _base_zoom() * 0.92
			elif _pano > 0.0:
				_pano -= delta
				camera.k = 0.8
				# Look down at what has been built, with the tip near the top of the view.
				camera.target_pos = Vector2(0.0, tip.position.y + 1100.0)
				camera.target_zoom = _base_zoom() * PANO_ZOOM
			elif _now:
				# Slowly back, until the landscape around this moment is in view.
				var s := smoothstep(0.0, 20.0, _now_t)
				camera.k = 0.7
				camera.target_pos = Vector2(tip.position.x * 0.4, tip.position.y + lerpf(-50.0, 240.0, s))
				camera.target_zoom = _base_zoom() * lerpf(1.12, 0.5, s)
			elif _cine:
				camera.k = 1.4
				camera.target_pos = Vector2(tip.position.x * 0.6, tip.position.y - 50.0)
				camera.target_zoom = _base_zoom() * 1.18
			elif path.on_spiral(tip.lit):
				# On the spiral: right with the tip as it winds round, and a little back so the
				# spiral shows, while the tip grows towards its centre.
				camera.target_pos = tip.position
				camera.target_zoom = _base_zoom() * 0.7
			else:
				camera.target_pos = Vector2(tip.position.x * 0.5, tip.position.y - 70.0 + inline_tree.lift())
				camera.target_zoom = _base_zoom()
		Mode.EVENT:
			camera.k = 1.1
			camera.target_pos = _event_center
			camera.target_zoom = _event_zoom
			_event_t -= delta
			if _event_t <= 0.0:
				mode = Mode.PLAY
				if not _cine:
					cinema.show_bars(false, 1.2)
		Mode.FINAL:
			var vs := get_viewport_rect().size
			if _grand:
				# Pull all the way back, slowly: the tower and the city built around it.
				camera.k = 0.35
				# The whole city (≈16 400 world units, from the first arch to the lighthouse) fits in the
				# upper part of the screen, so the end screen's text never covers it.
				var z := minf((vs.y - 220.0) / 17600.0, vs.x / 9000.0)
				camera.target_zoom = z
				camera.target_pos = Vector2(0, -7600.0 + 110.0 / z)
			else:
				# Until then, stay with the top of the tower.
				camera.k = 1.0
				camera.target_pos = path.gate_pos(BuildFlags.last_barrier() if _demo_end else PathData.FINAL) + Vector2(0, 120)
				camera.target_zoom = _base_zoom() * 0.75
			_final_t += delta
			if _demo_end:
				# The dark, the voice, then the sketched city, then the short letter.
				if not _grand and _final_t >= END_DELAY and (Narrator.is_idle() or _final_t > LETTER_MAX_WAIT):
					_begin_grand()
				elif _grand and not _letter_shown and _final_t - _grand_t > 11.0:
					_show_letter()
			# The voice says its last lines, then the creator's letter, then "you made colour".
			elif not _letter_shown and _final_t >= END_DELAY and (Narrator.is_idle() or _final_t > LETTER_MAX_WAIT):
				_show_letter()
	if _final_pending >= 0.0:
		_final_pending -= delta
		if _final_pending < 0.0:
			_enter_final(false)

	var tint := Palette.chapter_color(Palette.chapter_of(GameState.stage))
	# The landscape lines up with the tower as far as the camera has pulled back.
	if mode == Mode.PLAY or mode == Mode.EVENT:
		var zb := _base_zoom()
		landscape.glimpse = clampf(log(zb / camera.zoom.x) / log(1.0 / PANO_ZOOM), 0.0, 1.0)
	depth.focus = maxf(landscape.grand, landscape.glimpse * 0.6)
	depth.update_view(camera.position, camera.zoom.x, camera.offset, get_viewport_rect().size, tint)
	landscape.update_view(camera.position, camera.zoom.x, camera.offset, get_viewport_rect().size, tint)
	colour_wave.update_view(camera.position, camera.zoom.x, camera.offset, get_viewport_rect().size)
	crumble.view_center = camera.position
	crumble.view_half = get_viewport_rect().size * 0.5 / camera.zoom.x
	bird.set_tint(tint)
	if GameState.running and not GameState.finished and not _dark:
		_bird_wait -= delta
		if _bird_wait <= 0.0:
			_summon_bird()


func _base_zoom() -> float:
	# 640 along the line and 420 across it, whichever way the zone's line runs on screen.
	var vs := get_viewport_rect().size
	if absf(sin(camera.angle)) > 0.5:
		vs = Vector2(vs.y, vs.x)
	return minf(vs.y / 640.0, vs.x / 420.0)


# --- The Droste dive between zones ----------------------------------------------

## Which way zone z's line runs on screen (radians, the camera's angle). The line does not always
## climb: inside the last zone, the next one runs its own way, like thoughts do. 0 is up, -PI/2 to
## the right, PI/2 to the left, PI down. The dark (zone 5) and the last two climb again, so the
## endings look at the city upright. Estrella (10) goes down, towards the light at the bottom.
## Zone 3 is the spiral (PathData.SPIRAL_ZONE): it turns every way on its own, so it is seen upright.
const ZONE_ANGLE := {1: 0.0, 2: -PI / 2.0, 3: 0.0, 4: PI / 2.0, 5: 0.0, 6: PI, 7: PI / 4.0,
	8: -PI / 2.0, 9: -3.0 * PI / 4.0, 10: PI, 11: 0.0, 12: 0.0}
## A director (the trailer) keeps the view upright, so its shots stay as they were framed.
var turn_zones := true
var _turn_tween: Tween


func _zone_angle(z: int) -> float:
	return ZONE_ANGLE.get(z, 0.0) if turn_zones else 0.0


## Turns the view slowly, the short way round (where there is no dive to hide it: into the dark).
func _turn_to(target: float, time: float) -> void:
	if _turn_tween:
		_turn_tween.kill()
	var from: float = camera.angle
	var to := from + wrapf(target - from, -PI, PI)
	_turn_tween = create_tween()
	_turn_tween.tween_property(camera, "angle", to, time).set_trans(Tween.TRANS_SINE)


## The view the current barrier's zone is seen at, at once (a new game, a save, a jump).
func _face_zone() -> void:
	if _turn_tween:
		_turn_tween.kill()
	camera.angle = _zone_angle(Zones.of(GameState.stage))
	night.light_up_to(GameState.stage)
	_night_on(Zones.of(GameState.stage) == NIGHT_ZONE and not BuildFlags.is_dark(GameState.stage), 0.0)


## At the end of this zone the voice stops and offers a story (scripts/ui/story.gd), once per run;
## told or not, the zone's end goes on (the dive, or in the demo the dark coming in). Zone 4, the last
## calm before the dark (3/11/2026): offered at 20, more than half of those who got it left there.
const STORY_AFTER_ZONE := 4
const STORY_KEY := "story1"


func _offer_story(z: int) -> void:
	GameState.cinemas[STORY_KEY] = true
	_story = true
	GameState.cinematic = true  # the barrier does not heal while we talk
	Narrator.hold = true  # what the zone's end queued waits for the answer (and the story)
	create_tween().tween_property(hud, "modulate:a", 0.0, 1.0)
	var s = load("res://scripts/ui/story.gd").new()
	s.finished.connect(_on_story_done.bind(z))
	# under the subtitles, so the words show over the memory
	subtitle.get_parent().add_child(s)
	subtitle.get_parent().move_child(s, subtitle.get_index())


func _on_story_done(_told: bool, z: int) -> void:
	_story = false
	GameState.cinematic = false
	Narrator.hold = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 1.2)
	_after_zone(z)


# --- The loop (chapter 3) ----------------------------------------------------

## The ring closes round the light at LOOP_FROM and goes when the game leaves it (a jump). A director
## (the trailer) keeps the spiral.
func _tend_loop(delta: float) -> void:
	if _loop_end:
		return
	var want: bool = phrase_line != null and cinematics_enabled and Zones.of(GameState.stage) == LOOP_ZONE \
		and GameState.stage >= LOOP_FROM and GameState.running and not GameState.finished \
		and not droste.is_playing() and mode != Mode.INTRO
	if want and loop == null:
		loop = LoopView.new()
		loop.layer = HOLE_LAYER
		loop.ring = GameState.stage - LOOP_FROM
		loop.lap = phrase_line.lap
		loop.bloomed.connect(_on_loop_bloomed)
		add_child(loop)
	if loop == null:
		return
	loop.shown = move_toward(loop.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		loop.ring = GameState.stage - LOOP_FROM
	elif loop.shown <= 0.0:
		_drop_loop()


## The chapter's last barrier broken: the ring opens into petals. The game waits and the HUD steps back.
func _loop_ending() -> void:
	_loop_end = true
	GameState.cinematic = true
	loop.shown = 1.0
	loop.open_petals()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## The flower is open, the light in its middle: the chapter's end goes on (the dive into Hoja).
func _on_loop_bloomed() -> void:
	_flash(1.0, 3.5)
	_drop_loop()
	_loop_end = false
	GameState.cinematic = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(LOOP_ZONE)


func _drop_loop() -> void:
	if loop:
		loop.queue_free()
		loop = null


# --- The braid (chapter 6) ---------------------------------------------------

## The HUD is ink on paper; where the world is in its negative (the night, the dark), the shoot still
## dark, or the view is the Mother's night or the black hole, it turns pale so it can be read.
func _tend_hud_ink() -> void:
	var pale := smoothstep(0.3, 0.7, darkness.invert)
	if braid:
		pale = maxf(pale, smoothstep(0.3, 0.6, braid.dim()) * braid.shown)
	if monument and _monument_box:
		pale = maxf(pale, _monument_box.modulate.a)
	if hole:
		pale = maxf(pale, hole.shown)
	hud.modulate = Color(Color.WHITE.lerp(Color(HUD_PALE, HUD_PALE, HUD_PALE), pale), hud.modulate.a)


## How far along the shoot is (Flor's second half), 0..1.
func _shoot_k() -> float:
	return clampf((_chapter_k(SHOOT_ZONE) - 0.5) * 2.0, 0.0, 1.0)


## The braid comes in once the dive into its chapter is over and goes when the game leaves it (a jump).
## Before it, once the dark has gone, the shoot it grows from (46–50).
func _tend_braid(delta: float) -> void:
	if _braid_end:
		return
	var zone := Zones.of(GameState.stage)
	var shoot := zone == SHOOT_ZONE and not BuildFlags.is_dark(GameState.stage) and not _dark
	var want: bool = phrase_line != null and cinematics_enabled and (zone == BRAID_ZONE or shoot) \
		and GameState.running and not GameState.finished and not droste.is_playing() and mode != Mode.INTRO
	if want and braid and braid.shoot != shoot:
		_drop_braid()   # a jump from one to the other
	if want and braid == null:
		braid = BraidView.new()
		braid.layer = SHOOT_LAYER if shoot else HOLE_LAYER
		braid.shoot = shoot
		braid.split = GameState.stage > BuildFlags.DARK_LAST + 1
		braid.climb = _shoot_k() if shoot else _chapter_k(BRAID_ZONE)
		braid.notes = phrase_line.upcoming
		braid.ripened.connect(_on_braid_ripened)
		add_child(braid)
		if not shoot:
			Narrator.say("13")
	if braid == null:
		return
	if braid.shoot and braid.shown >= 1.0 and darkness.invert > 0.0 and not _dark:
		darkness.amount = 0.0   # the shoot covers it now: the dark is over behind it
		darkness.invert = 0.0
	braid.shown = move_toward(braid.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		braid.climb = _shoot_k() if shoot else _chapter_k(BRAID_ZONE)
	elif braid.shown <= 0.0:
		_drop_braid()


## The chapter's last barrier broken: the branches weave the flower (or, in Flor, the third is born). The game waits and the HUD steps back.
func _braid_ending() -> void:
	_braid_end = true
	GameState.cinematic = true
	braid.shown = 1.0
	braid.bloom()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## The light is ripe in its flower: the chapter's end goes on (the dive into Bosque, the blue coming back).
func _on_braid_ripened() -> void:
	_flash(1.0, 3.5)
	_drop_braid()
	_braid_end = false
	GameState.cinematic = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(Zones.of(GameState.stage - 1))   # the barrier broken is the one before
	_return_colour()


func _drop_braid() -> void:
	if braid:
		braid.queue_free()
		braid = null


# --- The tide (chapter 7) ----------------------------------------------------

## The tide comes in once the dive into its chapter is over and goes when the game leaves it (a jump).
func _tend_tide(delta: float) -> void:
	if _tide_end:
		return
	var want: bool = Zones.of(GameState.stage) == TIDE_ZONE and GameState.running and not GameState.finished 		and not droste.is_playing() and mode != Mode.INTRO and braid == null
	if want and tide == null:
		tide = TideView.new()
		tide.layer = HOLE_LAYER
		tide.climb = _chapter_k(TIDE_ZONE)
		tide.ebbed.connect(_on_tide_ebbed)
		if phrase_line:
			tide.notes = phrase_line.upcoming
		add_child(tide)
	if tide == null:
		return
	tide.shown = move_toward(tide.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		tide.climb = _chapter_k(TIDE_ZONE)
	elif tide.shown <= 0.0:
		_drop_tide()


## The chapter's last barrier broken: the tide goes out. The game waits and the HUD steps back.
func _tide_ending() -> void:
	_tide_end = true
	GameState.cinematic = true
	tide.shown = 1.0
	tide.climb = 1.0
	tide.ebb()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## The turtle has swum off with the light into the blue: the chapter's end goes on (the dive into Cielo).
func _on_tide_ebbed() -> void:
	_flash(1.0, 3.5)
	_drop_tide()
	_tide_end = false
	GameState.cinematic = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(TIDE_ZONE)


func _drop_tide() -> void:
	if tide:
		tide.queue_free()
		tide = null


# --- The sky (chapter 8) -----------------------------------------------------

## The sky comes in once the dive into its chapter is over and goes when the game leaves it (a jump).
func _tend_sky(delta: float) -> void:
	if _sky_end:
		return
	var want: bool = Zones.of(GameState.stage) == SKY_ZONE and GameState.running and not GameState.finished \
		and not droste.is_playing() and mode != Mode.INTRO and tide == null
	if want and sky == null:
		sky = SkyView.new()
		sky.layer = HOLE_LAYER
		sky.climb = _chapter_k(SKY_ZONE)
		sky.opened.connect(_on_sky_opened)
		if phrase_line:
			sky.notes = phrase_line.upcoming
		add_child(sky)
	if sky == null:
		return
	sky.shown = move_toward(sky.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		sky.climb = _chapter_k(SKY_ZONE)
		var k := 0.0
		if phrase_line and phrase_line._need > 0 and phrase_line._stage == GameState.stage:
			k = float(phrase_line._hits) / phrase_line._need
		sky.wall = k
	elif sky.shown <= 0.0:
		_drop_sky()


## The chapter's last barrier let go: the sky opens. The game waits and the HUD steps back.
func _sky_ending() -> void:
	_sky_end = true
	GameState.cinematic = true
	sky.shown = 1.0
	sky.climb = 1.0
	sky.open_sky()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## The wind has carried the light up into the open sky: the chapter's end goes on (the dive into Noche).
func _on_sky_opened() -> void:
	_flash(1.0, 3.5)
	_drop_sky()
	_sky_end = false
	GameState.cinematic = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(SKY_ZONE)


func _drop_sky() -> void:
	if sky:
		sky.queue_free()
		sky = null


# --- The monument (chapter 9) -------------------------------------------------

## The monument comes in once the dive into its chapter is over and goes when the game leaves it (a
## jump); while it is there the light climbs her with the chapter's barriers and their notes, and the
## theme holds its piano until the last barrier.
func _tend_monument(delta: float) -> void:
	if _monument_end:
		return
	var want: bool = Zones.of(GameState.stage) == MONUMENT_ZONE and GameState.running and not GameState.finished \
		and not droste.is_playing() and mode != Mode.INTRO and sky == null
	if want and monument == null:
		_monument_host = CanvasLayer.new()
		_monument_host.layer = HOLE_LAYER
		add_child(_monument_host)
		_monument_box = SubViewportContainer.new()
		_monument_box.stretch = true
		_monument_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_monument_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_monument_box.modulate.a = 0.0
		_monument_host.add_child(_monument_box)
		var vp := SubViewport.new()
		vp.msaa_2d = Viewport.MSAA_4X
		vp.handle_input_locally = false
		vp.audio_listener_enable_2d = false
		_monument_box.add_child(vp)
		monument = MonumentView.new()
		monument.standalone = false
		monument.night_pin = 1.0   # the blue night under the moon: the chapter is a dark one
		monument.lang = SaveSystem.lang
		monument.climb = _monument_climb()
		monument.finished.connect(_on_monument_done)
		if phrase_line:
			monument.notes = phrase_line.upcoming
		vp.add_child(monument)
	if monument == null:
		return
	_monument_box.modulate.a = move_toward(_monument_box.modulate.a, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		monument.climb = _monument_climb()
		# the piano loops while the chapter is climbed; its last barrier lets the build come
		var last: bool = GameState.stage >= MONUMENT_ZONE * 10
		Music.track_hold = Vector2.ZERO if last else Songs.MONUMENT_HOLD
	elif _monument_box.modulate.a <= 0.0:
		_drop_monument()


## How far up her: the chapter's barriers broken, and the notes of this one's phrase.
func _monument_climb() -> float:
	return _chapter_k(MONUMENT_ZONE)


## The chapter's last barrier broken: up to the crown, and she breaks on the theme's climax. The game
## waits (her theme stays on over the next zone's) and the HUD steps back while she speaks.
func _monument_ending() -> void:
	_monument_end = true
	GameState.cinematic = true
	Music.track_hold = Vector2.ZERO
	Music.play_feature("monument")
	_monument_box.modulate.a = 1.0
	monument.climb = 1.0
	monument.reach_crown()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## She has spoken and the warm light has taken everything: it stays a moment over the world, and the
## chapter's end goes on (the dive into Estrella).
func _on_monument_done() -> void:
	_flash(1.0, 3.5)
	_drop_monument()
	_monument_end = false
	GameState.cinematic = false
	Music.stop_feature()
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(MONUMENT_ZONE)


func _drop_monument() -> void:
	Music.track_hold = Vector2.ZERO
	if _monument_host:
		_monument_host.queue_free()
	_monument_host = null
	_monument_box = null
	monument = null


# --- The dawn (chapter 11) ----------------------------------------------------

## The dawn comes in once the dive into its chapter is over and goes when the game leaves it (a jump);
## while it is there every note caught is a jump up, and the sun comes up with the barriers.
func _tend_dawn(delta: float) -> void:
	if _dawn_end:
		return
	var want: bool = Zones.of(GameState.stage) == DAWN_ZONE and GameState.running and not GameState.finished 		and not droste.is_playing() and mode != Mode.INTRO and hole == null
	if want and dawn == null:
		dawn = DawnView.new()
		dawn.layer = HOLE_LAYER
		dawn.dawn = _chapter_k(DAWN_ZONE)
		dawn.risen.connect(_on_dawn_risen)
		if phrase_line:
			dawn.notes = phrase_line.upcoming
		add_child(dawn)
	if dawn == null:
		return
	dawn.shown = move_toward(dawn.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		dawn.dawn = _chapter_k(DAWN_ZONE)
	elif dawn.shown <= 0.0:
		_drop_dawn()


## How far into a chapter: its barriers broken, and the notes of this one's phrase (0..1).
func _chapter_k(z: int) -> float:
	var k := float(GameState.stage - (z - 1) * 10 - 1)
	if phrase_line and phrase_line._need > 0 and phrase_line._stage == GameState.stage:
		k += float(phrase_line._hits) / phrase_line._need
	return clampf(k / 10.0, 0.0, 1.0)


## The chapter's last barrier broken: the sunrise. The game waits and the HUD steps back.
func _dawn_ending() -> void:
	_dawn_end = true
	GameState.cinematic = true
	dawn.shown = 1.0
	dawn.dawn = 1.0
	dawn.rise()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## The sun is up and its light has taken everything: it stays a moment over the world, and the
## chapter's end goes on (the dive into Luz).
func _on_dawn_risen() -> void:
	_flash(1.0, 3.5)
	_drop_dawn()
	_dawn_end = false
	GameState.cinematic = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(DAWN_ZONE)


func _drop_dawn() -> void:
	if dawn:
		dawn.queue_free()
		dawn = null


# --- The way home (chapter 12) -----------------------------------------------

## The way home comes in once the dive into its chapter is over and goes when the game leaves it (a
## jump); while it is there the little light climbs to the great one with the barriers.
func _tend_home(delta: float) -> void:
	if _home_end:
		return
	var want: bool = Zones.of(GameState.stage) == HOME_ZONE and GameState.running and not GameState.finished 		and not droste.is_playing() and mode != Mode.INTRO and dawn == null
	if want and home == null:
		home = HomeView.new()
		home.layer = HOLE_LAYER
		home.climb = _chapter_k(HOME_ZONE)
		home.home.connect(_on_home)
		if phrase_line:
			home.notes = phrase_line.upcoming
		add_child(home)
		var broken := GameState.stage - (HOME_ZONE - 1) * 10 - 1
		home.restore(broken + (1 if GameState.stage == GameState.FINAL else 0))
	if home == null:
		return
	home.shown = move_toward(home.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		home.climb = _chapter_k(HOME_ZONE)
	elif home.shown <= 0.0:
		_drop_home()


## The little light is home, and all is light: it stays a moment over the world, and the game's
## ending goes on (the Father's last words, everything built, the letter).
func _on_home() -> void:
	_flash(1.0, 4.0)
	_drop_home()
	_home_end = false
	GameState.cinematic = false
	_on_finished()


func _drop_home() -> void:
	if home:
		home.queue_free()
		home = null


# --- The black hole (chapter 10) ---------------------------------------------

## The hole's view comes in once the dive into its chapter is over and goes when the game leaves it
## (a jump); while it is there the hole draws nearer with the chapter's barriers and their notes.
func _tend_hole(delta: float) -> void:
	if _hole_fall:
		return
	var want: bool = Zones.of(GameState.stage) == HOLE_ZONE and GameState.running and not GameState.finished 		and not droste.is_playing() and mode != Mode.INTRO and monument == null
	if want and hole == null:
		hole = SpacetimeView.new()
		hole.sky_layer = HOLE_LAYER
		hole.shown = 0.0
		hole.near_to = _hole_near()
		hole.through_done.connect(_on_hole_through)
		if phrase_line:
			hole.notes = phrase_line.upcoming
			phrase_line.voice = hole.play
		add_child(hole)
	if hole == null:
		return
	hole.shown = move_toward(hole.shown, 1.0 if want else 0.0, delta / HOLE_FADE)
	if want:
		hole.near_to = _hole_near()
		# the orbit: the spiral well from SPIRAL_FROM to the chapter's end
		var into := GameState.stage - (HOLE_ZONE - 1) * 10 - SPIRAL_FROM
		hole.spiral = 1.0 if into >= 0 else 0.0
		if into >= 0:
			var k := float(into)
			if phrase_line and phrase_line._need > 0 and phrase_line._stage == GameState.stage:
				k += float(phrase_line._hits) / phrase_line._need
			hole.spiral_depth = clampf(k / float(11 - SPIRAL_FROM), 0.0, 1.0)
	elif hole.shown <= 0.0:
		_drop_hole()


## How near the hole is: the chapter's barriers broken, and the notes of this one's phrase.
func _hole_near() -> float:
	var k := float(GameState.stage - (HOLE_ZONE - 1) * 10 - 1)
	if phrase_line and phrase_line._need > 0 and phrase_line._stage == GameState.stage:
		k += float(phrase_line._hits) / phrase_line._need
	return 0.97 * clampf(k / 10.0, 0.0, 1.0)


## The chapter's last barrier broken: the fall. The game waits; the voice and the HUD step back.
func _fall_into_hole() -> void:
	_hole_fall = true
	GameState.cinematic = true
	hole.shown = 1.0
	hole.near_to = maxf(hole.near_to, 0.97)
	hole.begin_fall()
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


## Through the hole, into the white: the white stays a moment over the world, and the chapter's end
## goes on (the dive into Alba).
func _on_hole_through() -> void:
	_flash(1.0, 3.5)
	_drop_hole()
	_hole_fall = false
	GameState.cinematic = false
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0).set_delay(2.0)
	_after_zone(HOLE_ZONE)
	_return_colour()


## The colour that waited for a chapter's ending comes back once it is over.
func _return_colour() -> void:
	if _hole_colour >= 0:
		var idx := _hole_colour
		_hole_colour = -1
		get_tree().create_timer(2.5).timeout.connect(func() -> void:
			_event_center = tip.position
			_on_chapter_unlocked(idx))


func _drop_hole() -> void:
	if phrase_line:
		phrase_line.voice = Callable()
	if hole:
		hole.queue_free()
		hole = null


## Debug builds only: what this zone's end is still missing (Zones.PENDING), over its last barrier.
func _mark_pending(z: int) -> void:
	if not OS.is_debug_build() or not cinematics_enabled or not Zones.PENDING.has(z):
		return
	fx.float_text(path.gate_pos(z * 10) + View.screen(Vector2(0, -60)), "falta: " + str(Zones.PENDING[z]),
		Palette.INK, 22, 4.0)


## Each zone is the line inside the last one: fall into the tip and come out in the next zone.
func _begin_droste(z: int) -> void:
	_droste_zone = z
	droste.play()
	camera.add_trauma(0.25)


## The screen is all dot: turn the view to the next zone's direction, unseen (and, coming out
## into the night, the night is already there).
func _on_droste_turned() -> void:
	camera.angle = _zone_angle(_droste_zone + 1)
	camera.snap()
	_night_on(_droste_zone + 1 == NIGHT_ZONE, 0.0)


func _creature(kind: String, bars: Array, home: Vector2, size: float) -> Node:
	var c = load("res://scripts/world/creature.gd").new()
	c.kind = kind
	c.path = path
	c.tip = tip
	c.barriers.assign(bars)
	c.home = home
	c.size = size
	add_child(c)
	return c


## Each being falls asleep on the screen as the player comes near its barriers.
func _tend_creatures() -> void:
	for c in creatures:
		var first: int = c.barriers[0]
		var last: int = c.barriers[c.barriers.size() - 1]
		var near: bool = GameState.stage >= first - 2 and GameState.stage <= last
		if c.kind == "deer" and not night.is_on():
			continue  # a constellation: it only shows in the night sky
		if near and turn_zones and mode == Mode.PLAY and not GameState.finished and c._state == 0:
			c.sleep(GameState.stage)


## The night: the world in its negative, gently, and the sky full of stars. A director keeps the
## classic look (turn_zones).
func _night_on(on: bool, time: float) -> void:
	on = on and turn_zones
	if on == night.is_on():
		return
	night.set_on(on, time)
	if _dark:
		return  # the dark keeps its own darkness
	if time <= 0.0:
		darkness.amount = 0.12 if on else 0.0
		darkness.invert = 1.0 if on else 0.0
	else:
		darkness.to(0.12 if on else 0.0, time)
		darkness.invert_to(1.0 if on else 0.0, time)


func _on_droste_done() -> void:
	var z := _droste_zone
	var last := path.gate_pos(z * 10)
	_summon_bird()
	if not z in Zones.COLOUR_AFTER:
		colour_wave.pass_wave(tip.position, Palette.chapter_color(maxi(1, Palette.chapter_of(z * 10))))
		zone_title.show_title(Loc.t("zone_done") % Zones.ROMAN[z - 1], Loc.zone_name(z), Palette.INK)
	fx.ring(last, Palette.INK, 220.0, 2.4)


# --- Events -----------------------------------------------------------------

func _on_hit(damage: float, crit: bool, source: String) -> void:
	var run := GameState.accent
	tip.kick(6.0 if source == "auto" else (16.0 if run > 0 else 12.0))
	if run > 0:
		tip.accent(run)
		var mile := GameState.BEAT_MILESTONES.find(run)
		if mile >= 0:
			tip.milestone(mile)
			Music.play_milestone(mile)
	if _dark and source == "tap":
		crumble.tap(GameState.stage)
	gates.hit(0.25 if source == "auto" else (0.9 if run > 0 else 0.6))
	var p := path.gate_pos(GameState.stage) + View.screen(Vector2(randf_range(-55, 55), randf_range(-26, -6)))
	if crit:
		fx.float_text(p, Fmt.num(damage), Palette.chapter_color(maxi(1, Palette.chapter_of(GameState.stage))), 24)
	elif run > 0:
		fx.float_text(p, Fmt.num(damage), Palette.GOLD.darkened(0.25), 15 + mini(run, 8))
	elif source != "auto":
		fx.float_text(p, Fmt.num(damage), Color(Palette.INK, 0.8), 15)


func _on_gate_broken(n: int) -> void:
	_maybe_cinematic(n + 1)
	if _dark and BuildFlags.is_dark(n):
		whale.light(n - BuildFlags.DARK_FROM)  # what you connect gives life: one of its stars
	if night.is_on():
		night.light(n)  # at night the barriers are stars
	for c in creatures:
		c.light(n)
	if n == BuildFlags.DARK_FROM - 1:
		# The colour of the zone comes back for a moment… then the dark.
		get_tree().create_timer(EVENT_TIME * 0.7).timeout.connect(_enter_dark.bind(false))
	elif _dark and n == BuildFlags.DARK_LAST and not BuildFlags.DEMO:
		_settle_dark()   # (the demo's own ending does it there: _on_demo_finished)
	elif _dark and n < BuildFlags.DARK_LAST:
		_dark_step(n)
		if _now:
			Narrator.say_now(VoiceLines.NOW[n - BuildFlags.now_from() + 1])
		elif n + 1 == BuildFlags.now_from():
			_maybe_now()
	# Halfway through every zone, step back and look at what is being built.
	if n % 10 == 5:
		get_tree().create_timer(1.2).timeout.connect(_panorama)
	var p := path.gate_pos(n)
	var col := Palette.paint_col(Zones.of(n), n)
	washes.aura(p, col)
	fx.aura(p, col)
	if not BuildFlags.PHRASES:   # with phrases there is no light to earn
		fx.float_text(p + View.screen(Vector2(0, -30)), "+◆ " + Fmt.num(GameState.reward(n)),
			Palette.chapter_color(Palette.chapter_of(n)).darkened(0.2), 20, 1.8)
	hud.pulse()
	landscape.build_piece(n)
	if hole and Zones.of(n) == HOLE_ZONE:
		hole.tap(true)
	if monument and Zones.of(n) == MONUMENT_ZONE:
		monument.crack()
	if loop and Zones.of(n) == LOOP_ZONE and n % 10 != 0:
		loop.break_ring()
	if braid and Zones.of(n) in [SHOOT_ZONE, BRAID_ZONE] and n % 10 != 0:
		braid.knot()
	if tide and Zones.of(n) == TIDE_ZONE:
		tide.swell()
	if sky and Zones.of(n) == SKY_ZONE and n % 10 != 0:
		sky.part()
	if dawn and Zones.of(n) == DAWN_ZONE:
		dawn.step()
	if home and Zones.of(n) == HOME_ZONE and n < GameState.FINAL:
		home.form()
		if n == GameState.FINAL - 1:
			home.form()   # the colossus: every form together, round the light, for the last barrier


## The camera pulls back to take in the zone's ten barriers.
func _on_zone_completed(z: int) -> void:
	if z == HOLE_ZONE and hole and cinematics_enabled:
		_fall_into_hole()
		return
	if z == LOOP_ZONE and loop and cinematics_enabled:
		_loop_ending()
		return
	if z in [SHOOT_ZONE, BRAID_ZONE] and braid and cinematics_enabled:
		_braid_ending()
		return
	if z == TIDE_ZONE and tide and cinematics_enabled:
		_tide_ending()
		return
	if z == SKY_ZONE and sky and cinematics_enabled:
		_sky_ending()
		return
	if z == MONUMENT_ZONE and monument and cinematics_enabled:
		_monument_ending()
		return
	if z == DAWN_ZONE and dawn and cinematics_enabled:
		_dawn_ending()
		return
	if z == HOME_ZONE and home and cinematics_enabled:
		return   # the last zone: the way home and the game's ending take it from here (_on_finished)
	if z == STORY_AFTER_ZONE and cinematics_enabled and not GameState.cinemas.has(STORY_KEY):
		_offer_story(z)
		return
	_after_zone(z)


## A zone's end: the dive into the next, or (into the dark, or a director's cut) the pull back.
func _after_zone(z: int) -> void:
	if z in VoiceLines.AFTER_ENDING:
		Narrator.say(VoiceLines.ON_ZONE[z])
	_mark_pending(z)
	if BuildFlags.DROSTE and cinematics_enabled and not BuildFlags.is_dark(z * 10 + 1):
		_begin_droste(z)
		return
	# No dive (into the dark, or a director's cut): the world turns slowly to the next zone's way.
	if absf(wrapf(_zone_angle(z + 1) - camera.angle, -PI, PI)) > 0.01:
		_turn_to(_zone_angle(z + 1), EVENT_TIME)
	cinema.show_bars(true)
	var first := path.gate_pos((z - 1) * 10 + 1)
	var last := path.gate_pos(z * 10)
	_event_center = (first + last) * 0.5
	var vs := get_viewport_rect().size
	# Pull back far enough to see the city growing around the zone (see PANO_ZOOM).
	_event_zoom = _base_zoom() * PANO_ZOOM * 1.3
	_event_t = EVENT_TIME
	mode = Mode.EVENT
	fx.ring(last, Palette.INK, 220.0, 2.4)
	# Screen shake is kept for the big moments only: a zone, a colour, the bird passing close.
	camera.add_trauma(0.8)
	camera.punch(0.06)
	_flash(0.3, 1.2)
	_summon_bird()
	if not z in Zones.COLOUR_AFTER:
		colour_wave.pass_wave(last, Palette.chapter_color(maxi(1, Palette.chapter_of(z * 10))))
		zone_title.show_title(Loc.t("zone_done") % Zones.ROMAN[z - 1], Loc.zone_name(z), Palette.INK)


func _on_chapter_unlocked(idx: int) -> void:
	if _hole_fall or _braid_end:
		_hole_colour = idx
		return
	var col := Palette.chapter_color(idx)
	zone_title.show_title(Loc.t("colour_back"), Loc.chapter_name(idx), col.darkened(0.1))
	washes.bloom(_event_center, col, 1400.0)
	colour_wave.reveal(_event_center, col)
	camera.add_trauma(1.0)
	_flash(0.45, 2.0)


## The star is complete: the lights meet at the centre and burst; one light goes on.
func _on_star_burst(pos: Vector2) -> void:
	for i in 3:
		fx.ring(pos, Palette.GOLD if i != 1 else Palette.chapter_color(maxi(1, Palette.chapter_of(GameState.stage))), 160.0 + i * 70.0, 1.8 + i * 0.3)
	fx.aura(pos, Palette.GOLD)
	washes.aura(pos, Palette.GOLD)
	colour_wave.pass_wave(pos, Palette.GOLD)
	Music.choir_swell()
	Music.build_piece(9, 0.0, 1.5)
	camera.add_trauma(0.6)
	camera.punch(0.06)
	_flash(0.4, 1.6)


## The line splits: golden rings closing in, a flash, and the branches shoot out.
func _on_split_burst(pos: Vector2, _count: int) -> void:
	for i in 3:
		fx.ring(pos, Palette.GOLD, 120.0 + i * 60.0, 1.4 + i * 0.3)
	washes.aura(pos, Palette.GOLD)
	colour_wave.pass_wave(pos, Palette.GOLD)
	Music.choir_swell()
	Music.build_piece(4, 0.0, 1.2)
	camera.add_trauma(0.5)
	camera.punch(0.05)
	_flash(0.35, 1.3)


## The last join: every branch back into one line.
func _on_join_burst(pos: Vector2) -> void:
	if braid:
		return   # the braid has its own ending
	for i in 3:
		fx.ring(pos, Palette.GOLD, 100.0 + i * 50.0, 1.6)
	colour_wave.pass_wave(pos, Palette.GOLD)
	Music.build_piece(9, 0.0, 1.5)
	_flash(0.25, 1.4)


func _summon_bird() -> void:
	_bird_wait = randf_range(BIRD_EVERY.x, BIRD_EVERY.y)
	bird.fly()


func _on_bird_close() -> void:
	colour_wave.pass_wave(camera.position, Palette.chapter_color(maxi(1, Palette.chapter_of(GameState.stage))))
	camera.add_trauma(0.35)
	_flash(0.15, 1.0)


## Brief cream flash over the whole screen.
func _flash(alpha: float, duration: float) -> void:
	if _flash_tween:
		_flash_tween.kill()
	flash.color.a = maxf(flash.color.a, alpha)
	_flash_tween = create_tween()
	_flash_tween.tween_property(flash, "color:a", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_finished() -> void:
	if home and cinematics_enabled and not _home_end:
		_home_end = true
		GameState.cinematic = true
		home.shown = 1.0
		home.climb = 1.0
		home.go_home()
		create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)
		return   # the ending goes on once the little light is home (_on_home)
	colour_wave.reveal(path.gate_pos(PathData.FINAL), Palette.GOLD)
	_final_pending = FINAL_DELAY


## "You made all of this": everything built comes into view, in colour.
func _begin_grand() -> void:
	if _grand:
		return
	_grand = true
	_grand_t = _final_t
	if _demo_end:
		# The dark lifts on a city that is mostly still a sketch.
		darkness.to(0.0, 4.0)
		landscape.set_grand(true, 7.0, true)
		colour_wave.pass_wave(path.gate_pos(BuildFlags.DEMO_LAST), Palette.GOLD, 1.0)
		Music.choir_swell()
		create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)
		return
	landscape.set_grand(true)
	colour_wave.pass_wave(path.gate_pos(PathData.FINAL), Palette.GOLD)
	colour_wave.pass_wave(path.gate_pos(PathData.FINAL / 2), Palette.GOLD, 1.5)
	colour_wave.pass_wave(path.gate_pos(1), Palette.GOLD, 3.0)
	Music.choir_swell()
	Music.build_piece(9, 0.0, 6.0)
	bird.fly()
	_flash(0.25, 2.5)
	# Nothing between the player and what they built.
	create_tween().tween_property(hud, "modulate:a", 0.0, 2.0)


# --- Dev menu (debug builds only) -------------------------------------------

func _on_dev(id: String, arg: int) -> void:
	match id:
		"jump":
			_dev_jump(arg)
		"edge":
			# Arrive at the barrier and break it a moment later, so its event plays out.
			_dev_jump(arg)
			get_tree().create_timer(1.4).timeout.connect(_dev_break)
		"grand":
			_dev_jump(PathData.FINAL)
			GameState.finished = true
			GameState.hp = 0.0
			_enter_final(false)
			# Just the city: no letter opening on top of it.
			_letter_shown = true
			get_tree().create_timer(1.5).timeout.connect(_begin_grand)
		"letter":
			_show_letter()
		"end":
			_show_end()
		"break":
			_dev_break()
		"damage":
			GameState.dev_damage = 1.0 if arg == 1 else GameState.dev_damage * arg
		"light":
			GameState.add_light(arg)
		"bird":
			_summon_bird()
		"quake":
			if _dark:
				crumble.quake(1.0)
			else:
				camera.add_trauma(0.6)
		"whale":
			whale.swim()
		"wave":
			colour_wave.reveal(camera.position, Palette.chapter_color(randi_range(1, 4)))
		"lang":
			SaveSystem.set_lang("en" if SaveSystem.lang == "es" else "es")
		"tree_inline":
			_set_tree_inline(not tree_inline)
		"proto":
			# a prototype scene of its own; Esc in it comes back here
			DevMenu.enter_proto(get_tree(), arg)


## With the tree beside the line, the HUD's tree button and the panel step aside.
func _set_tree_inline(on: bool) -> void:
	tree_inline = on
	hud._tree.visible = not on
	if on and tree_panel.visible:
		tree_panel.close_panel()


func _dev_jump(n: int) -> void:
	if intro != null:
		_start()
	if _hole_fall:
		_hole_fall = false
		GameState.cinematic = false
	_hole_colour = -1
	_drop_hole()
	if _monument_end:
		_monument_end = false
		GameState.cinematic = false
		Music.stop_feature()
	_drop_monument()
	if _loop_end:
		_loop_end = false
		GameState.cinematic = false
	_drop_loop()
	if _braid_end:
		_braid_end = false
		GameState.cinematic = false
	_drop_braid()
	if _tide_end:
		_tide_end = false
		GameState.cinematic = false
	_drop_tide()
	if _sky_end:
		_sky_end = false
		GameState.cinematic = false
	_drop_sky()
	if _dawn_end:
		_dawn_end = false
		GameState.cinematic = false
	_drop_dawn()
	if _home_end:
		_home_end = false
		GameState.cinematic = false
	_drop_home()
	_stop_cinematic(true)
	if prologue:   # jumping somewhere skips the prologue and the warm-up
		prologue.queue_free()
		prologue = null
		Narrator.hold = false
		hud.modulate.a = 1.0
	if warmup:
		warmup.queue_free()
		warmup = null
	_pano = 0.0
	# Visuals first: the jump itself may start a star or a fork, which must survive.
	colour_wave.clear()
	bird.stop()
	zone_title.hide_now()
	gates.reset()
	star.reset()
	forks.reset()
	figure.reset()
	cymatics.reset()
	paint_trail.reset()
	shapes.clear()
	fx.clear()
	washes.clear()
	landscape.reset()
	_clear_dark()
	GameState.dev_jump(n)
	_face_zone()
	camera.snap()
	GameState.running = true
	mode = Mode.PLAY
	_final_pending = -1.0
	_grand = false
	_end_shown = false
	_letter_shown = false
	end_screen.visible = false
	hud.modulate.a = 1.0
	tip.lit = maxf(0.0, path.gate_len(n) - 260.0)
	if BuildFlags.is_dark(n):
		_enter_dark(true)


func _dev_break() -> void:
	if GameState.finished:
		return
	GameState.hp = 0.0
	GameState.tap("tap")


func _show_letter() -> void:
	_letter_shown = true
	var letter := Screens.Letter.new(GameState.total_taps, _demo_end)
	letter.finished.connect(_show_end)
	hud.get_parent().add_child(letter)


func _show_end() -> void:
	if _end_shown:
		return
	_end_shown = true
	end_screen.show_end()
	Music.stop_feature()
	Music.play_theme()  # the title theme again, under the end screen


func _enter_final(immediate: bool) -> void:
	mode = Mode.FINAL
	_final_t = END_DELAY if immediate else 0.0
	_end_shown = false
	# A finished game loaded from a save goes straight to the end: the letter was already read.
	_letter_shown = immediate
	_grand = false
	if immediate:
		_show_end()
	elif _grand_wait:
		_grand_wait = false
		_begin_grand()
	GameState.running = false


# --- The demo's dark stretch ---------------------------------------------------

## How much chaos at the current barrier: full when the dark begins, calmer with each barrier.
func _dark_level() -> float:
	var k := float(GameState.stage - BuildFlags.DARK_FROM) / float(BuildFlags.DARK_LAST - BuildFlags.DARK_FROM)
	return lerpf(1.0, 0.35, clampf(k, 0.0, 1.0))


## The dark comes in: the world turns white on black, the line cracks, what was built starts to
## break apart, the background turns to chaos and the tower crumbles. immediate: arriving inside it (a save, the dev menu), no build-up.
func _enter_dark(immediate: bool) -> void:
	if _dark or not BuildFlags.is_dark(GameState.stage) or GameState.finished:
		return
	_dark = true
	Music.dark = true
	Music.prepare_dark()
	var level := _dark_level()
	darkness.to(lerpf(0.25, 0.5, level), 0.5 if immediate else 6.0)
	darkness.invert_to(1.0, 0.5 if immediate else 4.0)
	chaos.start(level, immediate)
	crumble.start(level)
	# The whale sleeps in the sky through the dark; each barrier broken here lights one of its stars.
	whale.sleep(GameState.stage - BuildFlags.DARK_FROM)
	night.set_on(false, 0.5 if immediate else 6.0)  # the night deepens into the dark
	if immediate:
		landscape.break_to(0.5, 0.5)
		return
	landscape.break_to(0.3, 2.5)
	var at := path.gate_pos(BuildFlags.DARK_FROM - 1)
	fx.crack(at + Vector2(0, 10), 320.0, 5.0)
	fx.crack(path.gate_pos(BuildFlags.DARK_FROM - 3), 260.0, 6.0)
	fx.crack(path.gate_pos(BuildFlags.DARK_FROM - 6), 220.0, 7.0)
	camera.add_trauma(0.6)
	landscape.tremble = 1.0
	Music.tremor(1.0)
	get_tree().create_timer(2.5).timeout.connect(bird.fly.bind(true))


## A barrier broken in the dark: it calms a little, but the line cracks where it broke.
func _dark_step(n: int) -> void:
	if _now:
		camera.add_trauma(0.15)  # the quiet holds: no cracks, no chaos
		return
	var level := _dark_level()
	chaos.calm(level)
	crumble.intensity = level
	darkness.to(lerpf(0.25, 0.5, level), 3.0)
	fx.crack(path.gate_pos(n) + Vector2(0, 10), 200.0, 3.0)
	camera.add_trauma(0.3)


## Reaching the dark's last barriers plays the "now" cinematic, once per run.
func _maybe_now() -> void:
	if not cinematics_enabled or GameState.cinemas.has(BuildFlags.now_from()):
		return
	GameState.cinemas[BuildFlags.now_from()] = true
	get_tree().create_timer(CINE_DELAY).timeout.connect(_begin_now)


## Bars in, HUD out; the chaos quiets, and from here the tip goes on alone: one hit on every beat,
## a rising arpeggio on every half beat, each barrier giving way in NOW_HITS hits with its figure
## drawn whole. The voice says one line per barrier; the last one breaking ends the dark.
func _begin_now() -> void:
	if not _dark or GameState.finished or GameState.stage != BuildFlags.now_from() or _now:
		return
	_stop_cinematic(true)
	_now = true
	_now_t = 0.0
	_now_beat = Music.beat_phase()
	_now_note = 0
	GameState.cinematic = true
	cinema.show_bars(true)
	subtitle.cinema = true
	tip.trail = true
	create_tween().tween_property(hud, "modulate:a", 0.0, 1.0)
	# The noise of the dark falls away: only this moment is left.
	chaos.calm(0.12)
	crumble.intensity = 0.08
	landscape.tremble = 0.0
	landscape.break_to(0.2, 8.0)
	darkness.to(0.2, 12.0)
	Music.choir_swell()
	Narrator.say_now(VoiceLines.NOW[0])


func _process_now(delta: float) -> void:
	_now_t += delta
	if GameState.finished or not _dark:
		return
	var phase := Music.beat_phase()
	var half := fmod(phase * 2.0, 1.0)
	var prev_half := fmod(_now_beat * 2.0, 1.0)
	if _now_t > NOW_START and half < prev_half:
		# Every half beat a note of one long arpeggio that never stops between barriers…
		Music.settle_note(_now_note % 10)
		_now_note += 1
		# …and on the beat itself, the tip hits.
		if phase < _now_beat:
			GameState.tap("now")
			fx.ring(tip.position, Color(Palette.GOLD, 0.9), 54.0, 1.1)
	_now_beat = phase


func _end_now() -> void:
	if not _now:
		return
	_now = false
	GameState.cinematic = false
	tip.trail = false


func _on_quake(strength: float) -> void:
	camera.add_trauma(0.25 + 0.45 * strength)
	landscape.tremble = maxf(landscape.tremble, strength)
	landscape.break_to(minf(1.0, landscape.broken + 0.05 + 0.12 * strength))


## The demo's last barrier broke: the dark settles, and the demo ends once the whale is gone.
func _on_demo_finished() -> void:
	_demo_end = true
	_settle_dark()


## The dark's last barrier broke: the chaos finds its order, the cracks fill with gold, and something
## awakens. The game waits until it is gone (_on_whale_gone).
func _settle_dark() -> void:
	if _now:
		Narrator.say_now(VoiceLines.NOW[VoiceLines.NOW.size() - 1])
	_end_now()
	_settling = true
	GameState.cinematic = true
	crumble.active = false  # what is already falling keeps falling
	# Step back to take in the mandala around the tip.
	mode = Mode.EVENT
	_event_center = tip.position + Vector2(0, -40)
	_event_zoom = _base_zoom() * 0.8
	_event_t = 60.0
	cinema.show_bars(true)
	create_tween().tween_property(hud, "modulate:a", 0.0, 1.5)
	if chaos.active:
		chaos.resolve()
	else:
		_on_chaos_settled()


func _on_chaos_settled() -> void:
	if not _settling:
		return
	Music.resolve_chord()  # major, on the dark's root: the zone's dominant…
	Music.dark = false     # …so the zone's own key that follows feels like coming home (V → I)
	_flash(0.22, 2.5)
	colour_wave.pass_wave(tip.position, Palette.GOLD, 0.6)
	# Still dark enough for the whale's light to shine; it lifts as the whale passes. What broke
	# comes back together, with golden seams.
	darkness.to(0.15, 3.0)
	landscape.tremble = 0.0
	landscape.mend(4.0)
	fx.clear()  # the cracks close under the light
	get_tree().create_timer(2.5).timeout.connect(_awaken)


func _awaken() -> void:
	if not _settling:
		return   # a jump left it behind
	if whale.sleeping:
		whale.wake()  # all its stars lit: it fills with light where it slept and swims on
	else:
		whale.swim()
	get_tree().create_timer(4.0).timeout.connect(Narrator.say.bind(VoiceLines.DEMO_ENDING[1]))


func _on_whale_passing() -> void:
	if not _demo_end:
		return   # the full game: the light comes back little by little, with the shoot
	darkness.to(0.0, 6.0)
	darkness.invert_to(0.0, 6.0)


func _on_whale_gone() -> void:
	if not _settling:
		return   # the dev menu's whale
	_settling = false
	GameState.cinematic = false
	_dark = false
	chaos.stop()
	crumble.stop()
	cinema.show_bars(false, 1.2)
	if _demo_end:
		_enter_final(false)
		return
	# The full game goes on: out of the dark, the first green shoot (_tend_braid).
	subtitle.cinema = false
	mode = Mode.PLAY
	Narrator._last_tap = GameState.clock   # they were watching, not away
	create_tween().tween_property(hud, "modulate:a", 1.0, 2.0)


func _clear_dark() -> void:
	_end_now()
	if _settling:
		_settling = false
		GameState.cinematic = false
	night.reset()
	for c in creatures:
		c.reset()
	_dark = false
	Music.dark = false
	chaos.stop()
	crumble.stop()
	whale.stop()
	darkness.amount = 0.0
	darkness.invert = 0.0
	landscape.tremble = 0.0
	landscape.unbreak()

## "Start over" from the demo's end screen.
func _restart() -> void:
	GameState.new_game()
	SaveSystem.had_progress = false
	SaveSystem.save_game()
	Music.stop_feature()
	Music.stop_theme()
	_demo_end = false
	_grand = false
	_clear_dark()
	_on_reborn()
	tip.lit = 0.0
	_greet(false)


func _on_reborn() -> void:
	_stop_cinematic(true)
	_clear_dark()
	_face_zone()
	tip.lit = 0.0
	gates.reset()
	star.reset()
	forks.reset()
	figure.reset()
	cymatics.reset()
	paint_trail.reset()
	shapes.clear()
	fx.clear()
	washes.clear()
	landscape.reset()
	end_screen.visible = false
	hud.modulate.a = 1.0
	_final_pending = -1.0
	mode = Mode.PLAY
	GameState.running = true
