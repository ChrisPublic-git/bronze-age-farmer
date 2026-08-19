extends SceneTree

## Placeholder art for the ranged/hunting unit: a missile (arrow/dart), a
## hare, and a raw-meat ground drop. Muted palette to match.
## Run: Godot --headless --path <abs> -s tools/gen_hunting_art.gd

func _init():
	_arrow()
	_hare()
	_meat()
	print("HUNTING ART: DONE")
	quit(0)

## 12x4 dart pointing +x (projectile rotates to its heading).
func _arrow():
	var img = Image.create(12, 4, false, Image.FORMAT_RGBA8)
	var shaft = Color("6e553a")
	var head = Color("9aa0a6")
	img.fill_rect(Rect2i(0, 1, 9, 2), shaft)
	img.fill_rect(Rect2i(9, 0, 3, 4), head)
	img.set_pixel(0, 0, shaft)
	img.set_pixel(1, 3, shaft)
	img.save_png("res://assets/objects/placeholder/arrow.png")

## SUPERSEDED 2026-08-18: hare.png is now final ChatGPT-generated art from
## BronzeAgeFarmer_ArtDrop (see STYLE_BIBLE.md) — calling this overwrites it
## with the older procedural placeholder. _arrow() and _meat() below are
## still current/live.
## 16x12 hare, feet at the bottom row.
func _hare():
	var img = Image.create(16, 12, false, Image.FORMAT_RGBA8)
	var fur = Color("9a8563")
	var fur_dk = Color("7c6a4c")
	var eye = Color("2e241c")
	# body
	for y in range(5, 11):
		for x in range(3, 13):
			var d = Vector2((x - 8) / 6.0, (y - 8) / 3.5).length()
			if d <= 1.0:
				img.set_pixel(x, y, fur if d < 0.7 else fur_dk)
	# head
	img.fill_rect(Rect2i(10, 4, 4, 4), fur)
	img.set_pixel(12, 5, eye)
	# ears
	img.fill_rect(Rect2i(10, 0, 1, 4), fur_dk)
	img.fill_rect(Rect2i(12, 0, 1, 4), fur_dk)
	img.save_png("res://assets/characters/placeholder/hare.png")

## 12x8 meat chunk.
func _meat():
	var img = Image.create(12, 8, false, Image.FORMAT_RGBA8)
	var meat = Color("9a4a3f")
	var meat_dk = Color("7c3a32")
	var bone = Color("d8cdb0")
	for y in 8:
		for x in 12:
			var d = Vector2((x - 6) / 5.5, (y - 4) / 3.5).length()
			if d <= 1.0:
				img.set_pixel(x, y, meat if d < 0.6 else meat_dk)
	img.set_pixel(2, 4, bone)
	img.set_pixel(3, 4, bone)
	img.save_png("res://assets/objects/placeholder/raw_meat.png")
