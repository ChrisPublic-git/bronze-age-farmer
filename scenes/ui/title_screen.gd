extends Control

## Title screen — dark shroud, the Sisters overhead, carved-wood choices.
## Continue appears only when a banked fire exists; Begin always starts
## Year 1 Winter fresh. Fully pad-navigable (focus starts on Begin).

func _ready():
	$Menu/Continue.visible = SaveManager.has_save()
	$Menu/Begin.grab_focus()
	$Menu/Begin.pressed.connect(_on_begin)
	$Menu/Continue.pressed.connect(_on_continue)
	$Menu/Quit.pressed.connect(_on_quit)

func _on_begin():
	# a fresh game opens on the winter cold-open cinematic (Continue skips it)
	GameState.reset_for_new_game()
	get_tree().change_scene_to_file("res://scenes/ui/intro_prologue.tscn")

func _on_continue():
	GameState.set_var("load_on_start", 1)
	get_tree().change_scene_to_file("res://game/game.tscn")

func _on_quit():
	get_tree().quit()
