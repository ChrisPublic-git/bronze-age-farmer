extends Node

## Visual check: the war games in the meadow — prompt up, children ready.
## Run: Godot --path . res://tests/year3_summer_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("horn_received", 1)
	GameState.set_var("chapter", "year3_summer")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	player.global_position = Vector2(300, 280)
	GameState.set_var("war_games_started", 1)

	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year3_summer.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
