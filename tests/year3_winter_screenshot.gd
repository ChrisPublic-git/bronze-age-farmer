extends Node

## Visual check: the Smith making the case for sky-iron, Y3 Winter night.
## Run: Godot --path . res://tests/year3_winter_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("meteor_fallen", 1)
	GameState.set_var("chapter", "year3_winter")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0
	DayNightCycle.total_minutes = 20.5 * 60.0
	DayNightCycle.advance_minutes(1)

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var smith = nature.get_node("SmithNPC")
	player.global_position = smith.global_position + Vector2(18, 12)
	smith.open_dialogue()

	await get_tree().create_timer(2.6).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year3_winter.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
