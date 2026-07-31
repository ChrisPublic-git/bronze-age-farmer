extends Node

## Visual check: the ford — the one crossing in the river channel, with
## fen-lands on the far bank. Territory that did not exist an hour ago.
## Run: Godot --path . res://tests/world_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	player.global_position = Vector2(2112, 968)
	player.get_node("Camera").reset_smoothing()

	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_world.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
