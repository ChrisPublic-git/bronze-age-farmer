extends SceneTree

## Placeholder weaver interior props in the Cainos muted palette: a warp-
## weighted loom (the iconic Bronze Age loom — upright frame, hanging warp
## threads, a row of loom weights), clay dye pots (madder/woad/weld), a wool
## basket, a spindle, and a stack of finished cloth. Plus a distinct weaver
## building exterior (cloth hung by the door instead of the smithy's chimney).
## Run: Godot --headless --path . -s tools/gen_weaver_art.gd

const DIR = "res://assets/objects/placeholder/"

var wood = Color("6e553a")
var wood_dark = Color("59452f")
var wood_light = Color("87694733")
var stone = Color("8a8f94")
var stone_dark = Color("6f747a")
var stone_light = Color("a6abb0")
var clay = Color("9c7048")
var clay_dark = Color("7c5638")
var wool = Color("e8e0cf")
var wool_dark = Color("cfc6b0")
var warp = Color("d8cdb0")
var madder = Color("c14a3a")   # red dye
var woad = Color("3a5a7a")     # blue dye
var weld = Color("c9a83e")     # yellow dye

func _init():
	wood_light = Color("876947")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_loom()
	_dye_pots()
	_wool_basket()
	_spindle()
	_cloth_stack()
	_building()
	print("WEAVER ART: DONE")
	quit(0)

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)

## 48x60 warp-weighted loom: two posts, a top cloth-beam, warp threads
## falling to a row of clay loom-weights near the floor.
func _loom():
	var img = Image.create(48, 60, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(4, 4, 4, 54), wood)          # left post
	img.fill_rect(Rect2i(40, 4, 4, 54), wood)         # right post
	img.fill_rect(Rect2i(4, 4, 40, 5), wood_dark)     # top cloth beam
	img.fill_rect(Rect2i(6, 12, 36, 4), wool_dark)    # started cloth band
	# warp threads
	for x in range(9, 40, 3):
		img.fill_rect(Rect2i(x, 16, 1, 34), warp)
	# a shed bar across the warp
	img.fill_rect(Rect2i(8, 30, 32, 2), wood)
	# loom weights hung at the bottom
	for x in range(9, 40, 6):
		_blob(img, Vector2(x, 52), Vector2(2.5, 4), clay)
	img.save_png(DIR + "loom.png")

## 34x16 row of three clay dye pots — madder, woad, weld.
func _dye_pots():
	var img = Image.create(34, 16, false, Image.FORMAT_RGBA8)
	var cols = [madder, woad, weld]
	var cx = [7, 17, 27]
	for i in 3:
		_blob(img, Vector2(cx[i], 9), Vector2(5, 6), clay_dark)
		_blob(img, Vector2(cx[i], 8), Vector2(4, 5), clay)
		img.fill_rect(Rect2i(cx[i] - 3, 4, 6, 2), cols[i])   # dye surface
	img.save_png(DIR + "dye_pots.png")

## 22x16 basket heaped with raw wool.
func _wool_basket():
	var img = Image.create(22, 16, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(3, 8, 16, 7), clay_dark)     # basket
	for y in range(8, 15):
		img.fill_rect(Rect2i(3, y, 16, 1), clay if y % 2 else clay_dark)  # weave
	_blob(img, Vector2(11, 6), Vector2(8, 4), wool)   # wool mound
	_blob(img, Vector2(8, 5), Vector2(3, 2), wool_dark)
	img.save_png(DIR + "wool_basket.png")

## 12x24 drop spindle with wound thread.
func _spindle():
	var img = Image.create(12, 24, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(5, 2, 2, 18), wood)          # shaft
	_blob(img, Vector2(6, 8), Vector2(4, 3), wool)    # wound thread
	_blob(img, Vector2(6, 20), Vector2(5, 2), wood_dark)  # whorl
	img.save_png(DIR + "spindle.png")

## 24x14 stack of folded, dyed cloth.
func _cloth_stack():
	var img = Image.create(24, 14, false, Image.FORMAT_RGBA8)
	var rows = [weld, woad, madder, wool]
	for i in 4:
		img.fill_rect(Rect2i(3, 2 + i * 3, 18, 3), rows[i])
		img.fill_rect(Rect2i(3, 2 + i * 3, 18, 1), rows[i].lightened(0.15))
	img.save_png(DIR + "cloth_stack.png")

## 92x80 weaver house: stone/timber like the smithy but marked by dyed cloth
## hung on a rail beside the doorway (no forge chimney).
func _building():
	var img = Image.create(92, 80, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(8, 38, 76, 42), stone_dark)
	img.fill_rect(Rect2i(10, 40, 72, 38), stone)
	img.fill_rect(Rect2i(10, 40, 72, 3), stone_light)
	for y in 26:
		img.fill_rect(Rect2i(4 + y, 38 - y, 84 - y * 2, 1), wood if y % 3 else wood_dark)
	# doorway
	img.fill_rect(Rect2i(38, 54, 16, 26), wood_dark)
	# cloth hung on a rail to the right of the door
	img.fill_rect(Rect2i(58, 46, 20, 2), wood)        # rail
	var cols = [madder, weld, woad]
	for i in 3:
		img.fill_rect(Rect2i(60 + i * 6, 48, 4, 14), cols[i])
	img.save_png(DIR + "weaver_building.png")
