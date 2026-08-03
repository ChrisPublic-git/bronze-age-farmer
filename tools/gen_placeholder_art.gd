extends SceneTree

## Generates placeholder tile art the Cainos pack lacks (water, tilled dirt),
## in the pack's muted palette, so Phase 3 never blocks on assets.
## Run: Godot --headless --path . -s tools/gen_placeholder_art.gd
## (then re-run --import so the new PNGs enter the asset database)

const TILE = 32

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/tilesets/placeholder"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/objects/placeholder"))
	_water()
	_shallow_water()
	_tilled_dirt()
	_ripple()
	print("PLACEHOLDER ART: DONE")
	quit(0)

## A single pale ring the wade/swim code spawns at the feet and tweens
## outward+transparent — the splash cue (see scenes/player/player.gd).
func _ripple():
	var s = 16
	var img = Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ring = Color("cfe6ec")
	var c = Vector2(7.5, 7.5)
	for y in s:
		for x in s:
			var d = Vector2(x, y).distance_to(c)
			if d > 4.6 and d < 6.4:
				img.set_pixel(x, y, Color(ring.r, ring.g, ring.b, 0.85))
	img.save_png("res://assets/objects/placeholder/ripple.png")

## 4 animation frames side by side (128x32), 0.2s/frame per the brief.
## Muted slate-blue with drifting ripple rows and sparse glints.
func _water():
	var img = Image.create(TILE * 4, TILE, false, Image.FORMAT_RGBA8)
	var base = Color("50707c")
	var deep = Color("415d68")
	var glint = Color("7fa3ad")
	img.fill(base)
	for frame in 4:
		var ox = frame * TILE
		for y in TILE:
			for x in TILE:
				if (y + frame * 2) % 8 == 0:
					img.set_pixel(ox + x, y, deep)
				elif y % 8 == 3 and (x + frame * 4) % 16 < 5:
					img.set_pixel(ox + x, y, glint)
	img.save_png("res://assets/tilesets/placeholder/water_atlas.png")

## Shallow / wadeable water: the same 4-frame ripple grammar as deep water
## but lighter and half-transparent, with a sandy bed showing through so the
## margin reads as "you can walk here." 128x32, 0.2s/frame.
func _shallow_water():
	var img = Image.create(TILE * 4, TILE, false, Image.FORMAT_RGBA8)
	var base = Color("6f96a0")
	var sand = Color("9a8a6a")
	var glint = Color("bcd6dc")
	img.fill(base)
	for frame in 4:
		var ox = frame * TILE
		for y in TILE:
			for x in TILE:
				# sandy bed speckle (static, reads as ground under the film)
				if (x * 3 + y * 5) % 17 == 0:
					img.set_pixel(ox + x, y, sand)
				elif (y + frame * 2) % 8 == 0:
					img.set_pixel(ox + x, y, base.lerp(glint, 0.4))
				elif y % 8 == 3 and (x + frame * 4) % 16 < 5:
					img.set_pixel(ox + x, y, glint)
	img.save_png("res://assets/tilesets/placeholder/shallow_atlas.png")

## 16-tile MATCH_SIDES terrain blob (4x4 atlas, 128x128).
## Tile index = neighbor bitmask: N=1, E=2, S=4, W=8; darker rounded edge
## drawn on any side with no tilled neighbor, horizontal furrows inside.
func _tilled_dirt():
	var img = Image.create(TILE * 4, TILE * 4, false, Image.FORMAT_RGBA8)
	var soil = Color("6b4f35")
	var furrow = Color("59402a")
	var edge = Color("4a3522")
	for i in 16:
		var cx = (i % 4) * TILE
		var cy = (i >> 2) * TILE
		var n = (i & 1) != 0
		var e = (i & 2) != 0
		var s = (i & 4) != 0
		var w = (i & 8) != 0
		img.fill_rect(Rect2i(cx, cy, TILE, TILE), soil)
		for fy in range(4, TILE, 8):
			img.fill_rect(Rect2i(cx + 2, cy + fy, TILE - 4, 2), furrow)
		if not n:
			img.fill_rect(Rect2i(cx, cy, TILE, 3), edge)
		if not s:
			img.fill_rect(Rect2i(cx, cy + TILE - 3, TILE, 3), edge)
		if not w:
			img.fill_rect(Rect2i(cx, cy, 3, TILE), edge)
		if not e:
			img.fill_rect(Rect2i(cx + TILE - 3, cy, 3, TILE), edge)
	img.save_png("res://assets/tilesets/placeholder/tilled_dirt_atlas.png")
