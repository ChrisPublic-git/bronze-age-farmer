extends "res://scenes/world_objects/destructible.gd"

## Seasonal tree in the game's own placeholder style: a shared trunk (Visual)
## plus a canopy (Canopy) that swaps texture with the DayNightCycle season and
## fades around the player via the canopy-reveal shader. Winter is leafless
## (bare, snow-dusted); spring/summer green; fall orange. The story opens in
## winter, so that canopy is baked as the default in tree.tscn. Each tree gets a
## stable flip + slight scale so a planted wood looks varied, not stamped.
## Chop-to-timber + hit-shake come from destructible.

## Each leafy season has several canopy silhouettes (gen_season_trees.gd);
## every tree picks one by its stable seed so a wood reads as individual trees.
const CANOPY := {
	"spring": [
		preload("res://assets/objects/placeholder/tree_canopy_spring.png"),
		preload("res://assets/objects/placeholder/tree_canopy_spring_1.png"),
		preload("res://assets/objects/placeholder/tree_canopy_spring_2.png"),
	],
	"summer": [
		preload("res://assets/objects/placeholder/tree_canopy_summer.png"),
		preload("res://assets/objects/placeholder/tree_canopy_summer_1.png"),
		preload("res://assets/objects/placeholder/tree_canopy_summer_2.png"),
	],
	"fall": [
		preload("res://assets/objects/placeholder/tree_canopy_fall.png"),
		preload("res://assets/objects/placeholder/tree_canopy_fall_1.png"),
		preload("res://assets/objects/placeholder/tree_canopy_fall_2.png"),
	],
}
## Winter comes two ways — bare (leafless) and snow-laden — mixed per tree.
const WINTER_BARE := preload("res://assets/objects/placeholder/tree_canopy_winter.png")
const WINTER_SNOW := preload("res://assets/objects/placeholder/tree_canopy_winter_snow.png")

@onready var canopy: Sprite2D = $Canopy
var _winter_snowy := false
var _variant := 0

func _ready() -> void:
	super()  # destructible wiring (hurt/damage/shake, per-instance material)
	add_to_group("tree")
	# a stable per-tree wobble (derived from position, so it survives reloads)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(global_position.x), roundi(global_position.y)))
	var flip := rng.randf() < 0.5
	var s := rng.randf_range(0.9, 1.12)
	_winter_snowy = rng.randf() < 0.6  # ~60% snow-laden, ~40% bare, for this tree's life
	_variant = rng.randi()  # which leafy-canopy silhouette this tree wears
	visual.flip_h = flip
	visual.scale = Vector2(s, s)
	canopy.flip_h = flip
	canopy.scale = Vector2(s, s)
	var clock = get_node_or_null("/root/DayNightCycle")
	if clock:
		clock.season_changed.connect(_show_season)
		_show_season(clock.season())
	else:
		_show_season("winter")

func _show_season(season: String) -> void:
	if season == "winter":
		canopy.texture = WINTER_SNOW if _winter_snowy else WINTER_BARE
	else:
		var variants: Array = CANOPY.get(season, [])
		if variants.is_empty():
			canopy.texture = WINTER_BARE
		else:
			canopy.texture = variants[_variant % variants.size()]
