extends SceneTree

## Must Farm visual pass: conical thatched roundhouses (great hall +
## dwelling), palisade posts, hearth-hall interior floor, hanging rack,
## grass tufts/flowers/reeds for foliage density — plus richer versions of
## the tree (trunk/canopy) and the emmer sheet, same dimensions as before
## so no scene offsets change.
## Run: Godot --headless --path . -s tools/gen_mustfarm_art.gd

var thatch_dark = Color("6a7230")
var thatch_mid = Color("8a8f3c")
var thatch_light = Color("a89a55")
var wood = Color("6e553a")
var wood_dark = Color("54402a")
var floor_gold = Color("c9a84c")
var floor_shade = Color("a8873c")

func _init():
	_roundhouse("roundhouse_hall", 112, 96)
	_roundhouse("roundhouse", 72, 64)
	_palisade()
	_interior_floor()
	_hanging_rack()
	_tuft("grass_tuft", false, false)
	_tuft("flower_tuft", true, false)
	_tuft("reed", false, true)
	_black()
	_tree_trunk()
	_tree_canopy()
	_emmer_sheet()
	print("MUSTFARM ART: DONE")
	quit(0)

## Conical thatch: concentric rough rings, smoke hole, dark door gap.
func _roundhouse(img_name, w, h):
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cx = w / 2.0
	var cy = h * 0.44
	var rx = w * 0.46
	var ry = h * 0.40
	for y in h:
		for x in w:
			var d = Vector2((x - cx) / rx, (y - cy) / ry).length()
			if d <= 1.0:
				var ring = int(d * 7.0) % 3
				var color = thatch_mid
				if ring == 1:
					color = thatch_dark
				elif ring == 2 and d > 0.25:
					color = thatch_light
				if d < 0.12:
					color = wood_dark  # smoke hole
				img.set_pixel(x, y, color)
	# stilt shadow base
	for x in range(int(w * 0.2), int(w * 0.8)):
		img.set_pixel(x, h - 3, wood_dark)
		if x % 5 == 0:
			img.set_pixel(x, h - 2, wood_dark)
			img.set_pixel(x, h - 1, wood_dark)
	# door gap, bottom-center
	var door_w = maxi(int(w * 0.14), 8)
	img.fill_rect(Rect2i(int(cx) - door_w / 2, int(cy + ry * 0.55), door_w, int(h * 0.2)), wood_dark)
	img.save_png("res://assets/objects/placeholder/%s.png" % img_name)

## Three staked posts, water-weathered.
func _palisade():
	var img = Image.create(16, 22, false, Image.FORMAT_RGBA8)
	for i in 3:
		var x = 2 + i * 5
		var top = 2 + (i * 3) % 4
		img.fill_rect(Rect2i(x, top, 3, 20 - top), wood)
		img.fill_rect(Rect2i(x + 1, top, 1, 20 - top), wood_dark)
		img.set_pixel(x + 1, top, wood_dark)
	img.save_png("res://assets/objects/placeholder/palisade.png")

## Oval plank floor, radial like the reconstruction cutaway.
func _interior_floor():
	var img = Image.create(200, 150, false, Image.FORMAT_RGBA8)
	var c = Vector2(100, 75)
	for y in 150:
		for x in 200:
			var d = Vector2((x - c.x) / 96.0, (y - c.y) / 70.0).length()
			if d <= 1.0:
				var color = floor_gold if (int(Vector2(x - c.x, y - c.y).angle() * 9.0) % 2 == 0) else floor_shade
				if d > 0.93:
					color = wood_dark
				img.set_pixel(x, y, color)
	img.save_png("res://assets/objects/placeholder/interior_floor.png")

## Post frame with hanging herbs and meat (the cutaway's larder wall).
func _hanging_rack():
	var img = Image.create(34, 24, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(1, 2, 2, 22), wood_dark)
	img.fill_rect(Rect2i(31, 2, 2, 22), wood_dark)
	img.fill_rect(Rect2i(1, 2, 32, 2), wood)
	var herb = Color("6f7a33")
	var meat = Color("8a4a3a")
	for i in 5:
		var x = 5 + i * 5
		var len_px = 6 + (i * 2) % 5
		var color = herb if i % 2 == 0 else meat
		img.fill_rect(Rect2i(x, 4, 2, len_px), color)
	img.save_png("res://assets/objects/placeholder/hanging_rack.png")

func _tuft(img_name, flowers, tall):
	var w = 10
	var h = 18 if tall else 8
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var blade = Color("7c8434") if not tall else Color("8a8f5c")
	var blade_dark = Color("6a7230")
	for i in 4:
		var x = 1 + i * 2
		var top = (i * 3) % 3 if not tall else (i * 5) % 6
		img.fill_rect(Rect2i(x, top, 1, h - top - 1), blade if i % 2 == 0 else blade_dark)
	if flowers:
		img.set_pixel(2, 1, Color("d8c8a0"))
		img.set_pixel(7, 2, Color("c98a6a"))
	if tall:
		for i in 4:
			img.set_pixel(1 + i * 2, (i * 5) % 6, Color("a89a55"))
	img.save_png("res://assets/objects/placeholder/%s.png" % img_name)

func _black():
	var img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.04, 0.035, 0.03))
	img.save_png("res://assets/objects/placeholder/black.png")

## Same 20x28 canvas as before, more bark.
func _tree_trunk():
	var img = Image.create(20, 28, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(7, 0, 6, 24), wood)
	for y in range(2, 22, 4):
		img.set_pixel(8, y, wood_dark)
		img.set_pixel(11, y + 2, wood_dark)
	img.fill_rect(Rect2i(9, 0, 1, 24), wood_dark)
	img.fill_rect(Rect2i(5, 24, 10, 3), wood)
	img.fill_rect(Rect2i(3, 26, 14, 2), wood_dark)
	img.set_pixel(4, 25, wood_dark)
	img.set_pixel(15, 25, wood_dark)
	img.save_png("res://assets/objects/placeholder/tree_trunk.png")

## Same 56x44 canvas, three tones + highlight dabs.
## Kept identical to gen_placeholder_props._tree_canopy so the deployed canopy
## is the same whichever generator runs (every tree reads consistently).
func _tree_canopy():
	var img = Image.create(56, 44, false, Image.FORMAT_RGBA8)
	var rim = Color("566026")
	var dark = Color("6a7230")
	var mid = Color("7c8434")
	var light = Color("8f9848")
	var glint = Color("a8b25a")
	_blob(img, Vector2(28, 24), Vector2(25, 16), rim)
	_blob(img, Vector2(15, 22), Vector2(11, 9), rim)
	_blob(img, Vector2(41, 22), Vector2(11, 9), rim)
	_blob(img, Vector2(28, 14), Vector2(14, 10), rim)
	_blob(img, Vector2(28, 24), Vector2(22, 13), dark)
	_blob(img, Vector2(16, 21), Vector2(9, 7), dark)
	_blob(img, Vector2(40, 21), Vector2(9, 7), dark)
	_blob(img, Vector2(28, 15), Vector2(12, 8), dark)
	_blob(img, Vector2(27, 23), Vector2(18, 10), mid)
	_blob(img, Vector2(21, 15), Vector2(8, 5), light)
	_blob(img, Vector2(33, 14), Vector2(6, 4), light)
	_blob(img, Vector2(24, 20), Vector2(5, 3), light)
	for p in [Vector2i(20, 13), Vector2i(31, 12), Vector2i(25, 18), Vector2i(36, 16)]:
		img.set_pixelv(p, glint)
	img.save_png("res://assets/objects/placeholder/tree_canopy.png")

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)

## Same 5x(16x24) grid; fuller stalks, awned heads, soil mound.
func _emmer_sheet():
	var img = Image.create(16 * 5, 24, false, Image.FORMAT_RGBA8)
	var soil = Color("59402a")
	var stalk = Color("8a8f3c")
	var stalk_dark = Color("6f7a33")
	var gold = Color("c9a84c")
	var gold_dark = Color("a8873c")
	for stage in 5:
		var ox = stage * 16
		img.fill_rect(Rect2i(ox + 3, 21, 10, 3), soil)
		img.set_pixel(ox + 2, 22, soil)
		img.set_pixel(ox + 13, 22, soil)
		var height = 4 + stage * 4
		var ripe = stage == 4
		for i in 5:
			var x = ox + 3 + i * 2
			var top = 21 - height + (i % 2)
			img.fill_rect(Rect2i(x, top, 1, 21 - top), stalk if i % 2 == 0 else stalk_dark)
			if stage >= 2:
				img.set_pixel(x - 1, top + 3, stalk_dark)
			if stage >= 3:
				var head = gold if ripe else stalk
				img.fill_rect(Rect2i(x - 1, top - 2, 2, 3), head)
				if ripe and top - 4 >= 0:
					img.set_pixel(x, top - 3, gold_dark)
					img.set_pixel(x - 1, top - 4, gold_dark)
	img.save_png("res://assets/objects/placeholder/emmer_sheet.png")
