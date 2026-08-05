extends SceneTree

## Placeholder domestic interior props in the Cainos muted palette: a central
## stone-ring hearth, a box-frame bed with a fur, a saddle quern (grinding
## stone + handstone), clay storage pots, and a three-leg stool. Shared by the
## hero's home and, later, the other villagers' homes.
## Run: Godot --headless --path . -s tools/gen_home_art.gd

const DIR = "res://assets/objects/placeholder/"

var wood = Color("6e553a")
var wood_dark = Color("59452f")
var stone = Color("8a8f94")
var stone_dark = Color("6f747a")
var stone_light = Color("a6abb0")
var clay = Color("9c7048")
var clay_dark = Color("7c5638")
var clay_light = Color("b58a5e")
var ash = Color("4a4640")
var ember = Color("d9702f")
var fur = Color("a98b63")
var fur_dark = Color("8a6f4c")
var grain = Color("cbb06a")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_hearth()
	_bed()
	_quern()
	_storage_pots()
	_stool()
	print("HOME ART: DONE")
	quit(0)

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)

## 30x20 ring of hearthstones around an ash-and-ember bed (flame added in scene).
func _hearth():
	var img = Image.create(30, 20, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(15, 11), Vector2(14, 8), stone_dark)   # outer ring
	_blob(img, Vector2(15, 11), Vector2(10, 5.5), ash)        # ash bed
	_blob(img, Vector2(15, 11), Vector2(6, 3), ember)         # embers
	# individual rim stones for a ring read
	for a in range(0, 360, 45):
		var r = deg_to_rad(a)
		_blob(img, Vector2(15 + cos(r) * 12, 11 + sin(r) * 6.5), Vector2(2.5, 2), stone)
	img.save_png(DIR + "hearth.png")

## 36x22 box-frame bed with a fur folded over it.
func _bed():
	var img = Image.create(36, 22, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 8, 32, 12), wood_dark)      # frame
	img.fill_rect(Rect2i(3, 9, 30, 9), wood)
	img.fill_rect(Rect2i(4, 6, 28, 6), fur_dark)        # bedding
	img.fill_rect(Rect2i(4, 6, 28, 3), fur)             # fur highlight
	img.fill_rect(Rect2i(4, 6, 8, 6), fur)              # pillow end
	img.fill_rect(Rect2i(3, 18, 3, 4), wood_dark)       # legs
	img.fill_rect(Rect2i(30, 18, 3, 4), wood_dark)
	img.save_png(DIR + "bed.png")

## 26x14 saddle quern: a dished lower stone with a rounded handstone and grain.
func _quern():
	var img = Image.create(26, 14, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(13, 10), Vector2(12, 4), stone_dark)   # lower stone
	_blob(img, Vector2(13, 9), Vector2(10, 3), stone)
	for x in range(6, 21, 2):
		img.set_pixel(x, 8, grain)                            # scattered grain
	_blob(img, Vector2(13, 6), Vector2(5, 2.5), stone_light)  # handstone
	img.save_png(DIR + "quern.png")

## 30x22 cluster of clay storage pots.
func _storage_pots():
	var img = Image.create(30, 22, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(9, 13), Vector2(8, 8), clay_dark)      # big pot
	_blob(img, Vector2(8, 12), Vector2(6, 6), clay)
	img.fill_rect(Rect2i(5, 4, 8, 3), clay_dark)             # rim
	_blob(img, Vector2(22, 15), Vector2(6, 6), clay_dark)     # small pot
	_blob(img, Vector2(21, 14), Vector2(4.5, 4.5), clay_light)
	img.fill_rect(Rect2i(18, 8, 6, 2), clay_dark)
	img.save_png(DIR + "storage_pots.png")

## 16x16 three-leg stool.
func _stool():
	var img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(8, 6), Vector2(7, 3), wood)           # seat
	img.fill_rect(Rect2i(3, 8, 2, 7), wood_dark)             # legs
	img.fill_rect(Rect2i(11, 8, 2, 7), wood_dark)
	img.fill_rect(Rect2i(7, 9, 2, 6), wood_dark)
	img.save_png(DIR + "stool.png")
