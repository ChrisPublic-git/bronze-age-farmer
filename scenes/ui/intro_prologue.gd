extends Control

## New-look cold open. Begin enters the deep winter storm, the hero presses
## toward the roundhouse village, and the fade now lands INSIDE the dying
## chieftain's house rather than directly on the outdoor gameplay map.
## Any input skips the cinematic, but still lands in the roundhouse scene.

const NARRATION := "The winter was long and cold; the harvest had been poor.\nThe old chieftain is dying..."
const CREAM := Color(0.909, 0.862, 0.752)
const WIND := preload("res://assets/audio/wind.res")
const BACKDROP := preload("res://assets/new_look/intro_winter.svg")
const HERO_TEX := preload("res://assets/new_look/opening_hero.svg")

var _done := false
var _snow: CPUParticles2D
var _hero: Sprite2D
var _text: Label
var _fade: ColorRect
var _wind: AudioStreamPlayer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var vp := get_viewport_rect().size
	_make_backdrop()
	_snow = _make_snow(vp)
	_hero = _make_hero(vp)
	_text = _make_text(vp)
	_fade = _full_rect(Color(0, 0, 0, 1))
	_wind = AudioStreamPlayer.new()
	_wind.stream = WIND
	_wind.volume_db = -40.0
	add_child(_wind)
	_run()

func _make_backdrop() -> TextureRect:
	var r := TextureRect.new()
	r.texture = BACKDROP
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r

func _full_rect(c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r

func _make_snow(vp: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = _flake_texture()
	p.amount = 390
	p.lifetime = 3.0
	p.preprocess = 2.5
	p.position = Vector2(vp.x * 0.5, -8)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x * 0.7, 4)
	p.direction = Vector2(-0.62, 1.0)
	p.spread = 18.0
	p.gravity = Vector2(-105, 150)
	p.initial_velocity_min = 105.0
	p.initial_velocity_max = 235.0
	p.scale_amount_min = 0.45
	p.scale_amount_max = 1.15
	p.color = Color(0.94, 0.96, 0.95, 0.83)
	add_child(p)
	return p

func _flake_texture() -> ImageTexture:
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.set_pixel(1, 1, Color(1, 1, 1, 0.95))
	img.set_pixel(2, 1, Color(1, 1, 1, 0.72))
	img.set_pixel(1, 2, Color(1, 1, 1, 0.72))
	return ImageTexture.create_from_image(img)

func _make_hero(vp: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = HERO_TEX
	s.modulate = Color(0.15, 0.17, 0.18, 0.68)
	s.scale = Vector2(1.15, 1.15)
	s.position = Vector2(vp.x * 0.36, vp.y * 0.88)
	add_child(s)
	return s

func _make_text(vp: Vector2) -> Label:
	var l := Label.new()
	l.text = NARRATION
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", CREAM)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.78))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_font_size_override("font_size", 15)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_top = vp.y * 0.27
	l.offset_bottom = -vp.y * 0.35
	l.modulate.a = 0.0
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _run() -> void:
	_wind.play()
	_prop(_wind, "volume_db", -7.0, 2.4)
	await _fade_to(0.0, 2.0)
	if _done: return
	await _node_alpha(_text, 1.0, 1.25)
	if _done: return
	await _wait(3.4)
	if _done: return
	await _node_alpha(_text, 0.0, 1.2)
	if _done: return

	# He is small against the weather; the village barely gets closer.
	_prop(_hero, "position:x", _hero.position.x + 130.0, 5.2)
	_prop(_hero, "position:y", _hero.position.y - 53.0, 5.2)
	_prop(_hero, "modulate:a", 0.88, 4.8)
	await _wait(2.7)
	if _done: return

	_prop(_wind, "volume_db", -26.0, 3.4)
	_node_alpha(_snow, 0.30, 3.4)
	await _wait(3.6)
	if _done: return
	await _fade_to(1.0, 1.4)
	_go_to_roundhouse()

func _input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton \
			or event is InputEventScreenTouch or event is InputEventJoypadButton):
		_done = true
		_go_to_roundhouse()

func _go_to_roundhouse() -> void:
	_done = true
	get_tree().change_scene_to_file("res://scenes/opening/opening_roundhouse.tscn")

func _fade_to(a: float, t: float) -> void:
	await create_tween().tween_property(_fade, "color:a", a, t).finished

func _node_alpha(n: CanvasItem, a: float, t: float) -> void:
	await create_tween().tween_property(n, "modulate:a", a, t).finished

func _prop(o: Object, prop: String, to, t: float) -> void:
	create_tween().tween_property(o, prop, to, t)

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
