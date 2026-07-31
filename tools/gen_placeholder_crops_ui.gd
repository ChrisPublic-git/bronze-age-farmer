extends SceneTree

## Placeholder crop sheet (emmer wheat, 5 growth stages) and diegetic UI art
## (wood token board + clay tokens) in the Cainos palette.
## Run: Godot --headless --path . -s tools/gen_placeholder_crops_ui.gd

var soil_green = Color("6f7a33")
var stalk = Color("8a8f3c")
var gold = Color("c9a84c")
var wood = Color("4a3522")
var wood_edge = Color("6e553a")
var clay = Color("a8977a")
var clay_dark = Color("7c6e57")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/objects/placeholder"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/ui/placeholder"))
	_emmer_sheet()
	_board()
	_token("timber", Color("6e553a"))
	_token("flint", Color("9aa0a6"))
	_token("emmer", gold)
	_token("generic", Color("5d6660"))
	print("CROP/UI ART: DONE")
	quit(0)

## 5 cells of 16x24; stage 0 = sprout, stage 4 = golden and harvest-ready.
func _emmer_sheet():
	var img = Image.create(16 * 5, 24, false, Image.FORMAT_RGBA8)
	for stage in 5:
		var ox = stage * 16
		var height = 3 + stage * 5
		var color = gold if stage == 4 else stalk
		for i in 3:
			var x = ox + 4 + i * 4
			img.fill_rect(Rect2i(x, 23 - height, 1, height), color)
			if stage >= 2:
				img.set_pixel(x - 1, 23 - height + 1, color)
				img.set_pixel(x + 1, 23 - height + 2, color)
			if stage == 4:
				img.fill_rect(Rect2i(x - 1, 23 - height - 2, 3, 3), gold)
		img.fill_rect(Rect2i(ox + 2, 22, 12, 2), soil_green)
	img.save_png("res://assets/objects/placeholder/emmer_sheet.png")

func _board():
	var img = Image.create(160, 44, false, Image.FORMAT_RGBA8)
	img.fill(wood_edge)
	img.fill_rect(Rect2i(2, 2, 156, 40), wood)
	for gy in [10, 22, 34]:
		img.fill_rect(Rect2i(4, gy, 152, 1), Color(0, 0, 0, 0.15))
	img.save_png("res://assets/ui/placeholder/board.png")

func _token(token_name, glyph_color):
	var img = Image.create(18, 18, false, Image.FORMAT_RGBA8)
	for y in 18:
		for x in 18:
			var d = Vector2(x - 9, y - 9).length()
			if d <= 8.0:
				img.set_pixel(x, y, clay if d <= 6.5 else clay_dark)
	img.fill_rect(Rect2i(5, 7, 8, 4), glyph_color)
	img.save_png("res://assets/ui/placeholder/token_%s.png" % token_name)
