extends Control

## Title screen — dark shroud, the Sisters overhead, carved-wood choices.
## Continue appears only when a banked fire exists; Begin always starts
## Year 1 Winter fresh. Fully pad-navigable (focus starts on Begin).
## The visible title/menu treatment is carried by title_backdrop.png; the
## buttons remain live controls over the painted menu for pad/mouse/touch.

const SMOKE_COLOR := Color(0.62, 0.58, 0.50, 0.18)
const SMOKE_ORIGIN_NORM := Vector2(0.306, 0.605)
const FIRE_ORIGIN_NORM := Vector2(0.306, 0.690)
const CRICKET_VOLUME_DB := -14.0
const FIRE_FPS := 9.0
const FIRE_COLORS := [
	Color(1.0, 0.75, 0.24, 0.95),
	Color(1.0, 0.42, 0.10, 0.92),
	Color(0.78, 0.18, 0.04, 0.78),
]
const FIRE_FRAMES := [
	[Vector2(-2, 1), Vector2(0, 0), Vector2(2, 1), Vector2(-1, -2), Vector2(1, -4)],
	[Vector2(-2, 1), Vector2(0, 1), Vector2(2, 0), Vector2(1, -2), Vector2(0, -5)],
	[Vector2(-2, 0), Vector2(0, 1), Vector2(2, 1), Vector2(-1, -3), Vector2(1, -4)],
	[Vector2(-2, 1), Vector2(0, 0), Vector2(2, 1), Vector2(1, -3), Vector2(-1, -5)],
]

var _smoke_puffs: Array[ColorRect] = []
var _fire_pixels: Array[ColorRect] = []
var _fire_glow: ColorRect
var _fire_frame := -1
var _sister_base_modulate := Color(1, 1, 1, 0.42)
var _time := 0.0

func _ready():
	# Keep the control in the VBox even without a save: the painted Continue
	# plate is part of the backdrop, so hiding it would pull Quit out of alignment.
	$Menu/Continue.disabled = not SaveManager.has_save()
	$Menu/Begin.grab_focus()
	$Menu/Begin.pressed.connect(_on_begin)
	$Menu/Continue.pressed.connect(_on_continue)
	$Menu/Quit.pressed.connect(_on_quit)
	_configure_living_title()

func _process(delta):
	_time += delta
	_animate_smoke()
	_animate_sisters()
	_animate_fire()

func _configure_living_title():
	# The new title backdrop is the authored visual source for title text,
	# menu plates, hearth glow, dusk fields, and footer.
	if has_node("LogoPlate"):
		$LogoPlate.visible = false
	if has_node("Title"):
		$Title.visible = false
	if has_node("Subtitle"):
		$Subtitle.visible = false
	if has_node("Footer"):
		$Footer.visible = false

	if has_node("Sisters"):
		$Sisters.modulate = _sister_base_modulate

	_setup_smoke()
	_setup_fire()
	if has_node("TitleCrickets"):
		$TitleCrickets.volume_db = CRICKET_VOLUME_DB
		$TitleCrickets.finished.connect($TitleCrickets.play)
		$TitleCrickets.play()

func _setup_smoke():
	if not has_node("Smoke"):
		return
	var smoke_root = $Smoke
	for child in smoke_root.get_children():
		child.queue_free()
	_smoke_puffs.clear()
	for i in range(9):
		var puff := ColorRect.new()
		puff.color = SMOKE_COLOR
		puff.size = Vector2(6 + (i % 3) * 2, 4 + (i % 2) * 2)
		puff.position = _screen_point(SMOKE_ORIGIN_NORM)
		smoke_root.add_child(puff)
		_smoke_puffs.append(puff)

func _animate_smoke():
	for i in _smoke_puffs.size():
		var puff := _smoke_puffs[i]
		var phase := fmod((_time * 0.055) + float(i) / float(_smoke_puffs.size()), 1.0)
		var sway := sin(_time * 0.55 + float(i) * 1.7) * (4.0 + phase * 10.0)
		puff.position = _screen_point(SMOKE_ORIGIN_NORM) + Vector2(sway, -phase * 42.0)
		puff.modulate.a = max(0.0, 0.28 * (1.0 - phase))

func _setup_fire():
	if not has_node("Fire"):
		return
	var fire_root = $Fire
	for child in fire_root.get_children():
		child.queue_free()
	_fire_pixels.clear()
	_fire_glow = ColorRect.new()
	_fire_glow.color = Color(1.0, 0.34, 0.05, 0.12)
	_fire_glow.size = Vector2(12, 9)
	_fire_glow.position = _screen_point(FIRE_ORIGIN_NORM) - Vector2(6, 5)
	fire_root.add_child(_fire_glow)
	for i in range(5):
		var pixel := ColorRect.new()
		pixel.size = Vector2(2, 2)
		pixel.color = FIRE_COLORS[i % FIRE_COLORS.size()]
		fire_root.add_child(pixel)
		_fire_pixels.append(pixel)

func _animate_fire():
	if _fire_pixels.is_empty():
		return
	var frame := int(_time * FIRE_FPS) % FIRE_FRAMES.size()
	if frame != _fire_frame:
		_fire_frame = frame
		var origin := _screen_point(FIRE_ORIGIN_NORM)
		for i in _fire_pixels.size():
			_fire_pixels[i].position = origin + FIRE_FRAMES[frame][i]
			_fire_pixels[i].color = FIRE_COLORS[(i + frame) % FIRE_COLORS.size()]
	_fire_glow.modulate.a = 0.72 + sin(_time * 7.0) * 0.18

func _screen_point(normalized: Vector2) -> Vector2:
	return get_viewport_rect().size * normalized

func _animate_sisters():
	if not has_node("Sisters"):
		return
	var twinkle := 0.34 + sin(_time * 1.35) * 0.06 + sin(_time * 2.1 + 1.4) * 0.035
	$Sisters.modulate = Color(1.0, 1.0, 1.0, clamp(twinkle, 0.26, 0.46))

func _on_begin():
	# a fresh game opens on the winter cold-open cinematic (Continue skips it)
	GameState.reset_for_new_game()
	get_tree().change_scene_to_file("res://scenes/ui/intro_prologue.tscn")

func _on_continue():
	GameState.set_var("load_on_start", 1)
	get_tree().change_scene_to_file("res://game/game.tscn")

func _on_quit():
	get_tree().quit()
