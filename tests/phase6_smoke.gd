extends Node

## Phase 6 smoke test — NPC wandering via NavigationAgent2D and the bear's
## aggro layer. Run: Godot --headless --path . res://tests/phase6_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE6 SMOKE: PASS")
	else:
		print("PHASE6 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(45.0).timeout.connect(func():
		print("PHASE6 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var goat = nature.get_node("Goat1")
	var goat_machine = goat.get_node("StateMachine")
	var bear = nature.get_node("Bear")
	var bear_machine = bear.get_node("StateMachine")
	await get_tree().physics_frame
	await get_tree().physics_frame

	check(goat_machine.current_node_state_name == "idle", "goat starts in Idle")

	# --- wander: random pause, then navigate somewhere ---
	var start_pos = goat.global_position
	var wandered = false
	var moved = false
	for i in 600:
		await get_tree().physics_frame
		if goat_machine.current_node_state_name == "wander":
			wandered = true
		if goat.global_position.distance_to(start_pos) > 8.0:
			moved = true
		if wandered and moved:
			break
	check(wandered, "goat enters Wander after its randomized pause")
	check(moved, "goat travels via the navigation map")

	# --- bear aggro ---
	player.global_position = bear.global_position + Vector2(50, 0)
	var chased = false
	for i in 60:
		await get_tree().physics_frame
		if bear_machine.current_node_state_name == "chase":
			chased = true
			break
	check(chased, "bear detects the player and enters Chase")

	var d0 = bear.global_position.distance_to(player.global_position)
	for i in 60:
		await get_tree().physics_frame
	var d1 = bear.global_position.distance_to(player.global_position)
	check(d1 < d0, "bear closes distance while chasing (%.0f -> %.0f)" % [d0, d1])

	# --- disengage ---
	player.global_position = bear.global_position + Vector2(400, 0)
	var disengaged = false
	for i in 120:
		await get_tree().physics_frame
		if bear_machine.current_node_state_name != "chase":
			disengaged = true
			break
	check(disengaged, "bear disengages when the player escapes")

	_finish()
