extends Node

## Visual check: the raid mid-melee — militia charging on the horn's word.
## Run: Godot --path . res://tests/year3_fall_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("sword_forged", 1)
	GameState.set_var("chapter", "year3_fall")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	player.global_position = Vector2(300, 220)
	GameState.set_var("raid_started", 1)
	await get_tree().process_frame
	await get_tree().process_frame
	game.get_node("Chapter")._on_horn_call("attack")

	await get_tree().create_timer(1.4).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year3_fall.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
