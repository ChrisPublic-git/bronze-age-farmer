extends Node

## Loads the game scene, waits a few frames, saves a viewport screenshot for
## visual verification, then quits. Needs a windowed (non-headless) run:
##   Godot --path . res://tests/phase3_screenshot.tscn

func _ready():
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	for i in 10:
		await get_tree().process_frame
	var img = get_viewport().get_texture().get_image()
	img.save_png("res://tests/out_phase3.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
