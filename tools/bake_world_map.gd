extends SceneTree

## Bakes the ENORMOUS world into game.tscn (supersedes bake_village_map).
## ~30 screens of terrain: the home village unchanged at its original
## coordinates (top-west), deep woods rolling east, a river channel with a
## single ford (the threshold to the fens — crossings stay deliberate),
## marsh-speckled fen-lands beyond, open meadows south. Fixed seed;
## OVERWRITES hand edits — after this bake, paint in the editor.
## Run: Godot --headless --path . -s tools/bake_world_map.gd

const W = 96
const H = 64
const SRC_GRASS = 0
const SRC_TILLED = 2
const SRC_WATER = 3

const GRASS_TILES = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
]
const SLAB_TILES = [Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(1, 5)]

func _init():
	var game = load("res://game/game.tscn").instantiate()
	var water = game.get_node("Water")
	var grass = game.get_node("Grass")
	var tilled = game.get_node("TilledDirt")
	water.clear()
	grass.clear()
	tilled.clear()

	var rng = RandomNumberGenerator.new()
	rng.seed = 1200

	# 1) the river-plain: water under everything
	for y in H:
		for x in W:
			water.set_cell(Vector2i(x, y), SRC_WATER, Vector2i(0, 0))

	# 2) the land, minus the border ring and the river channel
	for y in range(2, H - 2):
		for x in range(2, W - 2):
			if _is_river(x, y):
				continue
			grass.set_cell(Vector2i(x, y), SRC_GRASS, GRASS_TILES[rng.randi_range(0, GRASS_TILES.size() - 1)])

	# 3) fen-lands east of the river: marsh speckle
	for y in range(20, H - 4):
		for x in range(72, W - 2):
			if rng.randf() < 0.12:
				grass.erase_cell(Vector2i(x, y))

	# 4) the village slab path, and the long road east to the ford
	for x in range(4, 16):
		grass.set_cell(Vector2i(x, 7), SRC_GRASS, SLAB_TILES[rng.randi_range(0, SLAB_TILES.size() - 1)])
	var road_x = 22
	while road_x < 63:
		grass.set_cell(Vector2i(road_x, 8), SRC_GRASS, SLAB_TILES[rng.randi_range(0, SLAB_TILES.size() - 1)])
		road_x += rng.randi_range(1, 3)

	# 5) the tilled field, exactly where it has always been
	var field = []
	for y in range(4, 7):
		for x in range(6, 11):
			field.append(Vector2i(x, y))
	tilled.set_cells_terrain_connect(field, 0, 0)

	var packed = PackedScene.new()
	if packed.pack(game) == OK and ResourceSaver.save(packed, "res://game/game.tscn") == OK:
		print("WORLD BAKE: DONE")
		quit(0)
	else:
		push_error("WORLD BAKE FAILED")
		quit(1)

## North-south channel near x=66, meandering gently; one ford at rows 29-31.
func _is_river(x, y):
	if y >= 29 and y <= 31:
		return false
	var center = 66 + int(3.0 * sin(y * 0.15))
	return abs(x - center) <= 2
