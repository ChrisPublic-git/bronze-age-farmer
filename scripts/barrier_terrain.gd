class_name BarrierTerrain

## Hard, impassable natural terrain — the edges of the open world: a mountain
## range, a fast-flowing river, a desert, the vast ocean. Where WaterTerrain is
## a SOFT barrier (the player swims deep water, waterfowl ignore it), a barrier
## stops EVERYONE, the player included — it is the wall the roamable world is
## eventually ringed with.
##
## Same mechanism as water: the barrier plane carries no physics collision, so
## blocking is a velocity gate in script, not physics (keeps it consistent with
## the collision-free map and the existing avoidance pipeline). ANY painted cell
## on the sibling "Barrier" TileMapLayer is impassable, whatever art source it
## uses — so one generator can lay mountains, ocean, dune and rapids into the
## same layer and they all read as "you shall not pass".
##
## Layers are found by walking up from any mover to the Game root (works whether
## the node was placed in the scene or add_child'd), mirroring WaterTerrain.

static func find_layers(from_node) -> Dictionary:
	return {
		"barrier": _ancestor_child(from_node, "Barrier"),
	}

static func _ancestor_child(node, layer_name):
	var n = node
	while n:
		var found = n.get_node_or_null(layer_name)
		if found:
			return found
		n = n.get_parent()
	return null

## True when a world position sits on any painted barrier cell.
static func is_barrier(layers: Dictionary, pos: Vector2) -> bool:
	var barrier = layers.get("barrier")
	if barrier == null:
		return false
	var cell = barrier.local_to_map(barrier.to_local(pos))
	return barrier.get_cell_source_id(cell) != -1

## Gate a heading so it cannot cross a barrier: if a short lookahead lands in
## impassable terrain, deflect to slide along its face; if boxed in on all
## sides, hold (zero). Re-run every frame by the caller, so a mover slides along
## a cliff or coastline instead of stopping dead. If the mover is somehow
## already embedded in a barrier (a bad spawn or teleport), movement is left
## free so it can walk back out rather than trapping forever.
static func block(layers: Dictionary, global_pos: Vector2, vel: Vector2, lookahead := 10.0) -> Vector2:
	if vel == Vector2.ZERO:
		return vel
	if is_barrier(layers, global_pos):
		return vel
	if not is_barrier(layers, global_pos + vel.normalized() * lookahead):
		return vel
	for ang in [PI / 4, -PI / 4, PI / 2, -PI / 2, 3 * PI / 4, -3 * PI / 4]:
		var deflected = vel.rotated(ang)
		if not is_barrier(layers, global_pos + deflected.normalized() * lookahead):
			return deflected
	return Vector2.ZERO
