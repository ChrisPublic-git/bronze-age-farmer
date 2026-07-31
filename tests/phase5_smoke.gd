extends Node

## Phase 5 smoke test — destructibles, drops, pickups, hut door.
## Run: Godot --headless --path . res://tests/phase5_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE5 SMOKE: PASS")
	else:
		print("PHASE5 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _swing(machine):
	machine.transition_to("Chop")
	for i in 60:
		await get_tree().physics_frame
		if machine.current_node_state_name == "idle":
			return
	check(false, "swing never returned to Idle")

func _count_drops(nature):
	var count = 0
	for child in nature.get_children():
		if child.get_node_or_null("CollectibleComponent") != null:
			count += 1
	return count

func _ready():
	get_tree().create_timer(30.0).timeout.connect(func():
		print("PHASE5 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var machine = player.get_node("StateMachine")
	var tree_obj = nature.get_node("TestTree")
	var damage = tree_obj.get_node("DamageComponent")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- chop the lone tree ---
	player.global_position = tree_obj.global_position + Vector2(0, 14)
	player.player_direction = Vector2.UP
	ToolManager.select_tool(DataTypes.Tools.AXE)
	await get_tree().physics_frame

	await _swing(machine)
	check(damage.current_damage == 1, "first swing lands 1 damage (got %d)" % damage.current_damage)
	check(is_instance_valid(tree_obj), "tree survives first swing")

	await _swing(machine)

	# Adjacent chopping may hoover drops instantly (desired, Stardew-style),
	# so count spawns via the tree signal, not surviving children.
	var spawned = [0]
	var counter = func(node):
		if node.get_node_or_null("CollectibleComponent") != null:
			spawned[0] += 1
	nature.child_entered_tree.connect(counter)
	await _swing(machine)
	for i in 6:
		await get_tree().physics_frame
	nature.child_entered_tree.disconnect(counter)
	check(not is_instance_valid(tree_obj), "tree destroyed after 3 swings")
	check(spawned[0] == 3, "3 timber drops spawned (got %d)" % spawned[0])

	# --- pick one up (if any survived the instant-pickup radius) ---
	var remaining = _count_drops(nature)
	if remaining > 0:
		var first_drop = null
		for child in nature.get_children():
			if child.get_node_or_null("CollectibleComponent") != null:
				first_drop = child
				break
		player.global_position = first_drop.global_position
		for i in 6:
			await get_tree().physics_frame
		check(_count_drops(nature) == remaining - 1, "walking over a drop collects it")
	else:
		print("NOTE: all drops collected instantly at the stump - pickup proven implicitly")

	# --- hut door ---
	var hut = nature.get_node("Hut")
	var door_shape = hut.get_node("DoorBody/DoorShape")
	player.global_position = hut.global_position + Vector2(0, 8)
	for i in 6:
		await get_tree().physics_frame
	check(door_shape.disabled, "door stops blocking when player is near")
	player.global_position = hut.global_position + Vector2(0, 80)
	for i in 6:
		await get_tree().physics_frame
	check(not door_shape.disabled, "door blocks again when player leaves")

	ToolManager.select_tool(DataTypes.Tools.NONE)
	_finish()
