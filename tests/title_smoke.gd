extends Node

## Title screen smoke test — wiring, pad focus, and Continue's visibility
## following the existence of a banked fire. (The actual scene change is
## exercised manually/visually: change_scene would free this test's root.)
## Run: Godot --headless --path . res://tests/title_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _ready():
	get_tree().create_timer(30.0).timeout.connect(func():
		print("TITLE SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var title = load("res://scenes/ui/title_screen.tscn").instantiate()
	add_child(title)
	await get_tree().physics_frame
	await get_tree().physics_frame

	check(title.get_node("Menu/Continue").visible == SaveManager.has_save(), "Continue follows the banked fire")
	check(title.get_node("Menu/Begin").has_focus(), "pad focus starts on Begin")
	check(title.get_node("Menu/Begin").pressed.get_connections().size() >= 1, "Begin is wired")
	check(title.get_node("Menu/Continue").pressed.get_connections().size() >= 1, "Continue is wired")
	check(title.get_node("Menu/Quit").pressed.get_connections().size() >= 1, "Quit is wired")

	if failures == 0:
		print("TITLE SMOKE: PASS")
	else:
		print("TITLE SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
