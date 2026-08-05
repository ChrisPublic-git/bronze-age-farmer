extends SceneTree

## Additive map growth: extends the Water plane and Grass land NORTH and WEST
## into negative tile coordinates, so the camera bounds (derived from
## $Water.get_used_rect() in game.gd) gain room up/left. ONLY fills empty
## cells — existing hand-painted terrain, the village, the interior corner
## are all preserved. Safe to re-run.
##
## It edits ONLY the two TileMapLayer `tile_map_data` blocks by string-splicing
## the new base64 into the existing game.tscn text. It deliberately does NOT
## re-pack the whole scene: a full PackedScene.pack() round-trip silently drops
## node scripts that fail to compile at load time (game.gd, player.gd, ...),
## which corrupts the scene. Splicing leaves every script/node byte-identical.
##
## Run: Godot --headless --path . -s tools/grow_map.gd
## (Then --import and re-run smoke tests. Revert with: git checkout game/game.tscn)

const SCENE_PATH = "res://game/game.tscn"
const GROW_N = 48  # tiles added to the north
const GROW_W = 48  # tiles added to the west

# Match tools/bake_village_map.gd so new terrain is visually identical.
const SRC_GRASS = 0
const SRC_WATER = 3
const GRASS_TILES = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
]
const WATER_MARGIN = 2  # tiles of water frame between land and the map edge

func _init():
	var game = load(SCENE_PATH).instantiate()
	var water = game.get_node("Water")
	var grass = game.get_node("Grass")

	# Base64 of the data blocks exactly as they currently sit in the .tscn text.
	var water_old = Marshalls.raw_to_base64(water.tile_map_data)
	var grass_old = Marshalls.raw_to_base64(grass.tile_map_data)

	var wr = water.get_used_rect()
	var gr = grass.get_used_rect()
	var new_min = Vector2i(wr.position.x - GROW_W, wr.position.y - GROW_N)

	var rng = RandomNumberGenerator.new()
	rng.seed = 1200

	var added_water = 0
	var added_grass = 0

	# 1) Water plane over the whole expanded rectangle (empty cells only).
	for y in range(new_min.y, wr.end.y):
		for x in range(new_min.x, wr.end.x):
			var cell = Vector2i(x, y)
			if water.get_cell_source_id(cell) == -1:
				water.set_cell(cell, SRC_WATER, Vector2i(0, 0))
				added_water += 1

	# 2) Land: fill the new north/west strips, inset by WATER_MARGIN from the
	#    new outer edge, joining the existing grass on its old north/west sides.
	var land_min = new_min + Vector2i(WATER_MARGIN, WATER_MARGIN)
	for y in range(land_min.y, gr.end.y):
		for x in range(land_min.x, gr.end.x):
			var cell = Vector2i(x, y)
			if grass.get_cell_source_id(cell) == -1:
				grass.set_cell(cell, SRC_GRASS, GRASS_TILES[rng.randi_range(0, GRASS_TILES.size() - 1)])
				added_grass += 1

	var water_new = Marshalls.raw_to_base64(water.tile_map_data)
	var grass_new = Marshalls.raw_to_base64(grass.tile_map_data)

	# Splice the two data blocks into the original scene text, untouched elsewhere.
	var path = ProjectSettings.globalize_path(SCENE_PATH)
	var f = FileAccess.open(SCENE_PATH, FileAccess.READ)
	var text = f.get_as_text()
	f.close()

	if not text.contains(water_old) or not text.contains(grass_old):
		push_error("GROW: could not locate original data blocks in scene text — aborting")
		quit(1)
		return
	text = text.replace(water_old, water_new)
	text = text.replace(grass_old, grass_new)

	var out = FileAccess.open(SCENE_PATH, FileAccess.WRITE)
	out.store_string(text)
	out.close()

	print("GROW: +%d water, +%d grass. New water rect: %s -> %s" % [
		added_water, added_grass, new_min, water.get_used_rect()])
	print("GROW: SAVED (spliced tile_map_data only)")
	quit(0)
