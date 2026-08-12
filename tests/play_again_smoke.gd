extends Node

## Play Again screen smoke test — wiring/focus (same convention as
## title_smoke.gd: the actual scene change is exercised manually/visually,
## since change_scene would free this test's root), plus
## GameState.reset_for_new_game(), the thing that makes replaying within the
## same running process actually start over instead of resuming mid-story.
## Run: Godot --headless --path . res://tests/play_again_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _ready():
	get_tree().create_timer(20.0).timeout.connect(func():
		print("PLAY AGAIN SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var screen = load("res://scenes/ui/play_again_screen.tscn").instantiate()
	add_child(screen)
	await get_tree().physics_frame
	await get_tree().physics_frame

	check(screen.get_node("Menu/PlayAgain").has_focus(), "pad focus starts on Play Again")
	check(screen.get_node("Menu/PlayAgain").pressed.get_connections().size() >= 1, "Play Again is wired")
	check(screen.get_node("Menu/Quit").pressed.get_connections().size() >= 1, "Quit is wired")

	# --- reset_for_new_game() actually clears everything a completed
	# playthrough would have left behind ---
	GameState.set_var("chapter", "year3_fall")
	GameState.set_var("valley_answered", 1)
	GameState.wind = Vector2(40, 10)
	InventoryManager.add_item("bronze_sickle", 1)
	ToolManager.select_tool(DataTypes.Tools.AXE)
	DayNightCycle.day = 42
	DayNightCycle.season_index = 3
	Hunger.satiety = 0.1
	Hunger.calories = 0.2
	Weather.active = true

	GameState.reset_for_new_game()

	check(GameState.get_var("chapter") == 0, "chapter flag is cleared (get_var defaults missing keys to 0)")
	check(GameState.get_var("valley_answered") == 0, "story flags are cleared")
	check(GameState.wind == Vector2.ZERO, "ambient wind is cleared")
	check(InventoryManager.count("bronze_sickle") == 0, "inventory is cleared")
	check(ToolManager.selected_tool == DataTypes.Tools.NONE, "the hand is empty")
	check(DayNightCycle.day == 0, "the clock restarts at day 0")
	check(DayNightCycle.season_index == 0, "the clock restarts in winter")
	check(Hunger.satiety > 0.5 and Hunger.calories > 0.5, "hunger restarts fed")
	check(not Weather.active, "no storm carries over into the new game")

	if failures == 0:
		print("PLAY AGAIN SMOKE: PASS")
	else:
		print("PLAY AGAIN SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
