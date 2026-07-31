extends SceneTree

## On-screen touch controls art: a directional pad (4 arrows) and three
## action buttons (hit / interact / cycle), each with a normal and a
## pressed (brighter) variant. Translucent so they never fully hide the
## world. Run: Godot --headless --path <abs> -s tools/gen_touch_art.gd

const DIR := "res://assets/ui/placeholder/touch/"

var base := Color(0.10, 0.09, 0.07, 0.42)
var base_p := Color(0.24, 0.19, 0.12, 0.66)
var ring := Color(0.43, 0.33, 0.22, 0.75)
var ring_p := Color(0.79, 0.66, 0.30, 0.95)
var glyph := Color(0.91, 0.86, 0.75, 0.9)

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for pressed in [false, true]:
		var suffix = "_p" if pressed else ""
		_pad("dpad_up" + suffix, pressed, "up")
		_pad("dpad_down" + suffix, pressed, "down")
		_pad("dpad_left" + suffix, pressed, "left")
		_pad("dpad_right" + suffix, pressed, "right")
		_pad("btn_hit" + suffix, pressed, "dot", 64)
		_pad("btn_interact" + suffix, pressed, "ring", 48)
		_pad("btn_cycle" + suffix, pressed, "cycle", 48)
	print("TOUCH ART: DONE")
	quit(0)

func _pad(img_name: String, pressed: bool, glyph_kind: String, size := 48):
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c = Vector2(size / 2.0, size / 2.0)
	var r = size / 2.0 - 2.0
	# round pad
	for y in size:
		for x in size:
			var d = Vector2(x - c.x, y - c.y).length()
			if d <= r:
				img.set_pixel(x, y, base_p if pressed else base)
			if abs(d - r) <= 1.6:
				img.set_pixel(x, y, ring_p if pressed else ring)
	match glyph_kind:
		"up": _tri(img, c + Vector2(0, -r * 0.4), c + Vector2(-r * 0.42, r * 0.28), c + Vector2(r * 0.42, r * 0.28))
		"down": _tri(img, c + Vector2(0, r * 0.4), c + Vector2(-r * 0.42, -r * 0.28), c + Vector2(r * 0.42, -r * 0.28))
		"left": _tri(img, c + Vector2(-r * 0.4, 0), c + Vector2(r * 0.28, -r * 0.42), c + Vector2(r * 0.28, r * 0.42))
		"right": _tri(img, c + Vector2(r * 0.4, 0), c + Vector2(-r * 0.28, -r * 0.42), c + Vector2(-r * 0.28, r * 0.42))
		"dot": _disc(img, c, r * 0.34, glyph)
		"ring": _ring_glyph(img, c, r * 0.4, glyph)
		"cycle":
			_ring_glyph(img, c, r * 0.4, glyph)
			_tri(img, c + Vector2(r * 0.4, -r * 0.2), c + Vector2(r * 0.1, -r * 0.05), c + Vector2(r * 0.4, r * 0.1))
	img.save_png(DIR + img_name + ".png")

func _disc(img, c, rad, col):
	for y in range(int(c.y - rad), int(c.y + rad) + 1):
		for x in range(int(c.x - rad), int(c.x + rad) + 1):
			if Vector2(x - c.x, y - c.y).length() <= rad:
				img.set_pixel(x, y, col)

func _ring_glyph(img, c, rad, col):
	for y in range(int(c.y - rad - 2), int(c.y + rad + 2)):
		for x in range(int(c.x - rad - 2), int(c.x + rad + 2)):
			if abs(Vector2(x - c.x, y - c.y).length() - rad) <= 1.6:
				img.set_pixel(x, y, col)

func _tri(img, a, b, cc):
	var min_x = int(min(a.x, min(b.x, cc.x)))
	var max_x = int(max(a.x, max(b.x, cc.x)))
	var min_y = int(min(a.y, min(b.y, cc.y)))
	var max_y = int(max(a.y, max(b.y, cc.y)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if _in_tri(Vector2(x, y), a, b, cc):
				img.set_pixel(x, y, glyph)

func _in_tri(p, a, b, c):
	var d1 = _sign(p, a, b)
	var d2 = _sign(p, b, c)
	var d3 = _sign(p, c, a)
	var has_neg = d1 < 0 or d2 < 0 or d3 < 0
	var has_pos = d1 > 0 or d2 > 0 or d3 > 0
	return not (has_neg and has_pos)

func _sign(p, a, b):
	return (p.x - b.x) * (a.y - b.y) - (a.x - b.x) * (p.y - b.y)
