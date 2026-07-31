extends SceneTree

## Phase 9 placeholder art: hand-slot tool tokens (which tool is held —
## diegetic, on the token board, not a HUD) and the save-fire stone.
## Run: Godot --headless --path . -s tools/gen_phase9_art.gd

var clay = Color("a8977a")
var clay_dark = Color("7c6e57")

func _init():
	_token("tool_none", Color("5d6660"))
	_token("tool_axe", Color("6e553a"))
	_token("tool_till", Color("59402a"))
	_token("tool_water", Color("50707c"))
	_token("tool_sickle", Color("c9a84c"))
	_token("tool_horn", Color("e0d3b0"))
	_save_stone()
	print("PHASE9 ART: DONE")
	quit(0)

func _token(token_name, glyph_color):
	var img = Image.create(18, 18, false, Image.FORMAT_RGBA8)
	for y in 18:
		for x in 18:
			var d = Vector2(x - 9, y - 9).length()
			if d <= 8.0:
				img.set_pixel(x, y, clay if d <= 6.5 else clay_dark)
	img.fill_rect(Rect2i(7, 4, 3, 9), glyph_color)
	img.fill_rect(Rect2i(5, 4, 7, 3), glyph_color)
	img.save_png("res://assets/ui/placeholder/token_%s.png" % token_name)

## 16x16 hearthstone ring with banked embers.
func _save_stone():
	var img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var stone = Color("7c8288")
	var ember = Color("d08770")
	var ember_hot = Color("f2c14e")
	for y in 16:
		for x in 16:
			var d = Vector2(x - 8, y - 10).length()
			if d <= 7.0 and d >= 4.5 and y > 4:
				img.set_pixel(x, y, stone)
	img.fill_rect(Rect2i(6, 9, 4, 3), ember)
	img.set_pixel(7, 9, ember_hot)
	img.set_pixel(9, 10, ember_hot)
	img.save_png("res://assets/objects/placeholder/save_stone.png")
