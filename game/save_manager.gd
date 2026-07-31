extends Node

## Resource-based save system. Save POINTS, not death (Design Pillar 7):
## last_save_point varies (hearth, shrine, camp — wherever the player last
## saved), and failure states call respawn_at_save_point() instead of any
## game-over. Persisted nodes register via the "persist_node" group and
## implement save_data() / apply_save(data).

const SAVE_PATH = "user://bronze_age_save.tres"

var last_save_point = Vector2.ZERO

func has_save():
	return FileAccess.file_exists(SAVE_PATH)

func save_game(save_point_position):
	last_save_point = save_point_position
	var snapshot = SceneDataResource.new()
	snapshot.day = DayNightCycle.day
	snapshot.total_minutes = DayNightCycle.total_minutes
	snapshot.season_index = DayNightCycle.season_index
	snapshot.inventory = InventoryManager.items.duplicate()
	snapshot.hidden_state = GameState.vars.duplicate()
	snapshot.save_point = save_point_position
	var player = _find_player()
	if player:
		snapshot.player_position = player.global_position
	for node in get_tree().get_nodes_in_group("persist_node"):
		var entry = NodeDataResource.new()
		entry.scene_path = node.scene_file_path
		entry.position = node.position
		entry.data = node.save_data()
		snapshot.nodes.append(entry)
	return ResourceSaver.save(snapshot, SAVE_PATH)

func load_game():
	if not has_save():
		return false
	var snapshot = ResourceLoader.load(SAVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	DayNightCycle.day = snapshot.day
	DayNightCycle.total_minutes = snapshot.total_minutes
	DayNightCycle.season_index = snapshot.season_index
	InventoryManager.replace_all(snapshot.inventory)
	GameState.vars = snapshot.hidden_state.duplicate()
	last_save_point = snapshot.save_point
	var player = _find_player()
	if player:
		player.global_position = snapshot.player_position
	# rebuild persisted nodes under the same parent the originals used
	var existing = get_tree().get_nodes_in_group("persist_node")
	var parent = existing[0].get_parent() if existing.size() > 0 else null
	for node in existing:
		node.free()
	for entry in snapshot.nodes:
		var node = load(entry.scene_path).instantiate()
		node.position = entry.position
		if parent:
			parent.add_child(node)
			node.apply_save(entry.data)
	return true

## Failure redirect (no death): put the player back at the last save point.
func respawn_at_save_point():
	var player = _find_player()
	if player:
		player.global_position = last_save_point

func _find_player():
	var players = get_tree().get_nodes_in_group("player")
	return players[0] if players.size() > 0 else null
