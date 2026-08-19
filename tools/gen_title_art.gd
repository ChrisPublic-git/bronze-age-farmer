extends SceneTree

## SUPERSEDED 2026-08-18: assets/ui/placeholder/pleiades.png is now the final
## ChatGPT-generated art from BronzeAgeFarmer_ArtDrop (see STYLE_BIBLE.md).
## Re-running this script overwrites it with the older procedural
## placeholder — don't, unless intentionally reverting.
##
## The Seven Sisters for the title screen — the game's celestial calendar,
## first thing the player ever sees.
## Run: Godot --headless --path . -s tools/gen_title_art.gd

func _init():
	var img = Image.create(96, 48, false, Image.FORMAT_RGBA8)
	var bright = Color(0.95, 0.97, 1.0)
	var dim = Color(0.7, 0.75, 0.88)
	# a loose dipper-like arrangement, wider than tall, matching the style-bible mockup
	var stars = [
		[Vector2i(6, 30), false], [Vector2i(18, 20), true],
		[Vector2i(32, 26), false], [Vector2i(46, 12), true],
		[Vector2i(58, 22), false], [Vector2i(74, 10), true],
		[Vector2i(88, 18), false],
	]
	for star in stars:
		var pos = star[0]
		var col = bright if star[1] else dim
		img.set_pixel(pos.x, pos.y, col)
		if star[1]:
			# a soft glow halo around the brighter stars
			img.set_pixel(pos.x + 1, pos.y, dim)
			img.set_pixel(pos.x - 1, pos.y, dim)
			img.set_pixel(pos.x, pos.y + 1, dim)
			img.set_pixel(pos.x, pos.y - 1, dim)
	img.save_png("res://assets/ui/placeholder/pleiades.png")
	print("TITLE ART: DONE")
	quit(0)
