extends Node

## Forest spawner smoke test — vast, mixed, and only where it should be.
## Verifies the deterministic woods fill the wilds with a real species mix and
## never land on water or off the grass. (The village keeps a few intentional
## demo trees, so village/farm placement is not asserted here.)
## Run: Godot --headless --path . res://tests/forest_smoke.tscn

var failures = 0
func check(c, m):
	if not c:
		failures += 1
		push_error("FAIL: " + m)

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("FOREST SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1))
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	for i in 4:
		await get_tree().physics_frame
	var trees = get_tree().get_nodes_in_group("tree")
	var water = game.get_node("Water")
	var grass = game.get_node("Grass")
	var tilled = game.get_node("TilledDirt")

	var on_water = 0
	var off_grass = 0
	for t in trees:
		var cell = water.local_to_map(water.to_local(t.global_position))
		var is_ground = grass.get_cell_source_id(cell) != -1 or tilled.get_cell_source_id(cell) != -1
		var sid = water.get_cell_source_id(cell)
		if not is_ground and (sid == 3 or sid == 5):
			on_water += 1
		if grass.get_cell_source_id(cell) == -1:
			off_grass += 1

	check(trees.size() > 400, "the woods are vast (>400 trees, got %d)" % trees.size())
	check(on_water == 0, "no tree stands in open water (%d did)" % on_water)
	check(off_grass == 0, "every tree stands on grass ground (%d off-grass)" % off_grass)
	# a winter tree shows its leafless canopy by default (the game opens in winter)
	# the game opens in winter, so every tree wears a winter canopy — either the
	# bare or the snow-laden variant — and both variants must actually appear
	var bare := load("res://assets/objects/placeholder/tree_canopy_winter.png")
	var snow := load("res://assets/objects/placeholder/tree_canopy_winter_snow.png")
	var seen := {}
	var non_winter = 0
	for t in trees:
		var tex = (t as Node).get_node("Canopy").texture
		if tex == bare or tex == snow:
			seen[tex] = true
		else:
			non_winter += 1
	check(non_winter == 0, "every tree opens in a winter canopy (%d were not)" % non_winter)
	check(seen.size() == 2, "the winter woods mix bare AND snowy trees (%d variants)" % seen.size())

	if failures == 0:
		print("FOREST SMOKE: PASS")
	else:
		print("FOREST SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
