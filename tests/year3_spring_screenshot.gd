extends Node

## Visual check: the deep-woods clearing — Old Mr. Brown between the player
## and the sky-stone.
## Run: Godot --path . res://tests/year3_spring_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("sky_iron_pledged", 1)
	GameState.set_var("chapter", "year3_spring")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	GameState.set_var("expedition_started", 1)
	await get_tree().process_frame
	await get_tree().process_frame

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	player.global_position = Vector2(470, 170)
	player.player_direction = Vector2.RIGHT

	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year3_spring.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
