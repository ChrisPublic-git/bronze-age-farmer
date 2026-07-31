extends SceneTree

## Placeholder forge flame (warm accent against the muted palette).
## Run: Godot --headless --path . -s tools/gen_placeholder_forge.gd

func _init():
	var img = Image.create(24, 32, false, Image.FORMAT_RGBA8)
	var core = Color("f2c14e")
	var mid = Color("d08770")
	var edge = Color("b3552e")
	for y in 32:
		for x in 24:
			var t = 1.0 - y / 31.0
			var half_width = 2.0 + t * 9.0
			var d = abs(x - 12.0 + sin(y * 0.5) * 1.5)
			if d < half_width * 0.35:
				img.set_pixel(x, y, core)
			elif d < half_width * 0.7:
				img.set_pixel(x, y, mid)
			elif d < half_width:
				img.set_pixel(x, y, edge)
	img.save_png("res://assets/objects/placeholder/flame.png")
	print("FORGE ART: DONE")
	quit(0)
