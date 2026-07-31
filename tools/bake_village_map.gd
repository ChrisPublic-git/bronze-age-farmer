extends SceneTree

## One-time bake: paints the village terrain INTO game.tscn's TileMapLayers
## so the map becomes hand-editable in the Godot editor (paint tools,
## terrain autotiling, scene tiles). After this bake, game.gd no longer
## paints ground at runtime — edit the map by opening game.tscn and
## painting; re-running this script REGENERATES the demo layout (careful:
## it overwrites hand edits).
## Run: Godot --headless --path . -s tools/bake_village_map.gd

const MAP_W = 24
const MAP_H = 14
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

	var rng = RandomNumberGenerator.new()
	rng.seed = 1200  # fixed seed: bake is reproducible

	for y in MAP_H:
		for x in MAP_W:
			water.set_cell(Vector2i(x, y), SRC_WATER, Vector2i(0, 0))
			if x >= 2 and x < MAP_W - 2 and y >= 2 and y < MAP_H - 2:
				grass.set_cell(Vector2i(x, y), SRC_GRASS, GRASS_TILES[rng.randi_range(0, GRASS_TILES.size() - 1)])

	for x in range(4, 16):
		grass.set_cell(Vector2i(x, 7), SRC_GRASS, SLAB_TILES[rng.randi_range(0, SLAB_TILES.size() - 1)])

	var field = []
	for y in range(4, 7):
		for x in range(6, 11):
			field.append(Vector2i(x, y))
	tilled.set_cells_terrain_connect(field, 0, 0)

	var packed = PackedScene.new()
	if packed.pack(game) == OK and ResourceSaver.save(packed, "res://game/game.tscn") == OK:
		print("MAP BAKE: DONE")
		quit(0)
	else:
		push_error("MAP BAKE FAILED")
		quit(1)
