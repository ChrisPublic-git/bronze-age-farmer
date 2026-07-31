extends Node

## Verifies the dialogue preview harness LOGIC headlessly (the visual balloon
## needs a window, which the user runs in their editor; the pieces below are
## what make it work). Run: Godot --headless --path <abs> res://tests/dialogue_preview_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _ready():
	get_tree().create_timer(30.0).timeout.connect(func():
		print("PREVIEW SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var harness = load("res://tools/dialogue_preview.gd").new()
	add_child(harness)
	await get_tree().process_frame

	# scans the whole dialogue tree
	var files = harness.scan_dialogue_files()
	check(files.size() >= 30, "finds the conversation files (%d)" % files.size())
	check(files.any(func(p): return p.ends_with("smith_intro.dialogue")), "includes known files")

	# lists a file's titles (start is always offered)
	var titles = harness.titles_in("res://dialogue/year1_winter/smith_intro.dialogue")
	check(titles.has("start"), "offers the implicit 'start' title")

	# builds a real DialogueResource from a file
	var resource = harness.build_resource("res://dialogue/year1_winter/smith_intro.dialogue")
	check(resource != null, "compiles a file into a DialogueResource")

	# applies preview flags to GameState
	harness.apply_flags({"affinity_smith": 7, "village_favor": 2})
	check(GameState.get_var("affinity_smith") == 7 and GameState.get_var("village_favor") == 2, "preview flags reach GameState")

	# play() spawns the real balloon from the chosen title/flags
	harness.play("res://dialogue/year1_winter/smith_intro.dialogue", "start", {"village_favor": 3})
	await get_tree().process_frame
	check(get_tree().get_first_node_in_group("dialogue_balloon") != null, "Play launches the real balloon")

	if failures == 0:
		print("PREVIEW SMOKE: PASS")
	else:
		print("PREVIEW SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
