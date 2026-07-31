extends Node

## Visual check: the lake envoy on the road as the passes close.
## Run: Godot --path . res://tests/year2_fall_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("tin_rumor", 1)
	GameState.set_var("chapter", "year2_fall")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0
	DayNightCycle.total_minutes = 17.5 * 60.0
	DayNightCycle.advance_minutes(1)

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var envoy = nature.get_node("LakeEnvoy")
	player.global_position = envoy.global_position + Vector2(-18, 12)
	envoy.open_dialogue()

	await get_tree().create_timer(2.6).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year2_fall.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
