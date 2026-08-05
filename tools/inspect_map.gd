extends SceneTree

# Headless: report map bounds, tile size, and player spawn for game.tscn.
func _init():
	var scene = load("res://game/game.tscn").instantiate()
	var layers = ["Water", "Grass", "TilledDirt", "Barrier", "Nature"]
	for name in layers:
		var layer = scene.get_node_or_null(name)
		if layer == null:
			print(name, ": (missing)")
			continue
		var rect = layer.get_used_rect()
		var ts = layer.tile_set.tile_size if layer.tile_set else Vector2i.ZERO
		print("%s: used_rect tiles pos=%s size=%s end=%s | tile=%s | px pos=(%d,%d) end=(%d,%d)" % [
			name, rect.position, rect.size, rect.end, ts,
			rect.position.x * ts.x, rect.position.y * ts.y,
			rect.end.x * ts.x, rect.end.y * ts.y])
	var player = scene.get_node_or_null("Nature/Player")
	if player:
		print("Player spawn position (px): ", player.position)
	quit()
