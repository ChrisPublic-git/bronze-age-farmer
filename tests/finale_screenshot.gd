extends Node

## Visual check: the epilogue's dig, mid-slide.
## Run: Godot --path . res://tests/finale_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("chapter", "year3_fall")
	GameState.set_var("sword_forged", 1)
	GameState.set_var("fraud_revealed", 1)
	GameState.set_var("ending_choice", 1)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	GameState.set_var("valley_answered", 1)
	await get_tree().create_timer(2.4).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_finale.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
