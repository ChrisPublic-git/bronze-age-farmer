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
	var species_seen := {}
	for t in trees:
		var cell = water.local_to_map(water.to_local(t.global_position))
		var is_ground = grass.get_cell_source_id(cell) != -1 or tilled.get_cell_source_id(cell) != -1
		var sid = water.get_cell_source_id(cell)
		if not is_ground and (sid == 3 or sid == 5):
			on_water += 1
		if grass.get_cell_source_id(cell) == -1:
			off_grass += 1
		species_seen[t.species] = species_seen.get(t.species, 0) + 1

	check(trees.size() > 400, "the woods are vast (>400 trees, got %d)" % trees.size())
	check(on_water == 0, "no tree stands in open water (%d did)" % on_water)
	check(off_grass == 0, "every tree stands on grass ground (%d off-grass)" % off_grass)
	check(species_seen.size() >= 4, "a real species mix (%d kinds)" % species_seen.size())
	# the mix must include both snow-capped (sheet) and bare (generated) winter
	# trees — species 3 and 4 are the bare ones in tree.gd
	var bare = species_seen.get(3, 0) + species_seen.get(4, 0)
	check(bare > 20, "bare trees are mixed into the winter woods (%d)" % bare)

	if failures == 0:
		print("FOREST SMOKE: PASS")
	else:
		print("FOREST SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
