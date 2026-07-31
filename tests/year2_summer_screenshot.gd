extends Node

## Visual check: the Smith at the crucible, Year 2 Summer.
## Run: Godot --path . res://tests/year2_summer_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("forge_lit", 1)
	GameState.set_var("chapter", "year2_summer")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var smith = nature.get_node("SmithNPC")
	player.global_position = smith.global_position + Vector2(18, 12)
	smith.open_dialogue()

	await get_tree().create_timer(2.4).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year2_summer.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
