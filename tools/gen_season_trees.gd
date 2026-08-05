extends SceneTree

## Multi-season tree art in the game's own placeholder style (layered CPU
## blobs, not the imported round-tree pack). One shared trunk + a canopy per
## season, swapped at runtime by tree.gd on the canopy-reveal Sprite:
##   spring  - fresh light green
##   summer  - full deep green
##   fall    - orange/gold
##   winter  - bare branches with a dusting of snow (leafless)
## Run: Godot --headless --path . -s tools/gen_season_trees.gd

const DIR := "res://assets/objects/placeholder/"
const CW := 56
const CH := 44

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_trunk()
	_dome("summer", [Color("566026"), Color("6a7230"), Color("7c8434"), Color("8f9848"), Color("a8b25a")])
	_dome("spring", [Color("5c6a2a"), Color("74863a"), Color("8aa048"), Color("a6c05e"), Color("c6dc86")])
	_dome("fall",   [Color("6b3a1c"), Color("9c5a22"), Color("c0722a"), Color("d89540"), Color("ecc25c")])
	_winter()
	_snowy()
	print("SEASON TREES: DONE")
	quit(0)

## 20x28 trunk with a root flare; base at bottom-middle (origin = feet).
func _trunk():
	var img := Image.create(20, 28, false, Image.FORMAT_RGBA8)
	var c := Color("6e553a")
	var d := Color("59452f")
	img.fill_rect(Rect2i(7, 0, 6, 24), c)
	img.fill_rect(Rect2i(9, 0, 2, 24), d)
	img.fill_rect(Rect2i(5, 24, 10, 3), c)
	img.fill_rect(Rect2i(3, 26, 14, 2), d)
	img.save_png(DIR + "tree_trunk.png")

## Emits VARIANT_COUNT canopy silhouettes per leafy season so a wood reads as
## individual trees, not one stamp. Variant 0 (no jitter) keeps the original
## art; higher variants jitter the blob layout from a per-variant seed.
const VARIANT_COUNT := 3

## A layered leafy crown: bumpy dark rim, mid body, top-left highlights, glints.
func _dome(season: String, pal: Array):
	for v in VARIANT_COUNT:
		var img := Image.create(CW, CH, false, Image.FORMAT_RGBA8)
		var rng: RandomNumberGenerator = null
		if v > 0:
			rng = RandomNumberGenerator.new()
			rng.seed = hash(season) * 131 + v
		_paint_dome(img, pal, rng)
		var suffix := "" if v == 0 else "_%d" % v
		img.save_png(DIR + "tree_canopy_%s%s.png" % [season, suffix])

## A snow-laden crown: a cold-green dome with snow blanketing the top contour.
## Mixed in with the bare winter tree (tree.gd) for a varied winter wood.
func _snowy():
	var img := Image.create(CW, CH, false, Image.FORMAT_RGBA8)
	_paint_dome(img, [Color("47542a"), Color("5a6a30"), Color("6e7e38"), Color("869149"), Color("9aa85a")])
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var snow := Color("eef3f5")
	var snow_sh := Color("cdd8dc")
	for x in CW:
		var top := -1
		for y in CH:
			if img.get_pixel(x, y).a > 0.5:
				top = y
				break
		if top < 0:
			continue
		var depth := 4 + rng.randi_range(-1, 2)  # snow clings to the crown
		for y in range(top, mini(top + depth, CH)):
			img.set_pixel(x, y, snow_sh if y == top + depth - 1 else snow)
	img.save_png(DIR + "tree_canopy_winter_snow.png")

## When `rng` is given, blob centers/radii are nudged a little so the crown
## takes a distinct-but-still-tree silhouette. rng == null reproduces the
## original stamp exactly (variant 0).
func _paint_dome(img: Image, pal: Array, rng: RandomNumberGenerator = null):
	var rim: Color = pal[0]; var dark: Color = pal[1]; var mid: Color = pal[2]
	var light: Color = pal[3]; var glint: Color = pal[4]
	_jblob(img, rng, Vector2(28, 24), Vector2(25, 16), rim)
	_jblob(img, rng, Vector2(15, 22), Vector2(11, 9), rim)
	_jblob(img, rng, Vector2(41, 22), Vector2(11, 9), rim)
	_jblob(img, rng, Vector2(28, 14), Vector2(14, 10), rim)
	_jblob(img, rng, Vector2(28, 24), Vector2(22, 13), dark)
	_jblob(img, rng, Vector2(16, 21), Vector2(9, 7), dark)
	_jblob(img, rng, Vector2(40, 21), Vector2(9, 7), dark)
	_jblob(img, rng, Vector2(28, 15), Vector2(12, 8), dark)
	_jblob(img, rng, Vector2(27, 23), Vector2(18, 10), mid)
	_jblob(img, rng, Vector2(21, 15), Vector2(8, 5), light)
	_jblob(img, rng, Vector2(33, 14), Vector2(6, 4), light)
	_jblob(img, rng, Vector2(24, 20), Vector2(5, 3), light)
	for p in [Vector2i(20, 13), Vector2i(31, 12), Vector2i(25, 18), Vector2i(36, 16)]:
		img.set_pixelv(p, glint)

## A blob whose center (±2px) and radii (±1.5px) are jittered when rng is set.
func _jblob(img: Image, rng: RandomNumberGenerator, center: Vector2, radii: Vector2, color: Color):
	if rng != null:
		center += Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 2))
		radii += Vector2(rng.randf_range(-1.5, 1.5), rng.randf_range(-1.5, 1.5))
		radii = radii.max(Vector2(2, 2))
	_blob(img, center, radii, color)

## Leafless winter crown: bare branches fanning from the trunk top, snow-dusted.
func _winter():
	var img := Image.create(CW, CH, false, Image.FORMAT_RGBA8)
	var bark := Color("6e553a")
	var bark_d := Color("59452f")
	var snow := Color("dfe7ea")
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	var crown := Vector2(28, 40)  # sits just above the trunk top
	var boughs := 7
	for i in boughs:
		var t := float(i) / float(boughs - 1)
		var ang: float = lerp(-2.5, -0.65, t) + rng.randf_range(-0.18, 0.18)
		_branch(img, crown, Vector2(cos(ang), sin(ang)), rng.randi_range(12, 17), rng, bark, bark_d)
	# snow settled on the upper sides of the branches
	for y in range(2, CH - 6):
		for x in range(2, CW - 2):
			if img.get_pixel(x, y).a > 0.5 and img.get_pixel(x, y - 1).a < 0.5 and rng.randf() < 0.5:
				img.set_pixel(x, y - 1, snow)
	img.save_png(DIR + "tree_canopy_winter.png")

func _branch(img: Image, from: Vector2, dir: Vector2, length: int, rng, bark: Color, bark_d: Color):
	var p := from
	for i in length:
		p += dir
		if p.x < 0 or p.y < 0 or p.x >= CW or p.y >= CH:
			return
		img.set_pixelv(Vector2i(round(p.x), round(p.y)), bark if i < length - 2 else bark_d)
		if i == int(length / 2) and rng.randf() < 0.7:
			var tw := dir.rotated(rng.randf_range(-1.1, 1.1))
			var q := p
			for j in rng.randi_range(3, 6):
				q += tw
				if q.x < 0 or q.y < 0 or q.x >= CW or q.y >= CH:
					break
				img.set_pixelv(Vector2i(round(q.x), round(q.y)), bark_d)

func _blob(img: Image, center: Vector2, radii: Vector2, color: Color):
	for y in img.get_height():
		for x in img.get_width():
			var dd := Vector2((x - center.x) / radii.x, (y - center.y) / radii.y)
			if dd.length() <= 1.0:
				img.set_pixel(x, y, color)
