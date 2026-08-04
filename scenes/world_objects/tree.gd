extends "res://scenes/world_objects/destructible.gd"

## Seasonal tree. The Visual sprite shows one species dressed for the current
## DayNightCycle season, swapping live on season_changed. Species mix snow-
## capped broadleaves and bare (leafless) broadleaves from two source sheets,
## plus an evergreen conifer, so a winter wood reads as a mixture of snowy and
## bare trees. The story opens in winter, so the winter frame is the default
## baked into tree.tscn. Chop-to-timber + hit-shake come from destructible.

const CELL := 32
const SHEET := preload("res://assets/TreesPack/trees.png")            # "S" cells
const BARE := preload("res://assets/objects/placeholder/bare_trees.png")  # "B" cells

## Each species maps season -> [sheet, atlas cell]. "S" = TreesPack sheet,
## "B" = generated bare sheet. Broadleaves leaf out green (spring/summer) and
## turn orange (fall); their winter dress is either snow-capped or bare. The
## conifer is evergreen — green year round, snow-capped in winter.
const SPECIES := [
	{"winter": ["S", Vector2i(4, 7)], "spring": ["S", Vector2i(4, 3)], "summer": ["S", Vector2i(3, 4)], "fall": ["S", Vector2i(3, 0)]},
	{"winter": ["S", Vector2i(5, 7)], "spring": ["S", Vector2i(5, 3)], "summer": ["S", Vector2i(5, 4)], "fall": ["S", Vector2i(5, 0)]},
	{"winter": ["S", Vector2i(6, 7)], "spring": ["S", Vector2i(0, 4)], "summer": ["S", Vector2i(1, 4)], "fall": ["S", Vector2i(1, 0)]},
	{"winter": ["B", Vector2i(0, 0)], "spring": ["S", Vector2i(6, 4)], "summer": ["S", Vector2i(3, 3)], "fall": ["S", Vector2i(2, 0)]},
	{"winter": ["B", Vector2i(1, 0)], "spring": ["S", Vector2i(7, 3)], "summer": ["S", Vector2i(7, 4)], "fall": ["S", Vector2i(6, 0)]},
	{"winter": ["S", Vector2i(3, 8)], "spring": ["S", Vector2i(4, 8)], "summer": ["S", Vector2i(4, 8)], "fall": ["S", Vector2i(4, 8)]},
]

## Which species this tree is. The forest spawner sets it; -1 derives a stable
## species from position so an editor-painted tree keeps its identity on reload.
@export var species := -1

func _ready() -> void:
	super()  # destructible wiring (hurt/damage/shake, per-instance material)
	add_to_group("tree")
	if species < 0:
		var gp := global_position
		species = int(abs(gp.x) * 3 + abs(gp.y) * 7) % SPECIES.size()
	var clock = get_node_or_null("/root/DayNightCycle")
	if clock:
		clock.season_changed.connect(_show_season)
		_show_season(clock.season())
	else:
		_show_season("winter")

func _show_season(season: String) -> void:
	var kind: Dictionary = SPECIES[species % SPECIES.size()]
	var entry: Array = kind.get(season, kind["winter"])
	visual.texture = SHEET if entry[0] == "S" else BARE
	visual.region_enabled = true
	visual.region_rect = Rect2(entry[1] * CELL, Vector2(CELL, CELL))
