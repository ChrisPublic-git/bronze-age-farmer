extends NodeState

## Picks a random reachable point on the navigation map and walks there via
## the avoidance pipeline (per brief: NavigationServer2D.map_get_random_point
## inside the NavigationRegion2D).

@onready var npc = owner

func _on_enter():
	var map = npc.nav_agent.get_navigation_map()
	if NavigationServer2D.map_get_iteration_id(map) == 0:
		# Map not synced yet (first frames after load); finish immediately,
		# Idle re-enters us after its pause.
		npc.nav_agent.target_position = npc.global_position
		return
	# the nav mesh spans water too; keep grazing points on land so the NPC
	# never presses uselessly against a bank it can't cross (see npc.gd)
	var point = NavigationServer2D.map_get_random_point(map, 1, true)
	for attempt in 6:
		if not WaterTerrain.is_deep_water(npc.water_layers, point) \
				and not BarrierTerrain.is_barrier(npc.barrier_layers, point):
			break
		point = NavigationServer2D.map_get_random_point(map, 1, true)
	npc.nav_agent.target_position = point

func _on_physics_process(_delta):
	if npc.nav_agent.is_navigation_finished():
		return
	var next = npc.nav_agent.get_next_path_position()
	npc.nav_agent.velocity = npc.global_position.direction_to(next) * npc.speed

func _on_next_transitions():
	if npc.get("threat_target") != null:
		transition.emit("Chase")
		return
	if npc.nav_agent.is_navigation_finished():
		transition.emit("Idle")
