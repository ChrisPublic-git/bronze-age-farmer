extends SceneTree

## Title backdrop (640x360): a somber Bronze Age dusk — night sky fading to a
## thin afterglow, layered hill silhouettes, a roundhouse with an ember-lit
## doorway, and a lone figure on the ridge looking to the Sisters. The crisp
## Pleiades and the title text stay as overlays in the scene; this is the
## painted stage behind them. Keeps the game's atmospheric, no-cute tone.
## Run: Godot --headless --path . -s tools/gen_title_scene_art.gd

const W := 640
const H := 360

func _init():
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	_sky(img)
	_hills(img)
	_roundhouse(img, Vector2(196, 236))
	_tree(img, Vector2(96, 232), 18)
	_tree(img, Vector2(120, 238), 13)
	_figure(img, Vector2(372, 240))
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
	var mid := Color(0.10, 0.09, 0.13)
	var glow := Color(0.34, 0.20, 0.15)   # dusk afterglow at the horizon
	var horizon := 232
	for y in H:
		var col: Color
		if y < horizon:
			var t := float(y) / float(horizon)
			col = top.lerp(mid, t)
			# warm band hugging the horizon
			var band := clampf(1.0 - absf(y - (horizon - 14)) / 26.0, 0.0, 1.0)
			col = col.lerp(glow, band * 0.6)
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

## A dark roundhouse dome with a warm doorway.
func _roundhouse(img: Image, base: Vector2):
	var wall := Color(0.03, 0.03, 0.05)
	var ember := Color(0.86, 0.46, 0.20)
	var ember_dim := Color(0.5, 0.25, 0.12)
	for y in range(int(base.y) - 26, int(base.y) + 2):
		for x in range(int(base.x) - 26, int(base.x) + 26):
			var d := Vector2((x - base.x) / 26.0, (y - base.y) / 30.0)
			if d.length() <= 1.0 and y < base.y:
				img.set_pixel(x, y, wall)
	# doorway glow
	for y in range(int(base.y) - 12, int(base.y)):
		for x in range(int(base.x) - 4, int(base.x) + 4):
			img.set_pixel(x, y, ember if absf(x - base.x) < 2 else ember_dim)

func _tree(img: Image, base: Vector2, r: int):
	var col := Color(0.04, 0.045, 0.06)
	img.fill_rect(Rect2i(int(base.x) - 1, int(base.y) - r, 3, r), col)  # trunk
	for y in range(int(base.y) - r * 2, int(base.y) - r + 4):
		for x in range(int(base.x) - r, int(base.x) + r):
			var d := Vector2((x - base.x) / float(r), (y - (base.y - r - r / 2.0)) / float(r))
			if d.length() <= 1.0:
				img.set_pixel(x, y, col)

## A lone standing figure with a staff, a near-black silhouette read against
## the horizon afterglow, with a thin warm rim on the glow side.
func _figure(img: Image, base: Vector2):
	var body := Color(0.015, 0.015, 0.025)
	var rim := Color(0.55, 0.34, 0.20)   # afterglow catching the cloak edge
	var bx := int(base.x)
	var by := int(base.y)
	img.fill_rect(Rect2i(bx - 3, by - 26, 7, 26), body)     # torso/legs
	img.fill_rect(Rect2i(bx - 5, by - 20, 11, 11), body)    # cloak shoulders
	for y in range(by - 36, by - 26):                        # head + hood
		for x in range(bx - 3, bx + 4):
			img.set_pixel(x, y, body)
	img.fill_rect(Rect2i(bx + 6, by - 36, 1, 36), Color(0.05, 0.04, 0.03))  # staff
	# thin warm rim down the right edge (toward the brighter horizon)
	for y in range(by - 34, by):
		img.set_pixel(bx + 5, y, rim)
	for x in range(bx - 4, bx + 5):
		img.set_pixel(x, by - 1, rim.darkened(0.3))         # ground contact
