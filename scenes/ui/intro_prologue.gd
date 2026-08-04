extends Control

## Cold-open cinematic, played on Begin (Continue skips it). Beats:
##   black -> synthesized winter wind rises + fade in -> narration ->
##   the hero presses into the village through a bitter storm ->
##   the wind dies down, the snow thins, and we fade into the village (gameplay).
## Any input skips straight to the game. The wind is procedural
## (assets/audio/wind.res, tools/gen_wind_sound.gd) — the game ships no audio.

const NARRATION := "The winter was long and cold; the harvest had been poor.\nThe old chieftain is dying..."
const CREAM := Color(0.909, 0.862, 0.752)
const WIND := preload("res://assets/audio/wind.res")
const HERO_TEX := preload("res://assets/characters/placeholder/villager.png")

var _done := false
var _snow: CPUParticles2D
var _hero: Sprite2D
var _text: Label
var _fade: ColorRect
var _wind: AudioStreamPlayer

func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var vp := get_viewport_rect().size
	_full_rect(Color(0.17, 0.20, 0.24))         # cold winter sky
	_snow = _make_snow(vp)
	_hero = _make_hero(vp)
	_text = _make_text(vp)
	_fade = _full_rect(Color(0, 0, 0, 1))       # topmost, for the fades
	_wind = AudioStreamPlayer.new()
	_wind.stream = WIND
	_wind.volume_db = -40.0
	add_child(_wind)
	_run()

# --- build the layers -------------------------------------------------------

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
	p.amount = 340
	p.lifetime = 3.2
	p.position = Vector2(vp.x * 0.5, -8)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x * 0.7, 4)
	p.direction = Vector2(-0.55, 1.0)           # driven down and to the left
	p.spread = 22.0
	p.gravity = Vector2(-90, 140)               # the wind's push
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 220.0
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.3
	p.color = Color(1, 1, 1, 0.85)
	add_child(p)
	return p

## a soft round white flake, drawn on the CPU (no external art)
func _flake_texture() -> ImageTexture:
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	for y in 6:
		for x in 6:
			var d := Vector2(x - 2.5, y - 2.5).length()
			img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d / 3.0, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

func _make_hero(vp: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = HERO_TEX
	s.modulate = Color(0.06, 0.07, 0.09, 0.32)  # a dark figure, barely there
	s.scale = Vector2(1.4, 1.4)
	s.position = Vector2(vp.x * 0.5, vp.y * 0.86)
	add_child(s)
	move_child(s, get_child_count() - 2)        # under the snow but over the sky
	return s

func _make_text(vp: Vector2) -> Label:
	var l := Label.new()
	l.text = NARRATION
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", CREAM)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_font_size_override("font_size", 16)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_top = vp.y * 0.30
	l.offset_bottom = -vp.y * 0.30
	l.modulate.a = 0.0
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

# --- the sequence -----------------------------------------------------------

func _run() -> void:
	_wind.play()
	_prop(_wind, "volume_db", -8.0, 2.6)         # the wind rises
	await _fade_to(0.0, 2.2)                      # fade in from black
	if _done: return
	await _node_alpha(_text, 1.0, 1.5)           # narration in
	if _done: return
	await _wait(3.6)
	if _done: return
	await _node_alpha(_text, 0.0, 1.4)           # narration out
	if _done: return
	_prop(_hero, "position:y", _hero.position.y - 64.0, 5.5)  # he presses on
	await _wait(2.6)
	if _done: return
	_prop(_wind, "volume_db", -45.0, 4.0)        # the wind dies down
	_node_alpha(_snow, 0.05, 4.0)                # the snow thins
	await _wait(4.2)
	if _done: return
	await _fade_to(1.0, 1.6)                      # ...and we see the village
	_go_to_game()

func _input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton \
			or event is InputEventScreenTouch or event is InputEventJoypadButton):
		_skip()

func _skip() -> void:
	_done = true
	_go_to_game()

func _go_to_game() -> void:
	if _done and get_tree() == null:
		return
	_done = true
	get_tree().change_scene_to_file("res://game/game.tscn")

# --- tiny tween helpers -----------------------------------------------------

func _fade_to(a: float, t: float) -> void:
	await create_tween().tween_property(_fade, "color:a", a, t).finished

func _node_alpha(n: CanvasItem, a: float, t: float) -> void:
	await create_tween().tween_property(n, "modulate:a", a, t).finished

func _prop(o: Object, prop: String, to, t: float) -> void:
	create_tween().tween_property(o, prop, to, t)

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
