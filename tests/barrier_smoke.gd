extends Node

## Natural-barrier mechanism smoke test. A barrier is any painted cell on the
## "Barrier" TileMapLayer (mountain/ocean/desert/river all share it). Unlike
## deep water it is HARD: the chieftain is stopped too. Verified headless.
## Run: Godot --headless --path . res://tests/barrier_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("BARRIER SMOKE: PASS")
	else:
		print("BARRIER SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("BARRIER SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1))
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var barrier = game.get_node("Barrier")
	var grass = game.get_node("Grass")
	var nature = game.get_node("Nature")
	var player = game.get_node("Nature/Player")
	check(barrier != null, "the Barrier layer exists in the world scene")

	# --- paint a tall impassable wall one tile east of a dry grass tile.
	#     (A single cell would be correctly walked around — real barriers, a
	#     mountain range or coastline, are large contiguous regions.) ---
	var g0 = grass.get_used_cells()[0]
	var wall = g0 + Vector2i(1, 0)
	for dy in range(-6, 7):
		barrier.set_cell(g0 + Vector2i(1, dy), game.SRC_WATER, Vector2i(0, 0))  # art source is irrelevant
	var layers = BarrierTerrain.find_layers(nature)
	var wall_pos = barrier.map_to_local(wall)
	var g0_pos = grass.map_to_local(g0)

	# --- detection: painted cell reads as barrier, bare land does not ---
	check(BarrierTerrain.is_barrier(layers, wall_pos), "a painted cell reads as a barrier")
	check(not BarrierTerrain.is_barrier(layers, g0_pos), "bare land is not a barrier")

	# --- the velocity gate: a heading straight into the wall deflects, and a
	#     mover already clear of it is untouched ---
	var near_wall = wall_pos - Vector2(20, 0)  # just west of the wall's left edge
	var into = Vector2.RIGHT * 70.0
	var gated = BarrierTerrain.block(layers, near_wall, into)
	check(gated != into, "a heading into a barrier is deflected off it")
	check(not BarrierTerrain.is_barrier(layers, near_wall + gated.normalized() * 10.0),
		"the deflected heading clears the barrier face")
	check(BarrierTerrain.block(layers, g0_pos, into) == into,
		"a mover a full tile clear is not deflected early")
	var away = Vector2.LEFT * 70.0
	check(BarrierTerrain.block(layers, near_wall, away) == away, "a heading away is left alone")

	# --- the chieftain is bound by it too (unlike deep water, which he swims).
	#     Start him one tile west of the wall so he must cross into it. ---
	player.global_position = wall_pos - Vector2(28, 0)
	await get_tree().physics_frame
	Input.action_press("move_right")
	var breached = false
	for i in 60:
		await get_tree().physics_frame
		if BarrierTerrain.is_barrier(layers, player.global_position):
			breached = true
	Input.action_release("move_right")
	check(not breached, "the player cannot walk across a natural barrier")
	check(player.global_position.x < wall_pos.x - 8.0, "the player is held on the near side of the wall")

	# --- and so is wildlife driven straight at it (shared BarrierTerrain) ---
	var goat = load("res://scenes/npcs/goat.tscn").instantiate()
	nature.add_child(goat)
	goat.global_position = g0_pos
	await get_tree().physics_frame
	var goat_breached = false
	for i in 40:
		goat._on_velocity_computed(Vector2.RIGHT * goat.speed)
		await get_tree().physics_frame
		if BarrierTerrain.is_barrier(layers, goat.global_position):
			goat_breached = true
	check(not goat_breached, "a goat driven at a barrier steers along its face instead")

	_finish()
