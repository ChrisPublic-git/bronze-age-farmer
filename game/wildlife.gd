class_name Wildlife

## Populates the wilderness with randomized game. Each species has a
## temperament, a meat yield, and one or more habitats; some move in herds
## (a jittered cluster), others solo. `populate` takes an RNG so the world
## can be truly random per playthrough (game.gd randomizes) or seeded for
## tests. Animals spawn only in land habitats, clear of the village core.

const WILD := preload("res://scenes/npcs/wild_animal.tscn")
const ART := "res://assets/characters/placeholder/"

## Land habitat rectangles in world pixels (the enormous 3072x2048 map):
## meadow around the village, deep woods east, southern grassland, and the
## fens beyond the river.
const HABITATS := {
	"meadow": Rect2(140, 300, 660, 560),
	"woods": Rect2(940, 150, 1020, 840),
	"south": Rect2(180, 1260, 1640, 600),
	"fen": Rect2(2340, 740, 560, 1080),
}

## herd = animals per group (min,max); groups = number of groups (min,max).
const SPECIES := {
	"deer": {
		"tex": "deer.png", "habitat": ["woods", "meadow"], "herd": [3, 6],
		"groups": [2, 4], "calm": 22.0, "flee": 125.0, "meat": 3, "hp": 2,
		"scale": 1.0, "wander": 95.0, "flighty": true, "dangerous": false, "contact": 0,
		"aquatic": false,
	},
	"boar": {
		"tex": "boar_wild.png", "habitat": ["woods", "fen"], "herd": [1, 3],
		"groups": [2, 4], "calm": 18.0, "flee": 105.0, "meat": 3, "hp": 3,
		"scale": 1.0, "wander": 70.0, "flighty": false, "dangerous": true, "contact": 2,
		"aquatic": false,
	},
	"pheasant": {
		"tex": "pheasant.png", "habitat": ["meadow", "south"], "herd": [1, 4],
		"groups": [3, 6], "calm": 14.0, "flee": 150.0, "meat": 1, "hp": 1,
		"scale": 0.8, "wander": 50.0, "flighty": true, "dangerous": false, "contact": 0,
		"aquatic": false,
	},
	"hare": {
		"tex": "hare.png", "habitat": ["meadow", "south"], "herd": [1, 2],
		"groups": [4, 7], "calm": 18.0, "flee": 95.0, "meat": 1, "hp": 1,
		"scale": 0.9, "wander": 60.0, "flighty": false, "dangerous": false, "contact": 0,
		"aquatic": false,
	},
	"duck": {
		"tex": "duck.png", "habitat": ["fen"], "herd": [2, 5],
		"groups": [2, 3], "calm": 12.0, "flee": 130.0, "meat": 1, "hp": 1,
		"scale": 0.8, "wander": 45.0, "flighty": true, "dangerous": false, "contact": 0,
		"aquatic": true,  # waterfowl — at home on the fen water
	},
}

static func populate(parent: Node, rng: RandomNumberGenerator) -> void:
	# terrain layers, so land game isn't stranded on the river/fen it can't
	# leave (habitat rects are coarse and clip a little open water at the edges)
	var water = _find_sibling_layer(parent, "Water")
	var grass = _find_sibling_layer(parent, "Grass")
	var tilled = _find_sibling_layer(parent, "TilledDirt")
	for species_name in SPECIES:
		var s = SPECIES[species_name]
		var groups = rng.randi_range(s["groups"][0], s["groups"][1])
		for g in groups:
			var habitat = s["habitat"][rng.randi_range(0, s["habitat"].size() - 1)]
			var rect: Rect2 = HABITATS[habitat]
			var center = Vector2(
				rng.randf_range(rect.position.x, rect.end.x),
				rng.randf_range(rect.position.y, rect.end.y))
			var herd = rng.randi_range(s["herd"][0], s["herd"][1])
			for i in herd:
				var jitter = Vector2(rng.randf_range(-42, 42), rng.randf_range(-42, 42))
				var pos = center + jitter
				if not s["aquatic"]:
					pos = _off_deep_water(pos, rect, rng, water, grass, tilled)
				parent.add_child(make_animal(species_name, pos))

## Resamples a land-animal spawn off deep water (a few tries within its
## habitat rect); returns the original if no dry spot turns up or there are
## no layers to check (tests).
static func _off_deep_water(pos, rect, rng, water, grass, tilled) -> Vector2:
	if water == null or not _is_deep_water_at(water, grass, tilled, pos):
		return pos
	for attempt in 8:
		var cand = Vector2(
			rng.randf_range(rect.position.x, rect.end.x),
			rng.randf_range(rect.position.y, rect.end.y))
		if not _is_deep_water_at(water, grass, tilled, cand):
			return cand
	return pos

static func _is_deep_water_at(water, grass, tilled, pos) -> bool:
	var cell = water.local_to_map(water.to_local(pos))
	if grass and grass.get_cell_source_id(cell) != -1:
		return false
	if tilled and tilled.get_cell_source_id(cell) != -1:
		return false
	return water.get_cell_source_id(cell) == 3

static func _find_sibling_layer(parent, layer_name):
	var n = parent
	while n:
		var found = n.get_node_or_null(layer_name)
		if found:
			return found
		n = n.get_parent()
	return null

## Builds one configured wild animal (children exist immediately post-
## instantiate, so stats can be set before it enters the tree).
static func make_animal(species_name: String, pos: Vector2) -> Node:
	var s = SPECIES[species_name]
	var a = WILD.instantiate()
	a.name = species_name.capitalize()
	a.species = species_name
	a.position = pos
	a.calm_speed = s["calm"]
	a.flee_speed = s["flee"]
	a.meat_count = s["meat"]
	a.wander_radius = s["wander"]
	a.flighty = s["flighty"]
	a.dangerous = s["dangerous"]
	a.contact_damage = s["contact"]
	a.aquatic = s["aquatic"]
	a.get_node("DamageComponent").max_damage = s["hp"]

	var tex = load(ART + s["tex"])
	var sprite = a.get_node("Sprite")
	sprite.texture = tex
	sprite.scale = Vector2(s["scale"], s["scale"])
	# feet at the node origin (Y-sort), centered horizontally
	sprite.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
	return a
