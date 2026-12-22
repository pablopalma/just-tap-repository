extends Node2D
## Prototype (docs/pendientes.md, "El monumento que se parte"): the climb up the stone Mother, her
## breaking and coming back together, standing, and her words to the light. The view itself is
## scripts/world/monument_view.gd (MonumentView), which the game plays as chapter 9 (Noche).
## Tap (space, click, a gamepad's A) to break the barriers; on the beat it counts double.
## `-- auto` taps on its own, on the beat; `-- end` starts near the top; `-- rojo` the red chapter's
## colours, `-- azul` the blue night's (else one turns into the other). To record it:
## godot --path . --write-movie x.avi --fixed-fps 30 res://tools/monument.tscn -- auto end


func _ready() -> void:
	var args: Array = Array(OS.get_cmdline_user_args()) + DevMenu.proto_args
	SaveSystem.enabled = false
	Music.zone = 1
	Music._pending_zone = 1
	Music.start()
	Music.prepare_dark()
	Music.play_feature("monument")   # its theme: the climb on the piano and the build, the break on its drop
	var view := MonumentView.new()
	view.auto = "auto" in args
	view.from_top = "end" in args
	view.night_pin = 0.0 if "rojo" in args else (1.0 if "azul" in args else -1.0)
	view.lang = "en" if "en" in args else ("es" if "es" in args else SaveSystem.lang)
	add_child(view)
