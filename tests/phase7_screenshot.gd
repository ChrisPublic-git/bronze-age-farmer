extends Node

## Visual check for Phase 7: dusk tint (CanvasModulate), token board with
## items, and the carved-wood dialogue balloon mid-conversation.
## Run: Godot --path . res://tests/phase7_screenshot.tscn

func _ready():
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame

	DayNightCycle.game_minutes_per_real_second = 0.0
	DayNightCycle.total_minutes = 18.7 * 60.0
	DayNightCycle.advance_minutes(1)
	InventoryManager.add_item("timber", 7)
	InventoryManager.add_item("flint", 3)

	GameState.set_var("village_favor", 3)
	var text = FileAccess.get_file_as_string("res://dialogue/year1_winter/smith_intro.dialogue")
	var dialogue = DialogueManager.create_resource_from_text(text)
	var balloon = load("res://scenes/ui/dialogue_balloon.tscn").instantiate()
	add_child(balloon)
	balloon.start(dialogue, "start")

	await get_tree().create_timer(2.5).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_phase7.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
