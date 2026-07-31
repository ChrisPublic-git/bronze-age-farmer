extends Node

## Visual check: the false collectors working their con on the river road.
## Run: Godot --path . res://tests/year1_spring_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("chapter", "year1_spring")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var collector = nature.get_node("FalseCollector")
	player.global_position = collector.global_position + Vector2(-18, 14)
	collector.open_dialogue()

	await get_tree().create_timer(2.6).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year1_spring.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
