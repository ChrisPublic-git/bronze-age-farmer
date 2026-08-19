extends SceneTree

## SUPERSEDED 2026-08-18: assets/characters/placeholder/{bear_sheet,
## boar_sheet,goat_sheet}.png are now final ChatGPT-generated art from
## BronzeAgeFarmer_ArtDrop (see STYLE_BIBLE.md). Re-running this script
## overwrites them with the older procedural placeholders — don't, unless
## intentionally reverting.
##
## Placeholder NPC sheets in the Cainos palette. Per species: 2 columns
## (idle, walk leg-shift), 1 row, facing right (flip_h for left).
## Run: Godot --headless --path . -s tools/gen_placeholder_npcs.gd

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/placeholder"))
	_animal("goat", Vector2i(24, 18), Color("b8ab8e"), Color("8f8470"), true)
	_animal("boar", Vector2i(24, 16), Color("5d4a38"), Color("4a3a2c"), false)
	_animal("bear", Vector2i(36, 26), Color("4d3b2a"), Color("3d2f21"), false)
	print("NPC ART: DONE")
	quit(0)

func _animal(animal_name, cell, body, dark, horns):
	var img = Image.create(cell.x * 2, cell.y, false, Image.FORMAT_RGBA8)
	for frame in 2:
		var ox = frame * cell.x
		var w = cell.x
		var h = cell.y
		# legs (walk frame shifts the outer pair)
		var shift = 1 if frame == 1 else 0
		img.fill_rect(Rect2i(ox + 4, h - 5 - shift, 3, 5 + shift), dark)
		img.fill_rect(Rect2i(ox + w - 9, h - 5 + shift, 3, 5 - shift), dark)
		img.fill_rect(Rect2i(ox + 8, h - 5, 3, 5), dark)
		img.fill_rect(Rect2i(ox + w - 13, h - 5, 3, 5), dark)
		# body blob
		_blob(img, Vector2(ox + w * 0.45, h * 0.45), Vector2(w * 0.38, h * 0.32), body)
		# head toward +x
		_blob(img, Vector2(ox + w * 0.8, h * 0.35), Vector2(w * 0.16, h * 0.2), body)
		img.set_pixel(ox + int(w * 0.85), int(h * 0.32), Color("2e241c"))
		if horns:
			img.fill_rect(Rect2i(ox + int(w * 0.74), int(h * 0.1), 1, 3), dark)
			img.fill_rect(Rect2i(ox + int(w * 0.86), int(h * 0.1), 1, 3), dark)
	img.save_png("res://assets/characters/placeholder/%s_sheet.png" % animal_name)

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)
