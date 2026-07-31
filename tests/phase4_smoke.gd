extends Node

## Phase 4 smoke test — player movement, state transitions, tool states,
## and the canopy shader global. Run headless:
##   Godot --headless --path . res://tests/phase4_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _ready():
	# Watchdog: a crashed check must never leave the process hanging.
	get_tree().create_timer(20.0).timeout.connect(func():
		print("PHASE4 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var player = game.get_node("Nature/Player")
	var machine = player.get_node("StateMachine")
	await get_tree().physics_frame
	await get_tree().physics_frame

	check(machine.current_node_state_name == "idle", "starts in Idle")
	check(player.sprite.animation == "idle_down", "idle faces down by default")

	var start_x = player.global_position.x
	Input.action_press("move_right")
	for i in 12:
		await get_tree().physics_frame
	check(machine.current_node_state_name == "walk", "movement input enters Walk")
	check(player.global_position.x > start_x + 4.0, "move_and_slide displaces player")
	check(player.sprite.animation == "walk_side" and not player.sprite.flip_h, "side walk anim, facing right")
	Input.action_release("move_right")
	for i in 4:
		await get_tree().physics_frame
	check(machine.current_node_state_name == "idle", "returns to Idle when input stops")

	var uniform_pos = RenderingServer.global_shader_parameter_get("player_world_position")
	if uniform_pos == null:
		# Headless uses the dummy RenderingServer; verified in windowed runs.
		print("NOTE: shader globals unavailable headless, uniform check skipped")
	else:
		check(uniform_pos.distance_to(player.global_position) < 1.0, "player_world_position global tracks player")

	ToolManager.select_tool(DataTypes.Tools.AXE)
	Input.action_press("hit")
	for i in 3:
		await get_tree().physics_frame
	Input.action_release("hit")
	check(machine.current_node_state_name == "chop", "hit press with Axe enters Chop")
	check(player.hit_component.current_tool == DataTypes.Tools.AXE, "HitComponent carries the state's tool")
	check(not player.hit_shape.disabled, "hit shape enabled during swing")

	for i in 45:
		await get_tree().physics_frame
	check(machine.current_node_state_name == "idle", "returns to Idle after swing")
	check(player.hit_shape.disabled, "hit shape disabled after swing")
	ToolManager.select_tool(DataTypes.Tools.NONE)

	if failures == 0:
		print("PHASE4 SMOKE: PASS")
	else:
		print("PHASE4 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
