extends SceneTree

## The Seven Sisters for the title screen — the game's celestial calendar,
## first thing the player ever sees.
## Run: Godot --headless --path . -s tools/gen_title_art.gd

func _init():
	var img = Image.create(48, 32, false, Image.FORMAT_RGBA8)
	var bright = Color(0.92, 0.95, 1.0)
	var dim = Color(0.65, 0.7, 0.85)
	var stars = [
		[Vector2i(10, 18), false], [Vector2i(14, 14), true],
		[Vector2i(18, 16), false], [Vector2i(22, 10), true],
		[Vector2i(26, 14), false], [Vector2i(31, 9), true],
		[Vector2i(36, 12), false],
	]
	for star in stars:
		var pos = star[0]
		img.set_pixel(pos.x, pos.y, bright if star[1] else dim)
		if star[1]:
			img.set_pixel(pos.x + 1, pos.y, dim)
	img.save_png("res://assets/ui/placeholder/pleiades.png")
	print("TITLE ART: DONE")
	quit(0)
