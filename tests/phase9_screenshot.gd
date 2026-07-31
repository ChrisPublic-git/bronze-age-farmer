extends Node

## Visual check: the slice at rest — hand token on the board, stores
## tallied, a save-fire banked by the hut.
## Run: Godot --path . res://tests/phase9_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	InventoryManager.add_item("emmer", 4)
	InventoryManager.add_item("dried_emmer", 3)
	InventoryManager.add_item("timber", 2)
	ToolManager.select_tool(DataTypes.Tools.AXE)

	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	player.global_position = nature.get_node("HearthFire").global_position + Vector2(14, 8)

	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_phase9.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
