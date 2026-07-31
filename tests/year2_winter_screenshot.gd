extends Node

## Visual check: the wall-gate crossing decision in Year 2 Winter.
## Run: Godot --path . res://tests/year2_winter_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("chapter", "year2_winter")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0
	InventoryManager.add_item("dried_emmer", 3)

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var gate = nature.get_node("WallGate")
	player.global_position = gate.global_position + Vector2(-18, 12)
	gate.open_dialogue()

	await get_tree().create_timer(2.6).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year2_winter.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
