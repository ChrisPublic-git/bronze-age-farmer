extends SceneTree

## Placeholder drying rack (two posts, crossbars, hanging grain bundles).
## Run: Godot --headless --path . -s tools/gen_placeholder_fall.gd

func _init():
	var wood = Color("6e553a")
	var wood_dark = Color("54402a")
	var grain = Color("c9a84c")
	var img = Image.create(26, 22, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 2, 2, 20), wood_dark)
	img.fill_rect(Rect2i(22, 2, 2, 20), wood_dark)
	img.fill_rect(Rect2i(2, 4, 22, 2), wood)
	img.fill_rect(Rect2i(2, 11, 22, 2), wood)
	for x in [6, 11, 16]:
		img.fill_rect(Rect2i(x, 6, 3, 4), grain)
		img.fill_rect(Rect2i(x + 1, 13, 3, 4), grain)
	img.save_png("res://assets/objects/placeholder/rack.png")
	print("FALL ART: DONE")
	quit(0)
