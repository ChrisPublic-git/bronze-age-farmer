extends "res://scenes/world_objects/destructible.gd"

## Seasonal tree. The Visual sprite is one cell of assets/TreesPack/trees.png,
## and its atlas region tracks DayNightCycle's season on a single broadleaf
## silhouette: winter snow -> spring/summer green -> fall orange. The story
## opens in winter, so the scene bakes the winter cell as the default region
## (what shows before the clock ticks, and in tests without the autoload).
## Everything else (chop-to-timber, hit-shake) is inherited from destructible.

const CELL := 32
## season -> atlas cell (column, row) in the 8-wide trees.png sheet.
const SEASON_CELL := {
	"winter": Vector2i(3, 7),
	"spring": Vector2i(4, 3),
	"summer": Vector2i(3, 4),
	"fall": Vector2i(3, 0),
}

func _ready() -> void:
	super()  # destructible wiring (hurt/damage/shake, per-instance material)
	var clock = get_node_or_null("/root/DayNightCycle")
	if clock:
		clock.season_changed.connect(_show_season)
		_show_season(clock.season())

func _show_season(season: String) -> void:
	var cell: Vector2i = SEASON_CELL.get(season, SEASON_CELL["winter"])
	visual.region_enabled = true
	visual.region_rect = Rect2(cell * CELL, Vector2(CELL, CELL))
