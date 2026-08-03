class_name WaterTerrain

## Shared deep-water awareness for everything that moves on foot — the player
## reads it for wade/swim, and land creatures (wildlife, goats, the bear,
## raiders, militia) steer around it so nothing walks on the river or fen.
## The water plane has no collision (so the player can swim), so avoidance is
## a velocity gate in script, not physics.
##
## Layers are the sibling TileMapLayers under the Game root; find_layers walks
## up from any mover to reach them, so it works whether the node was placed in
## the scene (owner set) or add_child'd (owner null).

const WATER_SRC_DEEP := 3

static func find_layers(from_node) -> Dictionary:
	return {
		"water": _ancestor_child(from_node, "Water"),
		"grass": _ancestor_child(from_node, "Grass"),
		"tilled": _ancestor_child(from_node, "TilledDirt"),
	}

static func _ancestor_child(node, layer_name):
	var n = node
	while n:
		var found = n.get_node_or_null(layer_name)
		if found:
			return found
		n = n.get_parent()
	return null

## Deep, open water at a world position — land painted over the plane wins,
## and shallows read as passable (creatures wade like the player).
static func is_deep_water(layers: Dictionary, pos: Vector2) -> bool:
	var water = layers.get("water")
	if water == null:
		return false
	var cell = water.local_to_map(water.to_local(pos))
	var grass = layers.get("grass")
	var tilled = layers.get("tilled")
	if grass and grass.get_cell_source_id(cell) != -1:
		return false
	if tilled and tilled.get_cell_source_id(cell) != -1:
		return false
	return water.get_cell_source_id(cell) == WATER_SRC_DEEP

## Keeps a heading off deep water: if a short lookahead lands in the channel,
## deflect to slide along the shore; if boxed in on all sides, return zero
## (hold). Re-run every frame by the caller, so a runner turns at the bank.
static func avoid(layers: Dictionary, global_pos: Vector2, vel: Vector2, lookahead := 12.0) -> Vector2:
	if vel == Vector2.ZERO:
		return vel
	if not is_deep_water(layers, global_pos + vel.normalized() * lookahead):
		return vel
	for ang in [PI / 4, -PI / 4, PI / 2, -PI / 2, 3 * PI / 4, -3 * PI / 4]:
		var deflected = vel.rotated(ang)
		if not is_deep_water(layers, global_pos + deflected.normalized() * lookahead):
			return deflected
	return Vector2.ZERO
