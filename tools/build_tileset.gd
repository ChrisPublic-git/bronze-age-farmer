extends SceneTree

## Builds assets/tilesets/bronze_ground.tres programmatically — reproducible
## and avoids hand-editing terrain peering bits in .tres text.
## Run AFTER gen_placeholder_art.gd + --import:
##   Godot --headless --path . -s tools/build_tileset.gd
##
## Source ids: 0 = Cainos grass, 1 = Cainos stone ground, 2 = tilled dirt
## placeholder (terrain set 0), 3 = animated water placeholder,
## 5 = animated shallow-water placeholder (the wadeable margin).

const TILE = 32

func _init():
	var tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)

	tile_set.add_terrain_set()
	tile_set.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_SIDES)
	tile_set.add_terrain(0)
	tile_set.set_terrain_name(0, 0, "TilledDirt")
	tile_set.set_terrain_color(0, 0, Color("6b4f35"))

	tile_set.add_source(_atlas("res://assets/tilesets/cainos/TX Tileset Grass.png"), 0)
	tile_set.add_source(_atlas("res://assets/tilesets/cainos/TX Tileset Stone Ground.png"), 1)
	tile_set.add_source(_tilled_source(), 2)
	tile_set.add_source(_water_source(), 3)
	tile_set.add_source(_scenes_source(), 4)
	tile_set.add_source(_shallow_source(), 5)

	var err = ResourceSaver.save(tile_set, "res://assets/tilesets/bronze_ground.tres")
	if err == OK:
		print("TILESET BUILD: DONE")
		quit(0)
	else:
		push_error("TILESET BUILD FAILED: %s" % err)
		quit(1)

## Atlas source with a tile for every non-empty 32x32 cell.
func _atlas(path):
	var texture = load(path)
	var source = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	var img = texture.get_image()
	for ty in img.get_height() / TILE:
		for tx in img.get_width() / TILE:
			if _region_used(img, tx, ty):
				source.create_tile(Vector2i(tx, ty))
	return source

func _region_used(img, tx, ty):
	for y in TILE:
		for x in TILE:
			if img.get_pixel(tx * TILE + x, ty * TILE + y).a > 0.05:
				return true
	return false

## 16-tile blob; atlas index encodes neighbors (N=1, E=2, S=4, W=8) — must
## match the layout drawn by gen_placeholder_art.gd.
func _tilled_source():
	var source = TileSetAtlasSource.new()
	source.texture = load("res://assets/tilesets/placeholder/tilled_dirt_atlas.png")
	source.texture_region_size = Vector2i(TILE, TILE)
	for i in 16:
		var coords = Vector2i(i % 4, i >> 2)
		source.create_tile(coords)
		var data = source.get_tile_data(coords, 0)
		data.terrain_set = 0
		data.terrain = 0
		if i & 1:
			data.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_SIDE, 0)
		if i & 2:
			data.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_RIGHT_SIDE, 0)
		if i & 4:
			data.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, 0)
		if i & 8:
			data.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_LEFT_SIDE, 0)
	return source

## Scenes Collection so trees/huts are paintable in the editor (brief spec);
## the Phase 5 demo also spawns them programmatically for exact placement.
func _scenes_source():
	var source = TileSetScenesCollectionSource.new()
	source.create_scene_tile(load("res://scenes/world_objects/tree.tscn"))
	source.create_scene_tile(load("res://scenes/world_objects/hut.tscn"))
	return source

## One tile, 4 animation frames in the same row, 0.2s/frame (brief spec).
func _water_source():
	var source = TileSetAtlasSource.new()
	source.texture = load("res://assets/tilesets/placeholder/water_atlas.png")
	source.texture_region_size = Vector2i(TILE, TILE)
	source.create_tile(Vector2i(0, 0))
	source.set_tile_animation_frames_count(Vector2i(0, 0), 4)
	for f in 4:
		source.set_tile_animation_frame_duration(Vector2i(0, 0), f, 0.2)
	return source

## Shallow-water margin — same one-tile, 4-frame animation grammar as deep
## water, distinct source id (5) so the bake and the player can tell wade
## from swim by source alone.
func _shallow_source():
	var source = TileSetAtlasSource.new()
	source.texture = load("res://assets/tilesets/placeholder/shallow_atlas.png")
	source.texture_region_size = Vector2i(TILE, TILE)
	source.create_tile(Vector2i(0, 0))
	source.set_tile_animation_frames_count(Vector2i(0, 0), 4)
	for f in 4:
		source.set_tile_animation_frame_duration(Vector2i(0, 0), f, 0.2)
	return source
