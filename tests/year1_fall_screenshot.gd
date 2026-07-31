extends Node

## Visual check: the harvest festival fire over the fall meadow.
## Run: Godot --path . res://tests/year1_fall_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("chapter", "year1_fall")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0
	DayNightCycle.total_minutes = 19.2 * 60.0
	DayNightCycle.advance_minutes(1)

	GameState.set_var("festival_started", 1)
	await get_tree().create_timer(1.3).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year1_fall.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
