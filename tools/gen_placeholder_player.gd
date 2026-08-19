extends SceneTree

## SUPERSEDED 2026-08-18: assets/characters/placeholder/player_sheet.png is
## now the final ChatGPT-generated art from BronzeAgeFarmer_ArtDrop (see
## STYLE_BIBLE.md), same 8x3 grid layout as this script draws. Re-running
## this script overwrites it with the older procedural placeholder — don't,
## unless intentionally reverting.
##
## Generates a placeholder 4-direction player sheet — 2.0 style bible palette
## (STYLE_BIBLE.md "Young Chieftain": blue-gray shoulder cloak with a clasp,
## leather belt, dark trousers), slim naturalistic proportions — not chibi.
## Layout: 32x32 cells; rows = down/up/side; cols = idle(0), walk(1-2),
## action(3-5), swim(6-7 — body submerged to the chest, arms stroking).
## Side row faces right; left is flip_h.
## Run: Godot --headless --path . -s tools/gen_placeholder_player.gd

const CELL = 32

var skin = Color("c9a889")
var tunic = Color("6f6b45")       # olive/khaki tunic
var trousers = Color("332b1f")    # dark brown trousers
var cloak = Color("5c6470")       # blue-gray shoulder cloak
var clasp = Color("c9a04a")       # brass clasp accent
var belt = Color("2e241c")
var hair = Color("4a3a2c")
var eye = Color("2e241c")
var tool_c = Color("9aa0a6")
var surface = Color("bcd6dc")
var glint = Color("dcecf0")
var submerged = Color(0.42, 0.6, 0.72, 0.5)  # body seen through the water

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/placeholder"))
	var img = Image.create(CELL * 8, CELL * 3, false, Image.FORMAT_RGBA8)
	for row in 3:
		for col in 6:
			_draw_pose(img, col, row)
		_draw_swim(img, 6, row)
		_draw_swim(img, 7, row)
	img.save_png("res://assets/characters/placeholder/player_sheet.png")
	print("PLAYER SHEET: DONE")
	quit(0)

func _draw_pose(img, col, row):
	var ox = col * CELL
	var oy = row * CELL
	var bob = 0
	var lead_leg = -1  # -1 none, 0 left, 1 right
	if col == 1:
		lead_leg = 0
		bob = 1
	elif col == 2:
		lead_leg = 1
		bob = 1

	# legs: two 3px columns, feet on y=29 (node origin = ground contact)
	var left_up = 1 if lead_leg == 0 else 0
	var right_up = 1 if lead_leg == 1 else 0
	img.fill_rect(Rect2i(ox + 12, oy + 25 - left_up, 3, 5), trousers)
	img.fill_rect(Rect2i(ox + 17, oy + 25 - right_up, 3, 5), trousers)
	# torso: olive tunic
	img.fill_rect(Rect2i(ox + 11, oy + 13 - bob, 10, 12), tunic)
	# shoulder cloak + brass clasp — full back coverage when facing away,
	# a single trailing wedge on the near side otherwise
	if row == 1:
		img.fill_rect(Rect2i(ox + 11, oy + 13 - bob, 10, 7), cloak)
	else:
		img.fill_rect(Rect2i(ox + 11, oy + 13 - bob, 3, 11), cloak)
		img.set_pixel(ox + 13, oy + 13 - bob, clasp)
	# belt
	img.fill_rect(Rect2i(ox + 11, oy + 22 - bob, 10, 1), belt)
	# head
	img.fill_rect(Rect2i(ox + 12, oy + 5 - bob, 8, 8), skin)
	# hair cap; covers face fully on "up" row
	img.fill_rect(Rect2i(ox + 12, oy + 5 - bob, 8, 3), hair)
	if row == 1:
		img.fill_rect(Rect2i(ox + 12, oy + 5 - bob, 8, 6), hair)
	elif row == 0:
		img.set_pixel(ox + 14, oy + 10 - bob, eye)
		img.set_pixel(ox + 18, oy + 10 - bob, eye)
	else:
		img.set_pixel(ox + 18, oy + 10 - bob, eye)

	# action frames: a simple tool stroke extending in the facing direction
	if col >= 3:
		var reach = (col - 2) * 3
		match row:
			0:
				img.fill_rect(Rect2i(ox + 20, oy + 18, 2, reach), tool_c)
			1:
				img.fill_rect(Rect2i(ox + 10, oy + 16 - reach, 2, reach), tool_c)
			2:
				img.fill_rect(Rect2i(ox + 20, oy + 16, reach, 2), tool_c)

## Swim pose: the body submerged to the chest — no legs (they're under the
## surface), the lower torso only a faint shape seen through the water, the
## head and shoulders above a rippling waterline, and arms mid-stroke. Two
## columns (6,7) are the two phases of a slow stroke. cols: 6 = arms tucked,
## 7 = arms reaching + a shallow head-bob, so the loop treads water.
func _draw_swim(img, col, row):
	var ox = col * CELL
	var oy = row * CELL
	var phase = col - 6          # 0 or 1
	var bob = phase             # head dips a pixel mid-stroke
	var wl = 17                 # waterline within the cell

	# lower body as a faint, wavering shape beneath the surface (no legs)
	for y in range(wl, 27):
		var half = 5 - int(absf(sin((y + phase) * 0.9)) * 2.0)
		for x in range(16 - half, 16 + half):
			_blend_px(img, ox + x, oy + y, submerged)

	# head + hair above the water
	img.fill_rect(Rect2i(ox + 12, oy + 6 - bob, 8, 8), skin)
	img.fill_rect(Rect2i(ox + 12, oy + 6 - bob, 8, 3), hair)
	if row == 1:
		img.fill_rect(Rect2i(ox + 12, oy + 6 - bob, 8, 6), hair)  # facing away
	elif row == 0:
		img.set_pixel(ox + 14, oy + 11 - bob, eye)
		img.set_pixel(ox + 18, oy + 11 - bob, eye)
	else:
		img.set_pixel(ox + 18, oy + 11 - bob, eye)

	# shoulders / upper torso down to the waterline
	img.fill_rect(Rect2i(ox + 11, oy + 13 - bob, 10, wl - (13 - bob)), tunic)

	# arms mid-stroke (skin), by facing
	if row == 2:  # side, facing right
		var reach = 4 + phase * 3
		img.fill_rect(Rect2i(ox + 20, oy + 14, reach, 2), skin)
	else:         # down / up: both arms sweep outward on the reach frame
		var out = phase * 2
		img.fill_rect(Rect2i(ox + 8 - out, oy + 14, 3, 2), skin)
		img.fill_rect(Rect2i(ox + 21 + out, oy + 14, 3, 2), skin)

	# the surface where the body meets the water: a wobbling meniscus + glints
	for x in range(6, 26):
		var yy = oy + wl + int(round(sin((x + phase * 2) * 0.5)))
		_blend_px(img, ox + x, yy, Color(surface.r, surface.g, surface.b, 0.8))
	_blend_px(img, ox + 9 + phase * 2, oy + wl - 1, glint)
	_blend_px(img, ox + 22 - phase * 2, oy + wl + 1, glint)

## Alpha-aware pixel set (fill_rect/set_pixel overwrite; the submerged shape
## and waterline need to blend so the water shows through).
func _blend_px(img, x, y, col):
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	if col.a >= 1.0:
		img.set_pixel(x, y, col)
	else:
		img.set_pixel(x, y, img.get_pixel(x, y).lerp(col, col.a))
