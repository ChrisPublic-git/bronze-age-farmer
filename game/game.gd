extends Node2D

## Main game scene. Terrain lives as baked TileMapLayer data in game.tscn —
## edit it by opening the scene in the Godot editor and painting (terrain
## autotiling and scene tiles are configured on the TileSet). To regenerate
## the original demo layout, run tools/bake_village_map.gd (overwrites hand
## edits). This script handles only dynamic systems: time tint, chapters,
## sowing, and demo spawns.

var day_gradient = preload("res://resources/day_night_gradient.tres")

## Water-tile source ids on the $Water layer (see tools/build_tileset.gd):
## 3 = deep water (swim), 5 = shallow / wadeable margin.
const SRC_WATER = 3
const SRC_SHALLOW = 5

## Where the hearth-hall interior physically lives (far fen corner, hidden
## behind its own backdrop — same world, so clocks and state keep running).
const INTERIOR_POS = Vector2(2560, 1700)

## The smithy interior sits in the far NW expanse the map-grow opened up,
## hidden behind its own backdrop like the hearth hall. Any future interior
## can claim another slot out here.
const SMITHY_INTERIOR_POS = Vector2(-1100, -1100)
const WEAVER_INTERIOR_POS = Vector2(-1100, -800)
const HERO_HOME_INTERIOR_POS = Vector2(-1100, -500)
const TEKEM_HOME_INTERIOR_POS = Vector2(-800, -1100)
const EANASIR_HOME_INTERIOR_POS = Vector2(-800, -800)

const StormLayer = preload("res://scenes/effects/storm_layer.gd")
const LightningBolt = preload("res://scripts/effects/lightning_bolt.gd")
const SCORCH_MARK = preload("res://scenes/effects/scorch_mark.tscn")

## Roofed interiors, half the room's footprint (see the Backdrop sprites in
## scenes/interiors/*.tscn: an 8px texture at scale (44, 32) = 352x256,
## centered) padded a little for the doorway — lightning can't reach inside.
const INTERIOR_HALF_SIZE = Vector2(190, 140)
const INTERIOR_POSITIONS = [
	INTERIOR_POS, SMITHY_INTERIOR_POS, WEAVER_INTERIOR_POS,
	HERO_HOME_INTERIOR_POS, TEKEM_HOME_INTERIOR_POS, EANASIR_HOME_INTERIOR_POS,
]

func _ready():
	randomize()
	$DialogueLayer.add_to_group("dialogue_layer")
	DayNightCycle.time_tick.connect(_on_time_tick)
	_on_time_tick(DayNightCycle.day, 0, 0)
	_paint_shallow_margin()
	_setup_camera()
	_spawn_world_objects()
	_spawn_forests()
	_spawn_wilds()
	add_child(StormLayer.new())
	var indoor_zones = []
	for pos in INTERIOR_POSITIONS:
		indoor_zones.append(Rect2(pos - INTERIOR_HALF_SIZE, INTERIOR_HALF_SIZE * 2))
	Weather.register_indoor_zones(indoor_zones)
	Weather.lightning_warning.connect(_on_lightning_warning)
	Weather.lightning_strike.connect(_on_lightning_strike)

## Ground telegraph + bolt live in world space (so they land where the
## storm actually threatens the player) — screen-space clouds/rain/flash are
## StormLayer's job, not this.
func _on_lightning_warning(strike_pos, telegraph_time):
	var bolt = LightningBolt.new()
	bolt.global_position = strike_pos
	$Nature.add_child(bolt)
	bolt.setup(telegraph_time)

## Every strike that actually lands leaves a permanent scorch, whether or
## not it caught the player — persisted like crops (persist_node group).
func _on_lightning_strike(strike_pos):
	var scorch = SCORCH_MARK.instantiate()
	scorch.position = strike_pos
	$Nature.add_child(scorch)

## The wadeable margin is DERIVED from the shoreline, not baked into the map:
## every deep-water cell touching land (8-neighbour) becomes shallow, so the
## player wades one tile before swimming. Recomputed on load, so repainting
## land in the editor keeps the margin correct with no re-bake. Cheap
## (~one W*H scan of the water plane).
func _paint_shallow_margin():
	var water = $Water
	var rect = water.get_used_rect()
	var margin = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell = Vector2i(x, y)
			if water.get_cell_source_id(cell) != SRC_WATER:
				continue  # only open water becomes shallow
			if _is_land(cell):
				continue  # land painted on top — water here is hidden anyway
			if _touches_land(cell):
				margin.append(cell)
	for cell in margin:
		water.set_cell(cell, SRC_SHALLOW, Vector2i(0, 0))

## A cell is land where grass or tilled dirt is painted over the water plane.
func _is_land(cell):
	return $Grass.get_cell_source_id(cell) != -1 or $TilledDirt.get_cell_source_id(cell) != -1

func _touches_land(cell):
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			if dx == 0 and dy == 0:
				continue
			if _is_land(cell + Vector2i(dx, dy)):
				return true
	return false

## Camera limits come from the painted water layer, so repainting or
## growing the map in the editor moves the bounds automatically.
func _setup_camera():
	var camera = $Nature/Player/Camera
	var rect = $Water.get_used_rect()
	var tile = $Water.tile_set.tile_size
	camera.limit_left = rect.position.x * tile.x
	camera.limit_top = rect.position.y * tile.y
	camera.limit_right = rect.end.x * tile.x
	camera.limit_bottom = rect.end.y * tile.y
	camera.reset_smoothing()
	_spawn_npcs()
	_plant_demo_crops()
	_start_chapter()
	# arriving from the title's Continue: restore the banked fire's world,
	# then reload the chapter the save was made in
	if GameState.get_var("load_on_start") == 1:
		GameState.set_var("load_on_start", 0)
		if SaveManager.load_game():
			var saved_chapter = GameState.get_var("chapter")
			if typeof(saved_chapter) == TYPE_STRING and CHAPTERS.has(saved_chapter):
				_load_chapter(saved_chapter)

## Phase 8: chapters are self-contained orchestration nodes; only the
## current season chapter is loaded. Season changes drive chapter advance.
const CHAPTERS = {
	"year1_winter": "res://game/chapters/year1_winter.gd",
	"year1_spring": "res://game/chapters/year1_spring.gd",
	"year1_summer": "res://game/chapters/year1_summer.gd",
	"year1_fall": "res://game/chapters/year1_fall.gd",
	"year2_winter": "res://game/chapters/year2_winter.gd",
	"year2_spring": "res://game/chapters/year2_spring.gd",
	"year2_summer": "res://game/chapters/year2_summer.gd",
	"year2_fall": "res://game/chapters/year2_fall.gd",
	"year3_winter": "res://game/chapters/year3_winter.gd",
	"year3_spring": "res://game/chapters/year3_spring.gd",
	"year3_summer": "res://game/chapters/year3_summer.gd",
	"year3_fall": "res://game/chapters/year3_fall.gd",
}
const SEASON_ADVANCES = {
	"year1_winter": {"spring": "year1_spring"},
	"year1_spring": {"summer": "year1_summer"},
	"year1_summer": {"fall": "year1_fall"},
	"year1_fall": {"winter": "year2_winter"},
	"year2_winter": {"spring": "year2_spring"},
	"year2_spring": {"summer": "year2_summer"},
	"year2_summer": {"fall": "year2_fall"},
	"year2_fall": {"winter": "year3_winter"},
	"year3_winter": {"spring": "year3_spring"},
	"year3_spring": {"summer": "year3_summer"},
	"year3_summer": {"fall": "year3_fall"},
}

func _start_chapter():
	DayNightCycle.season_changed.connect(_on_season_changed)
	var id = GameState.get_var("chapter")
	if typeof(id) != TYPE_STRING or not CHAPTERS.has(id):
		id = "year1_winter"
	_load_chapter(id)

func _load_chapter(id):
	var old = get_node_or_null("Chapter")
	if old:
		old.free()
	for npc in get_tree().get_nodes_in_group("chapter_cast"):
		npc.free()
	var chapter = load(CHAPTERS[id]).new()
	chapter.name = "Chapter"
	add_child(chapter)

func _on_season_changed(season):
	var advances = SEASON_ADVANCES.get(GameState.get_var("chapter"), {})
	if advances.has(season):
		_load_chapter(advances[season])

## First sowing (Y1 Spring): interact on empty tilled soil with seed in
## hand plants a crop. Talking takes precedence via the balloon guard.
func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		_try_sow()

func _try_sow():
	if get_tree().get_first_node_in_group("dialogue_balloon"):
		return
	if InventoryManager.count("emmer_seed") < 1:
		return
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var cell = $TilledDirt.local_to_map($TilledDirt.to_local(players[0].global_position))
	if $TilledDirt.get_cell_source_id(cell) == -1:
		return
	for crop in get_tree().get_nodes_in_group("crop"):
		if $TilledDirt.local_to_map($TilledDirt.to_local(crop.global_position)) == cell:
			return
	InventoryManager.remove_item("emmer_seed", 1)
	var crop = preload("res://scenes/crops/emmer.tscn").instantiate()
	crop.position = $TilledDirt.map_to_local(cell) + Vector2(0, 14)
	$Nature.add_child(crop)

## Time-of-day tint (CanvasModulate + GradientTexture1D per brief).
func _on_time_tick(_day, _hour, _minute):
	$CanvasModulate.color = day_gradient.gradient.sample(DayNightCycle.day_fraction())

## Three emmer plants on the tilled field for the Phase 7 loop demo.
func _plant_demo_crops():
	var emmer_scene = preload("res://scenes/crops/emmer.tscn")
	var crop_index = 1
	for cell_x in [6, 7, 8]:
		var crop = emmer_scene.instantiate()
		crop.name = "Emmer%d" % crop_index
		crop_index += 1
		crop.position = Vector2(cell_x * 32 + 16, 5 * 32 + 30)
		$Nature.add_child(crop)

## Phase 5 demo population. Everything Y-sorted lives under $Nature — the
## single shared sort parent (see DESIGN_NOTES). The lone tree is the
## occlusion walk-test target; the cluster is the canopy-reveal test.
func _spawn_world_objects():
	var tree_scene = preload("res://scenes/world_objects/tree.tscn")
	var rock_scene = preload("res://scenes/world_objects/rock.tscn")

	var lone_tree = tree_scene.instantiate()
	lone_tree.name = "TestTree"
	lone_tree.position = Vector2(200, 176)
	$Nature.add_child(lone_tree)

	for pos in [
		Vector2(480, 120), Vector2(516, 132), Vector2(552, 118),
		Vector2(492, 168), Vector2(536, 172), Vector2(566, 152),
	]:
		var tree = tree_scene.instantiate()
		tree.position = pos
		$Nature.add_child(tree)

	for pos in [Vector2(420, 264), Vector2(452, 282)]:
		var rock = rock_scene.instantiate()
		rock.position = pos
		$Nature.add_child(rock)

	# roundhouses — the general Bronze Age building style (the fens' own
	# stilts-over-water Must Farm treatment comes with their map region)
	var hall = preload("res://scenes/world_objects/roundhouse_hall.tscn").instantiate()
	hall.name = "GreatHall"
	hall.position = Vector2(100, 150)
	$Nature.add_child(hall)

	var interior = preload("res://scenes/interiors/hearth_hall.tscn").instantiate()
	interior.name = "HearthHallInterior"
	interior.position = INTERIOR_POS
	$Nature.add_child(interior)
	hall.get_node("EntryDoor").target = INTERIOR_POS + Vector2(0, 44)
	interior.get_node("ExitDoor").target = hall.position + Vector2(0, 16)
	var keeper = preload("res://scenes/npcs/villager.tscn").instantiate()
	keeper.name = "Hearthkeeper"
	keeper.dialogue_file = "res://dialogue/ambient/hearth_home.dialogue"
	keeper.get_node("Sprite").texture = load("res://assets/characters/placeholder/elder.png")
	keeper.get_node("Sprite").modulate = Color(0.95, 0.85, 0.75)
	keeper.position = INTERIOR_POS + Vector2(-52, 26)
	$Nature.add_child(keeper)

	# Forge-Mistress Senna's smithy — a distinct, enterable workshop. Same
	# carry-through door pattern as the hall: exterior EntryDoor -> interior,
	# interior ExitDoor -> back out front.
	var smithy = preload("res://scenes/world_objects/smithy.tscn").instantiate()
	smithy.name = "Smithy"
	smithy.position = Vector2(180, 300)
	$Nature.add_child(smithy)

	var smithy_interior = preload("res://scenes/interiors/smithy_interior.tscn").instantiate()
	smithy_interior.name = "SmithyInterior"
	smithy_interior.position = SMITHY_INTERIOR_POS
	$Nature.add_child(smithy_interior)
	smithy.get_node("EntryDoor").target = SMITHY_INTERIOR_POS + Vector2(0, 44)
	smithy_interior.get_node("ExitDoor").target = smithy.position + Vector2(0, 16)

	var senna = preload("res://scenes/npcs/villager.tscn").instantiate()
	senna.name = "ForgeMistressSenna"
	senna.dialogue_file = "res://dialogue/ambient/villager_small_talk.dialogue"
	senna.get_node("Sprite").texture = load("res://assets/characters/placeholder/smith.png")
	senna.position = SMITHY_INTERIOR_POS + Vector2(-34, 24)
	$Nature.add_child(senna)

	# The weaver's house — same enterable pattern, its own hidden interior slot.
	var weaver_house = preload("res://scenes/world_objects/weaver_house.tscn").instantiate()
	weaver_house.name = "WeaverHouse"
	weaver_house.position = Vector2(560, 300)
	$Nature.add_child(weaver_house)

	var weaver_interior = preload("res://scenes/interiors/weaver_interior.tscn").instantiate()
	weaver_interior.name = "WeaverInterior"
	weaver_interior.position = WEAVER_INTERIOR_POS
	$Nature.add_child(weaver_interior)
	weaver_house.get_node("EntryDoor").target = WEAVER_INTERIOR_POS + Vector2(0, 44)
	weaver_interior.get_node("ExitDoor").target = weaver_house.position + Vector2(0, 16)

	var weaver = preload("res://scenes/npcs/villager.tscn").instantiate()
	weaver.name = "Weaver"
	weaver.dialogue_file = "res://dialogue/ambient/villager_small_talk.dialogue"
	weaver.get_node("Sprite").texture = load("res://assets/characters/placeholder/villager.png")
	weaver.position = WEAVER_INTERIOR_POS + Vector2(30, 20)
	$Nature.add_child(weaver)

	# The hero's own home — enterable, no keeper (it's the player's). Sits near
	# the spawn so it reads as home base.
	var hero_home = preload("res://scenes/world_objects/hero_home.tscn").instantiate()
	hero_home.name = "HeroHome"
	hero_home.position = Vector2(300, 180)
	$Nature.add_child(hero_home)

	var hero_interior = preload("res://scenes/interiors/hero_home_interior.tscn").instantiate()
	hero_interior.name = "HeroHomeInterior"
	hero_interior.position = HERO_HOME_INTERIOR_POS
	$Nature.add_child(hero_interior)
	hero_home.get_node("EntryDoor").target = HERO_HOME_INTERIOR_POS + Vector2(0, 44)
	hero_interior.get_node("ExitDoor").target = hero_home.position + Vector2(0, 16)

	# Two of the village dwellings are named, enterable homes now. They reuse
	# the roundhouse exterior (hero_home.tscn) and the domestic furniture kit;
	# each villager waits inside their own home.
	_place_home("TekemHome", "Tekem",
		"res://scenes/interiors/tekem_home_interior.tscn",
		Vector2(250, 96), TEKEM_HOME_INTERIOR_POS,
		"res://assets/characters/placeholder/villager.png")
	_place_home("EaNasirHome", "EaNasir",
		"res://scenes/interiors/eanasir_home_interior.tscn",
		Vector2(430, 92), EANASIR_HOME_INTERIOR_POS,
		"res://assets/characters/placeholder/elder.png")

	# the remaining anonymous dwelling
	var dwelling_index = 1
	for pos in [Vector2(84, 268)]:
		var house = preload("res://scenes/world_objects/roundhouse.tscn").instantiate()
		house.name = "Roundhouse%d" % dwelling_index
		dwelling_index += 1
		house.position = pos
		$Nature.add_child(house)

	_spawn_palisade()

## Places an enterable villager home: the roundhouse exterior in the village,
## its furnished interior in a hidden slot, the carry-through door pair, and
## the resident waiting inside with ambient dialogue.
func _place_home(ext_name, npc_name, interior_path, ext_pos, int_pos, sprite_path):
	var home = preload("res://scenes/world_objects/hero_home.tscn").instantiate()
	home.name = ext_name
	home.position = ext_pos
	$Nature.add_child(home)

	var interior = load(interior_path).instantiate()
	interior.name = ext_name + "Interior"
	interior.position = int_pos
	$Nature.add_child(interior)
	home.get_node("EntryDoor").target = int_pos + Vector2(0, 44)
	interior.get_node("ExitDoor").target = ext_pos + Vector2(0, 16)

	var resident = preload("res://scenes/npcs/villager.tscn").instantiate()
	resident.name = npc_name
	resident.dialogue_file = "res://dialogue/ambient/villager_small_talk.dialogue"
	resident.get_node("Sprite").texture = load(sprite_path)
	resident.position = int_pos + Vector2(-30, 22)
	$Nature.add_child(resident)

## The village ring — posts along the water-line, gapped at the east road
## and the south causeway.
func _spawn_palisade():
	var post_scene = preload("res://scenes/world_objects/palisade_post.tscn")
	var center = Vector2(384, 236)
	var radii = Vector2(352, 214)
	for i in 52:
		var angle = TAU * i / 52.0
		if absf(angle) < 0.17 or absf(angle - TAU) < 0.17:
			continue  # east road gate
		if absf(angle - 2.06) < 0.20:
			continue  # south causeway gate
		var post = post_scene.instantiate()
		post.position = center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y)
		$Nature.add_child(post)

	# save-fires (Pillar 7): the game saves wherever you last banked embers
	var save_scene = preload("res://scenes/world_objects/save_point.tscn")
	var hearth = save_scene.instantiate()
	hearth.name = "HearthFire"
	hearth.position = Vector2(100, 258)  # clear of the Smith's post (140,200)
	$Nature.add_child(hearth)
	var shrine = save_scene.instantiate()
	shrine.name = "ShrineFire"
	shrine.position = Vector2(452, 246)
	$Nature.add_child(shrine)

## Phase 6 demo herd + threat. Old Mr. Brown haunts the tree cluster.
func _spawn_npcs():
	var goat_scene = preload("res://scenes/npcs/goat.tscn")

	var goat_index = 1
	for pos in [Vector2(260, 300), Vector2(300, 320)]:
		var goat = goat_scene.instantiate()
		goat.name = "Goat%d" % goat_index
		goat_index += 1
		goat.position = pos
		$Nature.add_child(goat)

	# Old Mr. Brown is no longer ambient decor: he belongs to the Y3 Spring
	# expedition (chapter spawns him in the deep-woods clearing). Wild boar
	# now come from the wildlife spawner below.

	# randomized wildlife across the wilderness — herds and solo game by
	# species and habitat (deer, boar, pheasant, hare, duck). Truly random
	# per playthrough.
	var wild_rng = RandomNumberGenerator.new()
	wild_rng.randomize()
	Wildlife.populate($Nature, wild_rng)
	# guarantee a little game in the starting meadow so the slice always has
	# something to stalk near the village
	for pos in [Vector2(360, 340), Vector2(410, 360), Vector2(330, 400)]:
		$Nature.add_child(Wildlife.make_animal("hare", pos))

	# Vertical-slice convenience: hand the player a sling so hunting is
	# playable now. The final game acquires ranged weapons through crafting
	# and trade (the progression: snares -> sling -> bow -> atlatl).
	if InventoryManager.count("sling") == 0:
		InventoryManager.add_item("sling", 1)

## Vast forests: dense, deterministic tree cover across the wild grasslands.
## A jittered grid over a few big regions, skipping the village ring, the
## farmland, water, the hidden interior and (future) natural barriers. Each
## tree picks a random species, so the winter woods read as a mixture of
## snow-capped and bare trees (see tree.gd). Seeded, so the forest is identical
## every load. Trees are choppable and change with the season like any other.
const FOREST_REGIONS := [
	Rect2(1000, 96, 1000, 1120),    # deep woods east of the village
	Rect2(150, 1240, 1850, 720),    # southern woods
	Rect2(2320, 300, 660, 1560),    # far-east fen woods
]
const VILLAGE_CENTER := Vector2(384, 236)
const VILLAGE_RADII := Vector2(430, 280)  # a touch beyond the palisade ring

func _spawn_forests():
	var rng = RandomNumberGenerator.new()
	rng.seed = 90210
	var tree_scene = preload("res://scenes/world_objects/tree.tscn")
	var barrier_layers = BarrierTerrain.find_layers(self)
	var step = 64.0
	for region in FOREST_REGIONS:
		var y = region.position.y
		while y < region.end.y:
			var x = region.position.x
			while x < region.end.x:
				x += step
				if rng.randf() > 0.75:
					continue  # natural gaps in the canopy
				var pos = Vector2(x, y) + Vector2(rng.randf_range(-18, 18), rng.randf_range(-18, 18))
				if not _forest_ok(pos, barrier_layers):
					continue
				var tree = tree_scene.instantiate()
				tree.position = pos
				$Nature.add_child(tree)
			y += step

## A forest cell is plantable on painted grass, clear of the village ring, the
## farmland, the hidden interior, and any hard barrier.
func _forest_ok(pos: Vector2, barrier_layers: Dictionary) -> bool:
	if ((pos - VILLAGE_CENTER) / VILLAGE_RADII).length() < 1.0:
		return false
	if pos.distance_to(INTERIOR_POS) < 240.0:
		return false
	var cell = $Grass.local_to_map($Grass.to_local(pos))
	if $Grass.get_cell_source_id(cell) == -1:
		return false  # only where there is grass ground
	if $TilledDirt.get_cell_source_id(cell) != -1:
		return false  # never on the farm field
	if BarrierTerrain.is_barrier(barrier_layers, pos):
		return false
	return true

## The wilds: deterministic scatter across the enormous world — deep woods
## east of the village, stony ground south, sparse trees in the fens —
## leaving the village, the field, and the river channel clear.
func _spawn_wilds():
	var rng = RandomNumberGenerator.new()
	rng.seed = 3200
	var rock_scene = preload("res://scenes/world_objects/rock.tscn")
	# trees are now the forests (see _spawn_forests); the wilds keep the rocks
	# strewn across the stony southern ground
	for i in 24:
		var rock = rock_scene.instantiate()
		rock.position = Vector2(rng.randf_range(120, 1900), rng.randf_range(1250, 1900))
		$Nature.add_child(rock)

	# foliage density: tufts and flowers wherever grass grows, reeds along
	# the river and through the fens (visual only, no collision)
	var tuft_texture = preload("res://assets/objects/placeholder/grass_tuft.png")
	var flower_texture = preload("res://assets/objects/placeholder/flower_tuft.png")
	var reed_texture = preload("res://assets/objects/placeholder/reed.png")
	for i in 320:
		var pos = Vector2(rng.randf_range(70, 3000), rng.randf_range(70, 1980))
		if pos.distance_to(INTERIOR_POS) < 240.0:
			continue
		var cell = $Grass.local_to_map($Grass.to_local(pos))
		if $Grass.get_cell_source_id(cell) == -1:
			continue
		var tuft = Sprite2D.new()
		tuft.texture = tuft_texture if rng.randf() < 0.8 else flower_texture
		tuft.position = pos
		tuft.offset = Vector2(0, -4)
		$Nature.add_child(tuft)
	for i in 140:
		var reed_x = rng.randf_range(1990, 2240) if rng.randf() < 0.5 else rng.randf_range(2300, 2960)
		var reed_pos = Vector2(reed_x, rng.randf_range(120, 1960))
		if reed_pos.distance_to(INTERIOR_POS) < 240.0:
			continue
		var reed = Sprite2D.new()
		reed.texture = reed_texture
		reed.position = reed_pos
		reed.offset = Vector2(0, -9)
		$Nature.add_child(reed)
