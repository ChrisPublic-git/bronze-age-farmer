extends SceneTree

## Placeholder villager sprites (single-frame standing, Cainos palette,
## naturalistic slim proportions). Feet at the bottom row.
## Run: Godot --headless --path . -s tools/gen_placeholder_villagers.gd

var skin = Color("c9a889")
var skin_old = Color("bda588")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/placeholder"))
	_villager("villager", Color("a08d64"), Color("4a3a2c"), skin, false)
	_villager("smith", Color("4a3a2c"), Color("2e241c"), skin, true)
	_villager("elder", Color("8b8b8b"), Color("d8d8d8"), skin_old, false)
	print("VILLAGER ART: DONE")
	quit(0)

func _villager(villager_name, tunic, hair, skin_tone, broad):
	var w = 22
	var img = Image.create(w, 30, false, Image.FORMAT_RGBA8)
	var body_w = 12 if broad else 9
	var bx = (w - body_w) / 2
	# legs
	img.fill_rect(Rect2i(bx + 1, 25, 3, 5), hair)
	img.fill_rect(Rect2i(bx + body_w - 4, 25, 3, 5), hair)
	# tunic
	img.fill_rect(Rect2i(bx, 12, body_w, 13), tunic)
	# head
	img.fill_rect(Rect2i(bx + (body_w - 8) / 2, 3, 8, 9), skin_tone)
	# hair cap
	img.fill_rect(Rect2i(bx + (body_w - 8) / 2, 3, 8, 3), hair)
	# eyes
	var head_x = bx + (body_w - 8) / 2
	img.set_pixel(head_x + 2, 8, Color("2e241c"))
	img.set_pixel(head_x + 6, 8, Color("2e241c"))
	img.save_png("res://assets/characters/placeholder/%s.png" % villager_name)
