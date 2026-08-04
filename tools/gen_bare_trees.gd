extends SceneTree

## Generates assets/objects/placeholder/bare_trees.png — leafless winter trees
## to mix with the snow-capped trees from TreesPack/trees.png (that sheet has
## no bare trees). Two 32x32 variants side by side; trunk base at cell (16,27)
## so they share tree.tscn's Sprite offset (-16,-27) with the sheet trees.
## Run: Godot --headless --path . -s tools/gen_bare_trees.gd

const CELL := 32

var bark := Color("6e553a")
var bark_dark := Color("59452f")
var snow := Color("dfe7ea")

func _init():
	var img = Image.create(CELL * 2, CELL, false, Image.FORMAT_RGBA8)
	_tree(img, 0, 42)   # variant A
	_tree(img, 1, 1337) # variant B (different branch seed)
	img.save_png("res://assets/objects/placeholder/bare_trees.png")
	print("BARE TREES: DONE")
	quit(0)

func _tree(img: Image, cell: int, seed_val: int):
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var ox := cell * CELL
	var base := Vector2i(ox + 16, 27)
	# trunk: thick at the base, tapering up to the crown fork at y=14
	for y in range(14, 28):
		var half = 2 if y >= 21 else 1
		for dx in range(-half, half + 1):
			img.set_pixelv(Vector2i(base.x + dx, y), bark if dx > -half else bark_dark)
	for dx in range(-5, 6):  # root flare
		var yy = 27 - int(abs(dx) / 2)
		img.set_pixelv(Vector2i(base.x + dx, yy), bark_dark)
	# a full bare crown: primary boughs radiating up-and-out, each with twigs,
	# so the silhouette reads as a rounded winter canopy of branches
	var crown := Vector2i(base.x, 15)
	var boughs := 6
	for i in boughs:
		var t := float(i) / float(boughs - 1)          # 0..1 across the fan
		var ang: float = lerp(-2.4, -0.75, t) + rng.randf_range(-0.2, 0.2)  # radians, up & out
		var dir := Vector2(cos(ang), sin(ang))
		_branch(img, crown, dir, rng.randi_range(8, 11), rng)
	# a couple of lower boughs for width
	for s in [-1, 1]:
		_branch(img, Vector2i(base.x, 18), Vector2(s * 0.9, -0.5).normalized(), rng.randi_range(5, 7), rng)
	# snow settled along the tops of the branches
	for y in range(3, 17):
		for x in range(ox + 1, ox + CELL - 1):
			if img.get_pixel(x, y).a > 0.5 and img.get_pixel(x, y - 1).a < 0.5 and rng.randf() < 0.5:
				img.set_pixel(x, y - 1, snow)

func _branch(img: Image, from: Vector2i, dir: Vector2, length: int, rng):
	var p := Vector2(from)
	for i in length:
		p += dir
		var c := bark if i < length - 1 else bark_dark
		img.set_pixelv(Vector2i(round(p.x), round(p.y)), c)
		if i == int(length / 2) and rng.randf() < 0.6:  # a twig off the branch
			var twig := dir.rotated(rng.randf_range(-1.0, 1.0)).normalized()
			_twig(img, Vector2i(round(p.x), round(p.y)), twig, rng.randi_range(2, 4))

func _twig(img: Image, from: Vector2i, dir: Vector2, length: int):
	var p := Vector2(from)
	for i in length:
		p += dir
		img.set_pixelv(Vector2i(round(p.x), round(p.y)), bark_dark)
