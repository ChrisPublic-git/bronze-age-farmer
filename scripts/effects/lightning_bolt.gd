extends Node2D

## World-space lightning hazard: a pulsing ground telegraph, then a jagged
## bolt streak down from the sky with a positional thunder crack. Spawned by
## game.gd on Weather.lightning_warning, at the strike position; self-freeing.
## The actual knock (only if the player is still standing on the marked spot
## when the telegraph expires) is resolved by Weather itself via
## player.knock() — this node is visuals/audio only.

const THUNDER := preload("res://assets/audio/thunder.res")
const BOLT_HEIGHT = 220.0

var _ring: Sprite2D

func setup(telegraph_time: float):
	_ring = Sprite2D.new()
	_ring.texture = _ring_texture()
	_ring.modulate = Color(1.0, 0.95, 0.6, 0.0)
	_ring.scale = Vector2(0.6, 0.6)
	add_child(_ring)
	var fade := create_tween()
	fade.tween_property(_ring, "modulate:a", 0.9, telegraph_time * 0.5)
	fade.tween_property(_ring, "modulate:a", 0.0, telegraph_time * 0.5)
	var pulse := create_tween()
	pulse.tween_property(_ring, "scale", Vector2(1.5, 1.5), telegraph_time)
	get_tree().create_timer(telegraph_time).timeout.connect(_strike)

func _strike():
	_ring.queue_free()
	var bolt := Line2D.new()
	bolt.width = 3.0
	bolt.default_color = Color(1.0, 1.0, 0.85, 0.95)
	for p in [Vector2(0, -BOLT_HEIGHT), Vector2(14, -160), Vector2(-10, -100), Vector2(6, -40), Vector2(0, 0)]:
		bolt.add_point(p)
	add_child(bolt)
	var sfx := AudioStreamPlayer2D.new()
	sfx.stream = THUNDER
	add_child(sfx)
	sfx.play()
	var tween := create_tween()
	tween.tween_property(bolt, "modulate:a", 0.0, 0.3)
	await tween.finished
	queue_free()

## A soft ring, drawn on the CPU (no external art) — the same style as the
## player's water ripple (player.gd maybe_ripple).
func _ring_texture() -> ImageTexture:
	var size := 24
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size / 2.0, size / 2.0)
	for y in size:
		for x in size:
			var d = Vector2(x, y).distance_to(center)
			var a = clampf(1.0 - abs(d - size * 0.35) / 3.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)
