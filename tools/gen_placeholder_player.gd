extends SceneTree

## Generates a placeholder 4-direction player sheet (Cainos-palette, slim
## naturalistic proportions per the art brief — not chibi).
## Layout: 32x32 cells; rows = down/up/side; cols = idle(0), walk(1-2),
## action(3-5). Side row faces right; left is flip_h.
## Run: Godot --headless --path . -s tools/gen_placeholder_player.gd

const CELL = 32

var skin = Color("c9a889")
var tunic = Color("8a7a5f")
var hair = Color("4a3a2c")
var eye = Color("2e241c")
var tool_c = Color("9aa0a6")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/placeholder"))
	var img = Image.create(CELL * 6, CELL * 3, false, Image.FORMAT_RGBA8)
	for row in 3:
		for col in 6:
			_draw_pose(img, col, row)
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
	img.fill_rect(Rect2i(ox + 12, oy + 25 - left_up, 3, 5), hair)
	img.fill_rect(Rect2i(ox + 17, oy + 25 - right_up, 3, 5), hair)
	# torso: slim tunic
	img.fill_rect(Rect2i(ox + 11, oy + 13 - bob, 10, 12), tunic)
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
