extends SceneTree

## Generates placeholder world-object art in the Cainos palette: split tree
## (trunk + separate canopy for the reveal shader), rock, hut, collectibles.
## Run: Godot --headless --path . -s tools/gen_placeholder_props.gd

var trunk_c = Color("6e553a")
var trunk_dark = Color("59452f")
var leaf = Color("7c8434")
var leaf_dark = Color("6a7230")
var stone = Color("9aa0a6")
var stone_dark = Color("7c8288")
var wall = Color("8a8f94")
var roof = Color("7a5c3e")
var door_c = Color("54402a")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/objects/placeholder"))
	_tree_trunk()
	_tree_canopy()
	_rock()
	_hut()
	_collectible("timber", trunk_c, trunk_dark)
	_collectible("flint", stone, stone_dark)
	print("PROP ART: DONE")
	quit(0)

## 20x28; base center at bottom-middle. Widens into a root flare.
func _tree_trunk():
	var img = Image.create(20, 28, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(7, 0, 6, 24), trunk_c)
	img.fill_rect(Rect2i(9, 0, 2, 24), trunk_dark)
	img.fill_rect(Rect2i(5, 24, 10, 3), trunk_c)
	img.fill_rect(Rect2i(3, 26, 14, 2), trunk_dark)
	img.save_png("res://assets/objects/placeholder/tree_trunk.png")

## 56x44 layered leaf cluster. Kept in sync with gen_mustfarm_art._tree_canopy
## (same body) so whichever regenerates the file, every tree reads identically:
## a bumpy dark rim, a mid-tone body, and top-left highlight clumps (light from
## above-left). The reveal shader then parts *foliage* around the player rather
## than punching a hole in a flat disc.
func _tree_canopy():
	_paint_canopy(Image.create(56, 44, false, Image.FORMAT_RGBA8)) \
		.save_png("res://assets/objects/placeholder/tree_canopy.png")

func _paint_canopy(img: Image) -> Image:
	var rim = Color("566026")    # darkest, the shaded underside/edge
	var dark = leaf_dark         # 6a7230
	var mid = leaf               # 7c8434
	var light = Color("8f9848")
	var glint = Color("a8b25a")
	# bumpy silhouette — overlapping lobes give a leafy edge, not an oval
	_blob(img, Vector2(28, 24), Vector2(25, 16), rim)
	_blob(img, Vector2(15, 22), Vector2(11, 9), rim)
	_blob(img, Vector2(41, 22), Vector2(11, 9), rim)
	_blob(img, Vector2(28, 14), Vector2(14, 10), rim)
	# mid-dark fill inset from the rim so the rim reads as an outline
	_blob(img, Vector2(28, 24), Vector2(22, 13), dark)
	_blob(img, Vector2(16, 21), Vector2(9, 7), dark)
	_blob(img, Vector2(40, 21), Vector2(9, 7), dark)
	_blob(img, Vector2(28, 15), Vector2(12, 8), dark)
	_blob(img, Vector2(27, 23), Vector2(18, 10), mid)
	# highlight clumps toward the top-left
	_blob(img, Vector2(21, 15), Vector2(8, 5), light)
	_blob(img, Vector2(33, 14), Vector2(6, 4), light)
	_blob(img, Vector2(24, 20), Vector2(5, 3), light)
	for p in [Vector2i(20, 13), Vector2i(31, 12), Vector2i(25, 18), Vector2i(36, 16)]:
		img.set_pixelv(p, glint)
	return img

func _blob(img, center, radii, color):
	for y in img.get_height():
		for x in img.get_width():
			var d = Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if d.length() <= 1.0:
				img.set_pixel(x, y, color)

## 22x16 boulder, base at bottom-middle.
func _rock():
	var img = Image.create(22, 16, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(11, 9), Vector2(10, 6), stone_dark)
	_blob(img, Vector2(9, 7), Vector2(7, 4), stone)
	img.save_png("res://assets/objects/placeholder/rock.png")

## 64x52 hut: stone walls, timber roof, dark doorway at bottom-middle.
func _hut():
	var img = Image.create(64, 52, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(4, 20, 56, 32), wall)
	for y in 20:
		img.fill_rect(Rect2i(4 + y, 20 - y, 56 - y * 2, 1), roof)
	img.fill_rect(Rect2i(26, 34, 12, 18), door_c)
	img.save_png("res://assets/objects/placeholder/hut.png")

## 14x10 ground item.
func _collectible(item_name, a, b):
	var img = Image.create(14, 10, false, Image.FORMAT_RGBA8)
	_blob(img, Vector2(7, 5), Vector2(6, 4), b)
	_blob(img, Vector2(6, 4), Vector2(4, 2.5), a)
	img.save_png("res://assets/objects/placeholder/" + item_name + ".png")
