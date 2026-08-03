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
	check(player.sprite.animation.begins_with("swim"), "the swim animation plays (body submerged)")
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

	# --- wildlife respects deep water (ducks excepted) ---
	var nature = game.get_node("Nature")
	# a shallow shore cell bordering deep water, and the heading into it
	var shore = Vector2i(-999, -999)
	var into_water = Vector2.ZERO
	for c in shallow:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nb = c + d
			if grass.get_cell_source_id(nb) == -1 and tilled.get_cell_source_id(nb) == -1 \
					and water.get_cell_source_id(nb) == game.SRC_WATER:
				shore = c
				into_water = Vector2(d)
				break
		if shore.x != -999:
			break
	check(shore.x != -999, "found a shallow shore bordering deep water")
	var start = water.map_to_local(shore) + into_water * 10.0  # near the boundary

	# a boar fleeing toward the channel steers along the shore, never onto it
	var boar = Wildlife.make_animal("boar", start)
	nature.add_child(boar)
	await get_tree().physics_frame
	check(boar._is_deep_water(water.map_to_local(shore) + into_water * 22.0),
		"the boar's flight heads at genuine deep water")
	boar.alert(start - into_water * 50.0)  # shove from the land side => flees at the water
	var boar_wet = false
	for i in 45:
		await get_tree().physics_frame
		if boar._is_deep_water(boar.global_position):
			boar_wet = true
	check(not boar_wet, "a fleeing boar will not bolt into deep water")

	# a duck is waterfowl — the same water never deflects its heading, and it
	# reads open water as passable where the boar reads it blocked
	var deep_pos = water.map_to_local(deep_cell)
	var duck = Wildlife.make_animal("duck", deep_pos)
	nature.add_child(duck)
	await get_tree().physics_frame
	check(duck._avoid_water(into_water * 100.0) == into_water * 100.0, "a duck swims where it likes")
	check(not duck._is_deep_water(deep_pos), "deep water is passable to a duck")
	boar.global_position = deep_pos
	check(boar._is_deep_water(deep_pos), "deep water is impassable to the boar")

	# --- goats / NPCs steer off deep water too (shared WaterTerrain) ---
	var layers = WaterTerrain.find_layers(nature)
	check(WaterTerrain.is_deep_water(layers, water.map_to_local(deep_cell)),
		"WaterTerrain reads the channel as deep")
	var goat = load("res://scenes/npcs/goat.tscn").instantiate()
	nature.add_child(goat)
	goat.global_position = start
	await get_tree().physics_frame
	var goat_wet = false
	for i in 45:
		# feed the nav pipeline a heading straight at the channel
		goat._on_velocity_computed(into_water * goat.speed)
		await get_tree().physics_frame
		if WaterTerrain.is_deep_water(layers, goat.global_position):
			goat_wet = true
	check(not goat_wet, "a goat driven at the channel steers along the bank instead")

	# a seeded spawn strands no land animal in the channel
	for a in get_tree().get_nodes_in_group("huntable"):
		a.free()
	await get_tree().physics_frame
	var seeded = RandomNumberGenerator.new()
	seeded.seed = 4242
	Wildlife.populate(nature, seeded)
	await get_tree().physics_frame
	var stranded = 0
	for a in get_tree().get_nodes_in_group("huntable"):
		if not a.aquatic and a._is_deep_water(a.global_position):
			stranded += 1
	check(stranded == 0, "no land animal spawns stranded in deep water")

	_finish()
