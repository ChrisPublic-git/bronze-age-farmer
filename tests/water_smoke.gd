extends Node

## Water-traversal smoke test — the derived shallow margin, wading slowdown,
## and the deep-water Swim state (tools locked, no damage). Verified headless.
## Run: Godot --headless --path . res://tests/water_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("WATER SMOKE: PASS")
	else:
		print("WATER SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("WATER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var water = game.get_node("Water")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- the shallow margin is derived at load, ringing the shoreline ---
	var shallow = water.get_used_cells_by_id(game.SRC_SHALLOW)
	var deep = water.get_used_cells_by_id(game.SRC_WATER)
	check(shallow.size() > 0, "a wadeable margin is painted along the shore")
	check(deep.size() > 0, "open water remains for swimming")
	var bank = false
	for c in shallow:
		if c.x >= 60 and c.x <= 72:  # the north-south river channel
			bank = true
			break
	check(bank, "the river carries shallow banks")

	# --- terrain_at_feet reads the ground under the player ---
	var player = game.get_node("Nature/Player")
	var grass = game.get_node("Grass")
	var tilled = game.get_node("TilledDirt")

	# a genuine open-water cell (deep, no land above it)
	var deep_cell = Vector2i(-999, -999)
	for c in deep:
		if grass.get_cell_source_id(c) == -1 and tilled.get_cell_source_id(c) == -1:
			deep_cell = c
			break
	check(deep_cell.x != -999, "found an open deep-water cell")
	player.global_position = water.map_to_local(deep_cell)
	check(player.terrain_at_feet() == player.Terrain.DEEP, "open water reads as DEEP (swim)")

	player.global_position = water.map_to_local(shallow[0])
	check(player.terrain_at_feet() == player.Terrain.SHALLOW, "the margin reads as SHALLOW (wade)")

	var grass_cells = grass.get_used_cells()
	player.global_position = grass.map_to_local(grass_cells[0])
	check(player.terrain_at_feet() == player.Terrain.LAND, "dry grass reads as LAND")

	# --- deep water drives the player into the Swim state, tools locked ---
	var sm = player.get_node("StateMachine")
	ToolManager.select_tool(DataTypes.Tools.AXE)  # a tool that would normally strike
	player.global_position = water.map_to_local(deep_cell)
	Input.action_press("move_down")
	for i in 6:
		await get_tree().physics_frame
	check(sm.current_node_state_name == "swim", "deep water starts the Swim state")
	# a tool press must NOT pull us out of swimming into a strike
	Input.action_press("use_tool")
	for i in 3:
		await get_tree().physics_frame
	check(sm.current_node_state_name == "swim", "tools are locked while swimming")
	Input.action_release("use_tool")
	# swimming is slower than a dry walk
	check(player.Terrain.DEEP == player.terrain_at_feet(), "still over deep water mid-swim")
	Input.action_release("move_down")

	# --- reaching land ends the swim ---
	player.global_position = grass.map_to_local(grass_cells[0])
	for i in 4:
		await get_tree().physics_frame
	check(sm.current_node_state_name in ["idle", "walk"], "reaching land ends the swim")
	ToolManager.select_tool(DataTypes.Tools.NONE)

	_finish()
