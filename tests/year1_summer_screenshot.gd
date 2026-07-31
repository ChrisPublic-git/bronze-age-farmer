extends Node

## Visual check: the bellows minigame flame over the summer meadow.
## Run: Godot --path . res://tests/year1_summer_screenshot.tscn

func _ready():
	GameState.set_var("father_died", 1)
	GameState.set_var("chieftain", 1)
	GameState.set_var("smith_quest_done", 1)
	GameState.set_var("chapter", "year1_summer")
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	DayNightCycle.game_minutes_per_real_second = 0.0

	GameState.set_var("bellows_started", 1)
	await get_tree().process_frame
	await get_tree().process_frame
	var minigame = game.get_node("Chapter").minigame
	if minigame:
		minigame.decay = 0.0
		minigame.pump()
		minigame.pump()

	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_year1_summer.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
