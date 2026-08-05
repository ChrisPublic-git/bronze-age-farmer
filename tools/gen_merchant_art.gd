extends SceneTree

## Placeholder merchant props for Ea-Nasir the copper trader: a stack of raw
## copper ingots (redder than the smith's finished bronze), a couple of
## inscribed clay tablets (his infamous ledgers), and a wooden trade chest.
## Run: Godot --headless --path . -s tools/gen_merchant_art.gd

const DIR = "res://assets/objects/placeholder/"

var wood = Color("6e553a")
var wood_dark = Color("59452f")
var wood_light = Color("876947")
var copper = Color("b87333")
var copper_dark = Color("8f5626")
var copper_light = Color("cf9152")
var tablet = Color("c8b184")
var tablet_dark = Color("a89066")
var scratch = Color("6a5a3c")
var iron_dark = Color("26262b")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_copper_ingots()
	_clay_tablets()
	_trade_chest()
	print("MERCHANT ART: DONE")
	quit(0)

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)

## 22x14 stack of ox-hide-ish copper ingots.
func _copper_ingots():
	var img = Image.create(22, 14, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 8, 18, 5), copper_dark)      # bottom row
	img.fill_rect(Rect2i(2, 8, 18, 1), copper_light)
	img.fill_rect(Rect2i(5, 3, 12, 5), copper)           # top ingot
	img.fill_rect(Rect2i(5, 3, 12, 1), copper_light)
	# pinched ox-hide corners
	img.set_pixel(4, 3, copper_dark); img.set_pixel(17, 3, copper_dark)
	img.save_png(DIR + "copper_ingots.png")

## 24x16 two inscribed clay tablets, one propped on the other.
func _clay_tablets():
	var img = Image.create(24, 16, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 6, 13, 9), tablet_dark)      # flat tablet
	img.fill_rect(Rect2i(3, 7, 11, 7), tablet)
	for y in range(8, 13, 2):                            # cuneiform rows
		for x in range(4, 13, 2):
			img.set_pixel(x, y, scratch)
	img.fill_rect(Rect2i(13, 2, 9, 12), tablet_dark)     # propped tablet
	img.fill_rect(Rect2i(14, 3, 7, 10), tablet)
	for y in range(5, 12, 2):
		for x in range(15, 20, 2):
			img.set_pixel(x, y, scratch)
	img.save_png(DIR + "clay_tablets.png")

## 26x16 wooden trade chest, banded, lid closed.
func _trade_chest():
	var img = Image.create(26, 16, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 6, 22, 9), wood_dark)        # body
	img.fill_rect(Rect2i(3, 7, 20, 7), wood)
	img.fill_rect(Rect2i(2, 4, 22, 3), wood_light)       # lid
	img.fill_rect(Rect2i(11, 4, 4, 11), wood_dark)       # centre band
	img.fill_rect(Rect2i(12, 9, 2, 2), iron_dark)        # lock
	img.save_png(DIR + "trade_chest.png")
