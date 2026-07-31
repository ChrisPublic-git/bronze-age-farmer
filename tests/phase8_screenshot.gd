extends Node

## Visual check for Phase 8: Elder Mara conversation in the winter meadow.
## Run: Godot --path . res://tests/phase8_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var elder = nature.get_node("ElderMara")
	player.global_position = elder.global_position + Vector2(-20, 12)
	elder.open_dialogue()

	await get_tree().create_timer(2.4).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_phase8.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
