extends Node2D

## A permanent scorch left by a lightning strike (Weather autoload) — a
## CPU-drawn burnt patch on the ground, low z so it reads as damage to the
## earth rather than an object sitting on it. Persisted via SaveManager
## ("persist_node" group); position is all SaveManager needs to restore, so
## save_data/apply_save are no-ops.

@onready var sprite = $Sprite

func _ready():
	add_to_group("persist_node")
	z_index = -1
	sprite.texture = _scorch_texture()

## A rough, singed-earth blot — irregular so it doesn't read as a stamped
## decal. Seeded from position so scorch marks aren't all identical.
func _scorch_texture() -> ImageTexture:
	var size := 28
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(position.x * 13.0 + position.y * 7.0) + 1
	var center := Vector2(size / 2.0, size / 2.0)
	for y in size:
		for x in size:
			var jitter = rng.randf_range(-2.2, 2.2)
			var d = Vector2(x, y).distance_to(center) + jitter
			var a = clampf(1.0 - d / (size * 0.42), 0.0, 0.78)
			img.set_pixel(x, y, Color(0.09, 0.07, 0.06, a))
	return ImageTexture.create_from_image(img)

func save_data():
	return {}

func apply_save(_data):
	pass
