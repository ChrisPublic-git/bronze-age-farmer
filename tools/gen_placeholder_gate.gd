extends SceneTree

## Placeholder wall gate — a waist-high stone wall segment with a gap,
## the threshold motif made visible. Run:
##   Godot --headless --path . -s tools/gen_placeholder_gate.gd

func _init():
	var stone = Color("9aa0a6")
	var stone_dark = Color("7c8288")
	var moss = Color("7c8434")
	var img = Image.create(34, 20, false, Image.FORMAT_RGBA8)
	for seg in [Rect2i(0, 6, 13, 14), Rect2i(21, 6, 13, 14)]:
		img.fill_rect(seg, stone_dark)
		img.fill_rect(Rect2i(seg.position.x + 1, seg.position.y + 1, seg.size.x - 2, seg.size.y - 2), stone)
		for row in range(seg.position.y + 3, seg.end.y, 4):
			img.fill_rect(Rect2i(seg.position.x + 1, row, seg.size.x - 2, 1), stone_dark)
	img.fill_rect(Rect2i(2, 5, 4, 2), moss)
	img.fill_rect(Rect2i(26, 5, 3, 2), moss)
	img.save_png("res://assets/objects/placeholder/gate.png")
	print("GATE ART: DONE")
	quit(0)
