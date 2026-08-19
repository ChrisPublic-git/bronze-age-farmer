extends SceneTree

## SUPERSEDED 2026-08-18: assets/characters/placeholder/{villager,smith,
## elder,weaver,bard,trader}.png are now final ChatGPT-generated art from
## BronzeAgeFarmer_ArtDrop (see STYLE_BIBLE.md). Re-running this script
## overwrites them with the older procedural placeholders — don't, unless
## intentionally reverting.
##
## Placeholder villager sprites (single-frame standing, 2.0 style-bible
## palette — see STYLE_BIBLE.md "Character roster", naturalistic slim
## proportions, not chibi). Feet at the bottom row. Each named character
## carries one small held/worn prop so it reads distinctly even at this
## tiny resolution, matching the concept sheet's "one prop each" brief.
## Run: Godot --headless --path . -s tools/gen_placeholder_villagers.gd

var skin = Color("c9a889")
var skin_old = Color("bda588")
var trousers = Color("332b1f")
var wood = Color("5c4a34")
var brass = Color("c9a04a")

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/characters/placeholder"))
	# generic worker — plain, unremarkable by design ("part of the whole")
	_villager("villager", Color("8a7a5f"), Color("4a3a2c"), skin, false, "pitchfork")
	# Forge-Mistress Senna — broad, dark leather apron, hammer
	_villager("smith", Color("4a3a2c"), Color("2e241c"), skin, true, "hammer")
	# Elder Mara — grey hair, blue-gray shawl, staff
	_villager("elder", Color("5c6470"), Color("d8d8d8"), skin_old, false, "staff")
	# The Weaver — olive-green dress, basket of wool
	_villager("weaver", Color("6f6b45"), Color("4a3a2c"), skin, false, "basket")
	# The Bard — blue-gray robe, small lyre
	_villager("bard", Color("5c6470"), Color("4a3a2c"), skin, false, "lyre")
	# Trader Ea-Nasir — tan traveling robe, cap, goods pouch
	_villager("trader", Color("a08d64"), Color("6f5b3e"), skin, false, "pouch")
	print("VILLAGER ART: DONE")
	quit(0)

func _villager(villager_name, tunic, hair, skin_tone, broad, prop):
	var w = 22
	var img = Image.create(w, 30, false, Image.FORMAT_RGBA8)
	var body_w = 12 if broad else 9
	var bx = (w - body_w) / 2
	# legs
	img.fill_rect(Rect2i(bx + 1, 25, 3, 5), trousers)
	img.fill_rect(Rect2i(bx + body_w - 4, 25, 3, 5), trousers)
	# tunic
	img.fill_rect(Rect2i(bx, 12, body_w, 13), tunic)
	# head
	img.fill_rect(Rect2i(bx + (body_w - 8) / 2, 3, 8, 9), skin_tone)
	# hair cap
	img.fill_rect(Rect2i(bx + (body_w - 8) / 2, 3, 8, 3), hair)
	# eyes
	var head_x = bx + (body_w - 8) / 2
	img.set_pixel(head_x + 2, 8, Color("2e241c"))
	img.set_pixel(head_x + 6, 8, Color("2e241c"))
	_prop(img, prop, bx, body_w)
	img.save_png("res://assets/characters/placeholder/%s.png" % villager_name)

## One small held/worn detail per character, drawn just outside the body
## silhouette on the right side (except pouch/basket, held low in front).
func _prop(img, kind, bx, body_w):
	var rx = bx + body_w
	match kind:
		"staff":
			img.fill_rect(Rect2i(rx + 1, 5, 1, 22), wood)
		"hammer":
			img.fill_rect(Rect2i(rx, 16, 1, 6), wood)
			img.fill_rect(Rect2i(rx, 14, 3, 3), Color("6a6f75"))
		"pitchfork":
			img.fill_rect(Rect2i(rx + 1, 8, 1, 17), wood)
			img.fill_rect(Rect2i(rx, 8, 3, 1), Color("6a6f75"))
		"basket":
			img.fill_rect(Rect2i(rx - 1, 19, 5, 4), Color("8a6f45"))
			img.fill_rect(Rect2i(rx, 16, 3, 3), Color("dcd0b0"))
		"lyre":
			img.fill_rect(Rect2i(rx, 15, 4, 6), wood)
			img.set_pixel(rx + 1, 17, brass)
			img.set_pixel(rx + 2, 18, brass)
		"pouch":
			img.fill_rect(Rect2i(rx - 2, 20, 4, 4), Color("6f5b3e"))
			img.set_pixel(rx - 1, 20, brass)
