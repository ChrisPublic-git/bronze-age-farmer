extends SceneTree

## Placeholder smithy interior props in the Cainos muted palette: stone forge,
## iron anvil on a block, leather bellows, a wall tool-rack (tongs + hammer),
## a stack of bronze ingots, and a bench of finished bronze wares. Centered
## sprites (base at middle) to match the hearth-hall interior's décor.
## Run: Godot --headless --path . -s tools/gen_smith_art.gd

const DIR = "res://assets/objects/placeholder/"

# palette
var stone = Color("8a8f94")
var stone_dark = Color("6f747a")
var stone_light = Color("a6abb0")
var wood = Color("6e553a")
var wood_dark = Color("59452f")
var iron = Color("3a3b42")
var iron_dark = Color("26262b")
var iron_light = Color("55575f")
var leather = Color("7a5230")
var leather_dark = Color("5a3c22")
var bronze = Color("c39a56")
var bronze_dark = Color("9a7b3e")
var bronze_light = Color("d8b878")
var ember = Color("d9702f")
var ember_hot = Color("f0a24a")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_forge()
	_anvil()
	_bellows()
	_tool_rack()
	_ingots()
	_wares_bench()
	_building()
	print("SMITH ART: DONE")
	quit(0)

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)

## 44x40 stone forge: a squat block hearth with a glowing coal bed on top.
func _forge():
	var img = Image.create(44, 40, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(4, 14, 36, 26), stone_dark)      # body
	img.fill_rect(Rect2i(6, 16, 32, 22), stone)           # face
	img.fill_rect(Rect2i(6, 16, 32, 3), stone_light)      # top lip highlight
	# chimney hood
	for y in 8:
		img.fill_rect(Rect2i(14 + y, 2 + y, 16 - y * 2, 1), stone_dark)
	# coal bed set into the top
	img.fill_rect(Rect2i(12, 12, 20, 6), iron_dark)
	_blob(img, Vector2(22, 14), Vector2(8, 3), ember)
	_blob(img, Vector2(22, 14), Vector2(5, 2), ember_hot)
	img.save_png(DIR + "smith_forge.png")

## 26x20 iron anvil on a wood stump.
func _anvil():
	var img = Image.create(26, 20, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(8, 12, 10, 8), wood_dark)        # stump
	img.fill_rect(Rect2i(9, 12, 8, 8), wood)
	img.fill_rect(Rect2i(4, 6, 18, 4), iron)              # anvil body
	img.fill_rect(Rect2i(4, 6, 18, 1), iron_light)        # top highlight
	img.fill_rect(Rect2i(2, 6, 4, 3), iron)               # horn
	img.fill_rect(Rect2i(8, 10, 10, 2), iron_dark)        # waist
	img.save_png(DIR + "smith_anvil.png")

## 30x18 leather bellows with a wooden nozzle pointing right (toward the forge).
func _bellows():
	var img = Image.create(30, 18, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(11, 9), Vector2(10, 8), leather_dark)
	_blob(img, Vector2(10, 8), Vector2(8, 6), leather)
	img.fill_rect(Rect2i(6, 8, 12, 1), leather_dark)      # seam slat
	img.fill_rect(Rect2i(20, 8, 9, 3), wood)              # nozzle
	img.fill_rect(Rect2i(20, 8, 9, 1), wood_dark)
	img.save_png(DIR + "smith_bellows.png")

## 24x30 wall tool-rack: a plank with tongs and a hammer hanging.
func _tool_rack():
	var img = Image.create(24, 30, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 2, 20, 3), wood_dark)         # top plank
	# hammer (left)
	img.fill_rect(Rect2i(6, 5, 2, 16), wood)              # haft
	img.fill_rect(Rect2i(3, 5, 8, 4), iron)               # head
	img.fill_rect(Rect2i(3, 5, 8, 1), iron_light)
	# tongs (right) — two legs meeting at a pivot
	img.fill_rect(Rect2i(15, 5, 2, 2), iron)              # pivot
	for i in 14:
		img.set_pixel(15 - int(i * 0.35), 7 + i, iron)
		img.set_pixel(17 + int(i * 0.35), 7 + i, iron)
	img.save_png(DIR + "smith_toolrack.png")

## 20x12 stack of cast bronze ingots.
func _ingots():
	var img = Image.create(20, 12, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 7, 16, 4), bronze_dark)       # bottom row
	img.fill_rect(Rect2i(2, 7, 16, 1), bronze_light)
	img.fill_rect(Rect2i(5, 3, 11, 4), bronze)            # top ingot
	img.fill_rect(Rect2i(5, 3, 11, 1), bronze_light)
	img.save_png(DIR + "bronze_ingots.png")

## 40x22 workbench holding finished bronze wares: a sword blade and an axe head.
func _wares_bench():
	var img = Image.create(40, 22, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(2, 12, 36, 8), wood_dark)        # bench
	img.fill_rect(Rect2i(2, 12, 36, 2), wood)             # top edge
	img.fill_rect(Rect2i(4, 18, 3, 4), wood_dark)         # legs
	img.fill_rect(Rect2i(33, 18, 3, 4), wood_dark)
	# sword: blade + crossguard + grip lying flat
	img.fill_rect(Rect2i(6, 8, 18, 3), bronze)
	img.fill_rect(Rect2i(6, 8, 18, 1), bronze_light)
	img.fill_rect(Rect2i(23, 6, 2, 7), bronze_dark)       # guard
	img.fill_rect(Rect2i(25, 8, 5, 3), wood)              # grip
	# axe head
	_blob(img, Vector2(32, 8), Vector2(5, 4), bronze)
	img.fill_rect(Rect2i(30, 6, 2, 6), bronze_dark)       # socket
	img.save_png(DIR + "bronze_wares.png")

## 96x84 smithy exterior: stone walls, timber roof, a chimney with an ember
## glow and a dark open forge-doorway — reads as a working smithy, distinct
## from the plain roundhouses. Base at bottom-middle (offset -48,-72).
func _building():
	var img = Image.create(96, 84, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(10, 40, 76, 44), stone_dark)     # wall body
	img.fill_rect(Rect2i(12, 42, 72, 40), stone)          # wall face
	img.fill_rect(Rect2i(12, 42, 72, 3), stone_light)     # top lip
	# thatched/timber roof (triangular)
	for y in 26:
		img.fill_rect(Rect2i(6 + y, 40 - y, 84 - y * 2, 1), wood if y % 3 else wood_dark)
	# chimney at the roof-left with an ember plume
	img.fill_rect(Rect2i(20, 8, 10, 18), stone_dark)
	img.fill_rect(Rect2i(22, 8, 6, 18), stone)
	_blob(img, Vector2(25, 8), Vector2(5, 4), ember)
	_blob(img, Vector2(25, 6), Vector2(3, 2), ember_hot)
	# open doorway showing the forge glow within
	img.fill_rect(Rect2i(40, 58, 16, 26), iron_dark)
	_blob(img, Vector2(48, 74), Vector2(6, 5), ember)
	img.save_png(DIR + "smithy_building.png")
