extends Node

## Headless top-down proof of the wade/swim shoreline: loads the real world,
## lets game.gd derive the shallow margin, then draws every tile as a pixel
## block — land / shallow-wade / deep-swim — and saves a PNG. No viewport.
## Run: Godot --headless --path . res://tools/water_map.tscn

const SCALE := 8
const LAND := Color("6f8348")
const SHALLOW := Color("8fc0c8")
const DEEP := Color("3f5a66")
const VOID := Color("cabf9f")

func _ready():
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	# let the wildlife graze a while so the plot shows where they roam,
	# not merely where they spawned
	for i in 180:
		await get_tree().physics_frame

	var water = game.get_node("Water")
	var grass = game.get_node("Grass")
	var tilled = game.get_node("TilledDirt")
	var rect = water.get_used_rect()

	var img = Image.create(rect.size.x * SCALE, rect.size.y * SCALE, false, Image.FORMAT_RGBA8)
	img.fill(VOID)
	for y in rect.size.y:
		for x in rect.size.x:
			var cell = rect.position + Vector2i(x, y)
			var col = VOID
			if grass.get_cell_source_id(cell) != -1 or tilled.get_cell_source_id(cell) != -1:
				col = LAND
			else:
				match water.get_cell_source_id(cell):
					game.SRC_SHALLOW:
						col = SHALLOW
					game.SRC_WATER:
						col = DEEP
			img.fill_rect(Rect2i(x * SCALE, y * SCALE, SCALE, SCALE), col)

	# plot the wildlife: land game (red) should sit on land/shallow; ducks
	# (yellow) are free to be on open water.
	var tile = water.tile_set.tile_size.x
	for a in get_tree().get_nodes_in_group("huntable"):
		var px = int((a.global_position.x / tile - rect.position.x) * SCALE)
		var py = int((a.global_position.y / tile - rect.position.y) * SCALE)
		var col = Color("e8d24a") if a.aquatic else Color("cc3b30")
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				var qx = px + dx
				var qy = py + dy
				if qx >= 0 and qy >= 0 and qx < img.get_width() and qy < img.get_height():
					img.set_pixel(qx, qy, col)

	var err = img.save_png("res://tools/out_water_map.png")
	print("WATER MAP: DONE err=%d size=%dx%d" % [err, img.get_width(), img.get_height()])
	get_tree().quit(0)
