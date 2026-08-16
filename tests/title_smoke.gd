extends Node

## Title screen smoke test — art/ambience wiring, pad focus, and Continue's
## enabled state following the existence of a banked fire. (The actual scene change is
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

	check(title.get_node("Menu/Continue").visible, "Continue keeps its painted-menu layout slot")
	check(title.get_node("Menu/Continue").disabled != SaveManager.has_save(), "Continue follows the banked fire")
	check(title.get_node("Menu/Begin").has_focus(), "pad focus starts on Begin")
	check(title.get_node("Menu/Begin").pressed.get_connections().size() >= 1, "Begin is wired")
	check(title.get_node("Menu/Continue").pressed.get_connections().size() >= 1, "Continue is wired")
	check(title.get_node("Menu/Quit").pressed.get_connections().size() >= 1, "Quit is wired")
	check(title.has_node("Smoke"), "title has drifting smoke")
	check(title.has_node("Fire"), "title has animated chunky fire")
	check(title.has_node("TitleCrickets"), "title has cricket ambience")
	check(ResourceLoader.exists("res://assets/ui/title/title_backdrop.png"), "approved title art is referenced")
	check(ResourceLoader.exists("res://assets/ui/intro/long_winter.png"), "approved winter intro art is referenced")

	if failures == 0:
		print("TITLE SMOKE: PASS")
	else:
		print("TITLE SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
