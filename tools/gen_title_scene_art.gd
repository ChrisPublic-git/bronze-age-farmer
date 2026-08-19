extends SceneTree

## SUPERSEDED 2026-08-18: assets/ui/placeholder/title_backdrop.png is now the
## final ChatGPT-generated art from BronzeAgeFarmer_ArtDrop (see
## STYLE_BIBLE.md). Re-running this script overwrites it with the older
## procedural placeholder — don't, unless intentionally reverting.
##
## Title backdrop (640x360): a somber Bronze Age dusk — night sky fading to a
## warm afterglow band, layered hill silhouettes, a thatched roundhouse with
## an ember-lit doorway and a wisp of smoke, two trees, and a standing stone
## with a fence section. Matches the "2.0" style-bible title mockup (see
## STYLE_BIBLE.md). The crisp Pleiades and the title text stay as overlays
## in the scene; this is the painted stage behind them.
## Run: Godot --headless --path . -s tools/gen_title_scene_art.gd

const W := 640
const H := 360

func _init():
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	_sky(img)
	_hills(img)
	_tree(img, Vector2(70, 236), 20)
	_tree(img, Vector2(96, 240), 14)
	_roundhouse(img, Vector2(210, 244))
	_standing_stone(img, Vector2(440, 246))
	# a faint scatter of far stars (the Sisters themselves stay a crisp overlay)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 60:
		var x := rng.randi_range(0, W - 1)
		var y := rng.randi_range(0, 150)
		var c := img.get_pixel(x, y)
		img.set_pixel(x, y, c.lerp(Color(0.8, 0.82, 0.92), rng.randf_range(0.15, 0.5)))
	img.save_png("res://assets/ui/placeholder/title_backdrop.png")
	print("TITLE SCENE ART: DONE")
	quit(0)

func _sky(img: Image):
	var top := Color(0.035, 0.045, 0.09)
	var mid := Color(0.12, 0.10, 0.15)
	var glow := Color(0.42, 0.24, 0.17)   # dusk afterglow at the horizon
	var horizon := 232
	for y in H:
		var col: Color
		if y < horizon:
			var t := float(y) / float(horizon)
			col = top.lerp(mid, t)
			# wider, warmer band hugging the horizon
			var band := clampf(1.0 - absf(y - (horizon - 20)) / 40.0, 0.0, 1.0)
			col = col.lerp(glow, band * 0.75)
		else:
			col = Color(0.05, 0.05, 0.07)  # ground base (hills paint over)
		for x in W:
			img.set_pixel(x, y, col)

func _hills(img: Image):
	# far ridge, then a nearer darker ridge, then the ground plane
	_ridge(img, 214, 12, 0.013, Color(0.085, 0.085, 0.13))
	_ridge(img, 226, 16, 0.009, Color(0.055, 0.055, 0.09))
	for y in range(244, H):
		for x in W:
			img.set_pixel(x, y, Color(0.045, 0.045, 0.065))

func _ridge(img: Image, base_y: int, amp: float, freq: float, col: Color):
	for x in W:
		var h := int(base_y - amp * (0.5 + 0.5 * sin(x * freq + base_y)))
		for y in range(h, H):
			img.set_pixel(x, y, col)

## A dark thatched roundhouse dome with a warm doorway and a wisp of smoke.
func _roundhouse(img: Image, base: Vector2):
	var wall := Color(0.032, 0.03, 0.048)
	var thatch_rim := Color(0.05, 0.045, 0.035)
	var ember := Color(0.86, 0.46, 0.20)
	var ember_dim := Color(0.5, 0.25, 0.12)
	for y in range(int(base.y) - 26, int(base.y) + 2):
		for x in range(int(base.x) - 26, int(base.x) + 26):
			var d := Vector2((x - base.x) / 26.0, (y - base.y) / 30.0)
			if d.length() <= 1.0 and y < base.y:
				var col := wall
				if d.length() > 0.82:   # thatched roof edge, a shade warmer
					col = thatch_rim
				img.set_pixel(x, y, col)
	# doorway glow
	for y in range(int(base.y) - 12, int(base.y)):
		for x in range(int(base.x) - 4, int(base.x) + 4):
			img.set_pixel(x, y, ember if absf(x - base.x) < 2 else ember_dim)
	# a thin wisp of smoke rising from the roof peak
	var smoke := Color(0.5, 0.5, 0.55, 0.35)
	var sx := base.x
	for y in range(int(base.y) - 46, int(base.y) - 26):
		sx += sin(y * 0.3) * 0.6
		var t := float(int(base.y) - 26 - y) / 20.0
		img.set_pixel(int(sx), y, smoke.lerp(Color(0.5, 0.5, 0.55, 0.0), 1.0 - t))

## A standing stone with a short fence section beside it.
func _standing_stone(img: Image, base: Vector2):
	var stone := Color(0.045, 0.045, 0.055)
	var rim := Color(0.5, 0.32, 0.22)   # afterglow catching the near edge
	var bx := int(base.x)
	var by := int(base.y)
	img.fill_rect(Rect2i(bx - 4, by - 34, 9, 34), stone)
	img.fill_rect(Rect2i(bx - 6, by - 3, 13, 3), stone)  # base
	for y in range(by - 34, by):
		img.set_pixel(bx + 4, y, stone.lerp(rim, 0.45))
	# a few fence posts trailing off to one side
	var post := Color(0.035, 0.035, 0.05)
	for i in range(4):
		var fx := bx + 14 + i * 9
		img.fill_rect(Rect2i(fx, by - 10, 2, 10), post)
	for i in range(3):
		var fx := bx + 16 + i * 9
		img.fill_rect(Rect2i(fx, by - 8, 9, 1), post)

func _tree(img: Image, base: Vector2, r: int):
	var col := Color(0.04, 0.045, 0.06)
	img.fill_rect(Rect2i(int(base.x) - 1, int(base.y) - r, 3, r), col)  # trunk
	for y in range(int(base.y) - r * 2, int(base.y) - r + 4):
		for x in range(int(base.x) - r, int(base.x) + r):
			var d := Vector2((x - base.x) / float(r), (y - (base.y - r - r / 2.0)) / float(r))
			if d.length() <= 1.0:
				img.set_pixel(x, y, col)
