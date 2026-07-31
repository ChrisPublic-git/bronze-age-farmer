extends Node

## Touch controls smoke test — the on-screen pad exists in-game, every
## button maps to a real input action, and the layer hides during dialogue.
## Run: Godot --headless --path <abs> res://tests/touch_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _ready():
	get_tree().create_timer(30.0).timeout.connect(func():
		print("TOUCH SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	var touch = game.get_node_or_null("TouchControls")
	check(touch != null, "the touch layer is present in-game")

	var by_action := {}
	for b in touch.get_children():
		if b is TouchScreenButton:
			by_action[str(b.action)] = b
	for action in ["move_up", "move_down", "move_left", "move_right", "hit", "interact", "cycle_tool"]:
		check(by_action.has(action), "a touch button drives '%s'" % action)
		check(InputMap.has_action(action), "input action '%s' exists" % action)
		if by_action.has(action):
			check(by_action[action].shape != null, "'%s' button has a touch shape" % action)

	# hides while a conversation is open so choices stay tappable
	touch.force_show = true
	var balloon = load("res://scenes/ui/dialogue_balloon.tscn").instantiate()
	balloon.add_to_group("dialogue_balloon")
	add_child(balloon)
	await get_tree().process_frame
	check(not touch.visible, "touch pad hides during dialogue")
	balloon.free()
	await get_tree().process_frame
	check(touch.visible, "touch pad returns after dialogue")

	if failures == 0:
		print("TOUCH SMOKE: PASS")
	else:
		print("TOUCH SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
