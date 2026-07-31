extends SceneTree

## Draws the inked map of the WHOLE game — every region across the three
## acts and the threshold-barriers between them — straight into an Image on
## the CPU (fully headless; no viewport, no font assets). Saves a 1200x800
## PNG. Run: Godot --headless --path . -s tools/gen_world_map.gd

const W := 1200
const H := 800

const VELLUM := Color("cabf9f")
const VELLUM_EDGE := Color("b8ac86")
const INK := Color("3c3022")
const INK_SOFT := Color("6a5c46")
const WATER := Color("6f8f96")
const WATER_DEEP := Color("52707a")
const FOREST := Color("6a7a3e")
const FOREST_DK := Color("55632f")
const FIELD := Color("9a9a54")
const FEN := Color("7d8a6a")
const STONE := Color("8a857c")
const STONE_DK := Color("6f6a62")
const SNOW := Color("d8d4cc")
const GOLD := Color("c9a84c")
const ROUTE := Color("9a5540")
const THATCH := Color("8a7a4f")
const THATCH_LT := Color("a89a63")

var img: Image

func _init() -> void:
	img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(VELLUM)

	_sea()
	_river()
	_ellipse_fill(Vector2(905, 150), 95, 52, WATER)
	_wetland()
	_fields()
	_forest()
	_mountains()
	_routes()
	_wall()
	_home_village()
	_fen_village()
	_lake_village()
	_tidal_island()
	_shining_city()
	_crater()
	_pleiades()
	_frame()
	_labels()

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets"))
	var err := img.save_png("res://assets/world_map.png")
	if err != OK:
		err = img.save_png("res://world_map.png")  # fallback: project root
	print("WORLD MAP: DONE err=", err)
	quit(0)

# ---------- regions ----------

func _sea() -> void:
	_poly_fill(PackedVector2Array([
		Vector2(720, H), Vector2(760, 700), Vector2(860, 640),
		Vector2(980, 600), Vector2(1120, 560), Vector2(W, 520),
		Vector2(W, H),
	]), WATER)
	for i in 9:
		_ring(Vector2(1120 - i * 40, 560 + i * 22), 9, 2, WATER_DEEP, true)

func _river() -> void:
	var pts := [
		Vector2(610, 150), Vector2(600, 240), Vector2(624, 330),
		Vector2(600, 400), Vector2(640, 480), Vector2(700, 560),
		Vector2(760, 650), Vector2(820, 730),
	]
	for i in pts.size() - 1:
		_line(pts[i], pts[i + 1], 13, WATER)
	for i in pts.size() - 1:
		_line(pts[i], pts[i + 1], 2, WATER_DEEP)

func _wetland() -> void:
	_poly_fill(PackedVector2Array([
		Vector2(640, 470), Vector2(740, 500), Vector2(820, 560),
		Vector2(800, 660), Vector2(700, 690), Vector2(630, 620),
		Vector2(620, 520),
	]), FEN)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 60:
		var p := Vector2(rng.randf_range(632, 808), rng.randf_range(505, 665))
		_line(p, p + Vector2(0, -6), 1, FOREST_DK)

func _fields() -> void:
	img.fill_rect(Rect2i(120, 300, 180, 130), FIELD)
	for i in 6:
		var x := 135 + i * 26
		_line(Vector2(x, 306), Vector2(x, 424), 1, FOREST_DK)

func _forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 95:
		var p := Vector2(rng.randf_range(360, 540), rng.randf_range(185, 430))
		if p.distance_to(Vector2(470, 250)) < 34:
			continue
		var r := rng.randf_range(7, 11)
		_line(p, p + Vector2(0, r * 0.6), 2, INK_SOFT)
		_disc(p, r, FOREST_DK)
		_disc(p - Vector2(r * 0.25, r * 0.25), r * 0.7, FOREST)

func _mountains() -> void:
	for m in [[Vector2(690, 170), 60, 90], [Vector2(760, 150), 70, 110],
			[Vector2(840, 165), 66, 96], [Vector2(910, 170), 58, 84],
			[Vector2(1000, 175), 64, 92]]:
		var c: Vector2 = m[0]
		var half: int = m[1]
		var ht: int = m[2]
		_poly_fill(PackedVector2Array([
			c + Vector2(-half, 0), c + Vector2(0, -ht), c + Vector2(half, 0)]), STONE)
		_poly_fill(PackedVector2Array([
			c + Vector2(0, -ht), c + Vector2(half * 0.28, -ht * 0.55),
			c + Vector2(-half * 0.12, -ht * 0.55)]), SNOW)

func _crater() -> void:
	_ring(Vector2(470, 250), 15, 2, ROUTE, false)
	_line(Vector2(430, 216), Vector2(470, 250), 2, GOLD)

# ---------- settlements ----------

func _roundhouse(p: Vector2, r: float) -> void:
	_disc(p, r, THATCH)
	_disc(p - Vector2(r * 0.25, r * 0.25), r * 0.62, THATCH_LT)
	_ellipse_ring(p, r, r, INK_SOFT)
	img.fill_rect(Rect2i(int(p.x) - 2, int(p.y + r - 3), 4, 4), INK)

func _home_village() -> void:
	_ellipse_ring(Vector2(210, 360), 92, 66, INK_SOFT)
	_roundhouse(Vector2(210, 356), 22)
	_roundhouse(Vector2(163, 330), 13)
	_roundhouse(Vector2(256, 334), 13)
	_roundhouse(Vector2(174, 392), 13)
	_roundhouse(Vector2(250, 390), 13)

func _pile(p: Vector2) -> void:
	_line(p + Vector2(-7, 12), p + Vector2(-7, -2), 2, INK_SOFT)
	_line(p + Vector2(7, 12), p + Vector2(7, -2), 2, INK_SOFT)
	_disc(p - Vector2(0, 4), 11, THATCH)
	_ellipse_ring(p - Vector2(0, 4), 11, 11, INK_SOFT)

func _fen_village() -> void:
	_ellipse_ring(Vector2(715, 585), 66, 42, INK_SOFT)
	_pile(Vector2(690, 575)); _pile(Vector2(726, 566))
	_pile(Vector2(746, 596)); _pile(Vector2(700, 606))

func _lake_village() -> void:
	_pile(Vector2(885, 150)); _pile(Vector2(921, 146)); _pile(Vector2(905, 172))

func _tidal_island() -> void:
	var base := Vector2(1010, 630)
	_ellipse_fill(base, 46, 22, Color("7a8560"))
	_poly_fill(PackedVector2Array([
		base + Vector2(-26, 0), base + Vector2(0, -50), base + Vector2(26, 0)]), STONE)
	img.fill_rect(Rect2i(int(base.x) - 6, int(base.y) - 46, 12, 16), STONE_DK)

func _shining_city() -> void:
	var c := Vector2(1095, 205)
	for i in 6:
		_disc(c, 66 - i * 9, Color(0.79, 0.66, 0.30, 0.05))
	for t in [[-26, 46], [-8, 66], [12, 54], [30, 40]]:
		img.fill_rect(Rect2i(int(c.x) + t[0], int(c.y) - t[1], 14, t[1]), GOLD)

# ---------- routes & barriers ----------

func _routes() -> void:
	for seg in [[Vector2(300, 360), Vector2(360, 350)], [Vector2(360, 350), Vector2(470, 320)],
			[Vector2(470, 320), Vector2(600, 385)], [Vector2(600, 385), Vector2(700, 560)],
			[Vector2(285, 300), Vector2(760, 175)], [Vector2(760, 175), Vector2(895, 155)],
			[Vector2(760, 610), Vector2(985, 632)]]:
		_dashed(seg[0], seg[1], ROUTE, 7)
	_dashed(Vector2(800, 520), Vector2(1070, 240), Color(ROUTE.r, ROUTE.g, ROUTE.b, 0.5), 11)

func _wall() -> void:
	_dashed(Vector2(350, 180), Vector2(350, 340), INK, 5, 3)
	_dashed(Vector2(350, 380), Vector2(350, 520), INK, 5, 3)
	_disc(Vector2(600, 385), 5, ROUTE)
	_disc(Vector2(760, 168), 5, ROUTE)

func _pleiades() -> void:
	var c := Vector2(140, 128)
	var s := [Vector2(0, 12), Vector2(14, 2), Vector2(26, 10), Vector2(40, -6),
			Vector2(52, 6), Vector2(66, -10), Vector2(80, 0)]
	for i in s.size():
		_disc(c + s[i], 2.6 if i % 2 else 1.7, INK)

func _frame() -> void:
	_rect_outline(Rect2i(6, 6, W - 12, H - 12), 4, VELLUM_EDGE)
	_rect_outline(Rect2i(14, 14, W - 28, H - 28), 2, INK_SOFT)

# ---------- primitives ----------

func _disc(c: Vector2, r: float, col: Color) -> void:
	var r2 := r * r
	for y in range(maxi(0, int(c.y - r)), mini(H, int(c.y + r) + 1)):
		for x in range(maxi(0, int(c.x - r)), mini(W, int(c.x + r) + 1)):
			if Vector2(x - c.x, y - c.y).length_squared() <= r2:
				_blend(x, y, col)

func _ring(c: Vector2, r: float, thick: float, col: Color, filled_bg: bool) -> void:
	for y in range(maxi(0, int(c.y - r - thick)), mini(H, int(c.y + r + thick) + 1)):
		for x in range(maxi(0, int(c.x - r - thick)), mini(W, int(c.x + r + thick) + 1)):
			var d := Vector2(x - c.x, y - c.y).length()
			if abs(d - r) <= thick:
				_blend(x, y, col)

func _ellipse_fill(c: Vector2, rx: float, ry: float, col: Color) -> void:
	for y in range(maxi(0, int(c.y - ry)), mini(H, int(c.y + ry) + 1)):
		for x in range(maxi(0, int(c.x - rx)), mini(W, int(c.x + rx) + 1)):
			var e := pow((x - c.x) / rx, 2) + pow((y - c.y) / ry, 2)
			if e <= 1.0:
				_blend(x, y, col)

func _ellipse_ring(c: Vector2, rx: float, ry: float, col: Color) -> void:
	for y in range(maxi(0, int(c.y - ry - 2)), mini(H, int(c.y + ry + 2) + 1)):
		for x in range(maxi(0, int(c.x - rx - 2)), mini(W, int(c.x + rx + 2) + 1)):
			var e := sqrt(pow((x - c.x) / rx, 2) + pow((y - c.y) / ry, 2))
			if abs(e - 1.0) * min(rx, ry) <= 1.4:
				_blend(x, y, col)

func _line(a: Vector2, b: Vector2, thick: float, col: Color) -> void:
	var steps := int(a.distance_to(b)) + 1
	for i in steps + 1:
		var p := a.lerp(b, float(i) / steps)
		if thick <= 1.0:
			_blend(int(p.x), int(p.y), col)
		else:
			_disc(p, thick * 0.5, col)

func _dashed(a: Vector2, b: Vector2, col: Color, dash: int, thick := 2) -> void:
	var total := int(a.distance_to(b))
	var i := 0
	while i < total:
		var p0 := a.lerp(b, float(i) / total)
		var p1 := a.lerp(b, float(mini(i + dash, total)) / total)
		_line(p0, p1, thick, col)
		i += dash * 2

func _rect_outline(r: Rect2i, thick: int, col: Color) -> void:
	img.fill_rect(Rect2i(r.position.x, r.position.y, r.size.x, thick), col)
	img.fill_rect(Rect2i(r.position.x, r.position.y + r.size.y - thick, r.size.x, thick), col)
	img.fill_rect(Rect2i(r.position.x, r.position.y, thick, r.size.y), col)
	img.fill_rect(Rect2i(r.position.x + r.size.x - thick, r.position.y, thick, r.size.y), col)

func _poly_fill(pts: PackedVector2Array, col: Color) -> void:
	var min_y := H
	var max_y := 0
	for p in pts:
		min_y = mini(min_y, int(p.y))
		max_y = maxi(max_y, int(p.y))
	min_y = maxi(min_y, 0)
	max_y = mini(max_y, H - 1)
	for y in range(min_y, max_y + 1):
		var xs: Array = []
		for i in pts.size():
			var a := pts[i]
			var b := pts[(i + 1) % pts.size()]
			if (a.y <= y and b.y > y) or (b.y <= y and a.y > y):
				xs.append(a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var k := 0
		while k + 1 < xs.size():
			for x in range(maxi(0, int(xs[k])), mini(W, int(xs[k + 1]) + 1)):
				_blend(x, y, col)
			k += 2

func _blend(x: int, y: int, col: Color) -> void:
	if x < 0 or y < 0 or x >= W or y >= H:
		return
	if col.a >= 1.0:
		img.set_pixel(x, y, col)
	else:
		img.set_pixel(x, y, img.get_pixel(x, y).lerp(col, col.a))

# ---------- 3x5 bitmap font ----------

const FONT := {
	" ": [0, 0, 0, 0, 0], "A": [2, 5, 7, 5, 5], "B": [6, 5, 6, 5, 6],
	"C": [3, 4, 4, 4, 3], "D": [6, 5, 5, 5, 6], "E": [7, 4, 6, 4, 7],
	"F": [7, 4, 6, 4, 4], "G": [3, 4, 5, 5, 3], "H": [5, 5, 7, 5, 5],
	"I": [7, 2, 2, 2, 7], "J": [1, 1, 1, 5, 2], "K": [5, 5, 6, 5, 5],
	"L": [4, 4, 4, 4, 7], "M": [5, 7, 7, 5, 5], "N": [5, 7, 7, 7, 5],
	"O": [2, 5, 5, 5, 2], "P": [6, 5, 6, 4, 4], "Q": [2, 5, 5, 6, 3],
	"R": [6, 5, 6, 5, 5], "S": [3, 4, 2, 1, 6], "T": [7, 2, 2, 2, 2],
	"U": [5, 5, 5, 5, 7], "V": [5, 5, 5, 5, 2], "W": [5, 5, 7, 7, 5],
	"X": [5, 5, 2, 5, 5], "Y": [5, 5, 2, 2, 2], "Z": [7, 1, 2, 4, 7],
	"0": [2, 5, 5, 5, 2], "1": [2, 6, 2, 2, 7], "2": [6, 1, 2, 4, 7],
	"3": [6, 1, 2, 1, 6], "4": [5, 5, 7, 1, 1], "5": [7, 4, 6, 1, 6],
	"6": [3, 4, 6, 5, 2], "7": [7, 1, 2, 2, 2], "8": [2, 5, 2, 5, 2],
	"9": [2, 5, 3, 1, 6], "-": [0, 0, 7, 0, 0], ".": [0, 0, 0, 0, 4],
	"(": [1, 2, 2, 2, 1], ")": [4, 2, 2, 2, 4], "\"": [5, 5, 0, 0, 0],
	"'": [2, 2, 0, 0, 0], ",": [0, 0, 0, 2, 4], "/": [1, 1, 2, 4, 4],
}

func _text(s: String, pos: Vector2, scale: int, col: Color) -> void:
	var cx := int(pos.x)
	for ch in s.to_upper():
		var glyph: Array = FONT.get(ch, FONT[" "])
		for row in 5:
			var bits: int = glyph[row]
			for c in 3:
				if bits & (4 >> c):
					img.fill_rect(Rect2i(cx + c * scale, int(pos.y) + row * scale, scale, scale), col)
		cx += 4 * scale

func _labels() -> void:
	_text("THE VALLEY", Vector2(478, 26), 5, INK)
	_text("A MAP OF THE WHOLE GAME", Vector2(486, 62), 2, INK_SOFT)
	_text("THE SEVEN SISTERS", Vector2(96, 152), 2, INK_SOFT)
	_text("SOWING STAR", Vector2(112, 170), 2, INK_SOFT)
	_text("HOME VILLAGE", Vector2(150, 450), 3, INK)
	_text("THE SAD LITTLE VALLEY", Vector2(150, 474), 2, INK_SOFT)
	_text("THE DEEP WOODS", Vector2(384, 150), 3, INK)
	_text("OLD MR. BROWN", Vector2(398, 440), 2, INK_SOFT)
	_text("SKY-STONE", Vector2(408, 210), 2, ROUTE)
	_text("THE WALL", Vector2(288, 150), 2, INK)
	_text("THE FORD", Vector2(614, 372), 2, ROUTE)
	_text("THE PASS", Vector2(690, 116), 2, INK)
	_text("OTZI", Vector2(742, 196), 2, INK_SOFT)
	_text("THE FEN VILLAGE", Vector2(632, 642), 3, INK)
	_text("MUST FARM", Vector2(660, 666), 2, INK_SOFT)
	_text("THE LAKE VILLAGE", Vector2(824, 104), 2, INK)
	_text("THE TIDAL ISLE", Vector2(958, 692), 2, INK)
	_text("LOW TIDE ONLY", Vector2(850, 640), 2, ROUTE)
	_text("THE SHINING CITY", Vector2(1000, 300), 3, Color("b0902e"))
	_text("THE DISTANT KINGDOM", Vector2(1004, 324), 2, INK_SOFT)
	_text("THE SEA", Vector2(1050, 500), 3, WATER_DEEP)
	_text("THE RIVER", Vector2(520, 452), 2, WATER_DEEP)
