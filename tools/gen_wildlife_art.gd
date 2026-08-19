extends SceneTree

## SUPERSEDED 2026-08-18: assets/characters/placeholder/{deer,boar_wild,
## pheasant,duck}.png are now final ChatGPT-generated art from
## BronzeAgeFarmer_ArtDrop (see STYLE_BIBLE.md). Re-running this script
## overwrites them with the older procedural placeholders — don't, unless
## intentionally reverting.
##
## Placeholder sprites for wild game: deer, boar, pheasant, duck. Muted
## palette, feet at the bottom row (origin = ground contact for Y-sort).
## Run: Godot --headless --path <abs> -s tools/gen_wildlife_art.gd

func _init():
	_deer()
	_boar()
	_pheasant()
	_duck()
	print("WILDLIFE ART: DONE")
	quit(0)

func _blob(img, cx, cy, rx, ry, col):
	for y in range(maxi(0, int(cy - ry)), mini(img.get_height(), int(cy + ry) + 1)):
		for x in range(maxi(0, int(cx - rx)), mini(img.get_width(), int(cx + rx) + 1)):
			if pow((x - cx) / rx, 2) + pow((y - cy) / ry, 2) <= 1.0:
				img.set_pixel(x, y, col)

## 24x28 deer: long legs, body, neck, antlers.
func _deer():
	var img = Image.create(24, 28, false, Image.FORMAT_RGBA8)
	var hide = Color("9a7a52")
	var hide_dk = Color("7c6242")
	var horn = Color("cabf9f")
	for lx in [7, 10, 14, 17]:
		img.fill_rect(Rect2i(lx, 18, 2, 9), hide_dk)
	_blob(img, 12, 15, 8, 5, hide)
	_blob(img, 17, 9, 3, 5, hide)  # neck
	_blob(img, 18, 6, 3, 3, hide)  # head
	img.fill_rect(Rect2i(16, 1, 1, 5), horn)
	img.fill_rect(Rect2i(20, 1, 1, 5), horn)
	img.set_pixel(15, 2, horn)
	img.set_pixel(21, 2, horn)
	img.set_pixel(19, 6, Color("2e241c"))
	img.save_png("res://assets/characters/placeholder/deer.png")

## 22x18 boar: bulky, dark, low to the ground, tusks.
func _boar():
	var img = Image.create(22, 18, false, Image.FORMAT_RGBA8)
	var hair = Color("4a4038")
	var hair_dk = Color("342c26")
	var tusk = Color("d8cdb0")
	for lx in [5, 9, 13, 16]:
		img.fill_rect(Rect2i(lx, 13, 2, 5), hair_dk)
	_blob(img, 11, 9, 9, 5, hair)
	_blob(img, 4, 9, 4, 3, hair_dk)  # snout end
	img.set_pixel(2, 9, tusk)
	img.set_pixel(2, 11, tusk)
	img.set_pixel(6, 7, Color("1a1510"))
	img.save_png("res://assets/characters/placeholder/boar_wild.png")

## 14x14 pheasant: plump body, long tail, small head.
func _pheasant():
	var img = Image.create(16, 14, false, Image.FORMAT_RGBA8)
	var body = Color("8a5a3a")
	var body_dk = Color("6a4028")
	var head = Color("3a5a4a")
	img.fill_rect(Rect2i(6, 12, 1, 2), body_dk)
	img.fill_rect(Rect2i(9, 12, 1, 2), body_dk)
	_blob(img, 8, 8, 5, 4, body)
	img.fill_rect(Rect2i(12, 6, 4, 2), body_dk)  # tail
	_blob(img, 4, 6, 2, 2, head)  # head
	img.set_pixel(3, 6, Color("d8b040"))  # beak
	img.save_png("res://assets/characters/placeholder/pheasant.png")

## 14x12 duck: rounded body, bill.
func _duck():
	var img = Image.create(14, 12, false, Image.FORMAT_RGBA8)
	var body = Color("6a6a58")
	var body_dk = Color("50503f")
	var head = Color("3a4a3a")
	img.fill_rect(Rect2i(5, 10, 1, 2), body_dk)
	img.fill_rect(Rect2i(8, 10, 1, 2), body_dk)
	_blob(img, 7, 7, 5, 3, body)
	_blob(img, 3, 5, 2, 2, head)
	img.set_pixel(1, 5, Color("c8a030"))  # bill
	img.save_png("res://assets/characters/placeholder/duck.png")
