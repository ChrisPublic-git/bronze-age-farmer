extends Control

## Title screen — dark shroud, the Sisters overhead, carved-wood choices.
## Continue appears only when a banked fire exists; Begin always starts
## Year 1 Winter fresh. Fully pad-navigable (focus starts on Begin).
## The visible title/menu treatment is carried by title_backdrop.png; the
## buttons remain live controls over the painted menu for pad/mouse/touch.

const SMOKE_COLOR := Color(0.62, 0.58, 0.50, 0.18)
const SMOKE_ORIGIN := Vector2(500, 575)
const CRICKET_VOLUME_DB := -14.0
const CRICKET_SAMPLE_RATE := 22050
const CRICKET_TAU := PI * 2.0

var _smoke_puffs: Array[ColorRect] = []
var _sister_base_modulate := Color(1, 1, 1, 0.42)
var _time := 0.0
var _cricket_playback: AudioStreamGeneratorPlayback
var _cricket_phase := 0.0
var _cricket_gap := 0.4
var _cricket_chirp := 0.0

func _ready():
	$Menu/Continue.visible = SaveManager.has_save()
	$Menu/Begin.grab_focus()
	$Menu/Begin.pressed.connect(_on_begin)
	$Menu/Continue.pressed.connect(_on_continue)
	$Menu/Quit.pressed.connect(_on_quit)
	_configure_living_title()

func _process(delta):
	_time += delta
	_animate_smoke()
	_animate_sisters()
	_animate_crickets()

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
	if has_node("TitleCrickets"):
		var stream := AudioStreamGenerator.new()
		stream.mix_rate = CRICKET_SAMPLE_RATE
		stream.buffer_length = 0.25
		$TitleCrickets.stream = stream
		$TitleCrickets.volume_db = CRICKET_VOLUME_DB
		$TitleCrickets.play()
		_cricket_playback = $TitleCrickets.get_stream_playback()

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
		puff.position = SMOKE_ORIGIN
		smoke_root.add_child(puff)
		_smoke_puffs.append(puff)

func _animate_smoke():
	for i in _smoke_puffs.size():
		var puff := _smoke_puffs[i]
		var phase := fmod((_time * 0.055) + float(i) / float(_smoke_puffs.size()), 1.0)
		var sway := sin(_time * 0.55 + float(i) * 1.7) * (4.0 + phase * 10.0)
		puff.position = SMOKE_ORIGIN + Vector2(sway, -phase * 92.0)
		puff.modulate.a = max(0.0, 0.28 * (1.0 - phase))

func _animate_sisters():
	if not has_node("Sisters"):
		return
	var twinkle := 0.34 + sin(_time * 1.35) * 0.06 + sin(_time * 2.1 + 1.4) * 0.035
	$Sisters.modulate = Color(1.0, 1.0, 1.0, clamp(twinkle, 0.26, 0.46))

func _animate_crickets():
	if _cricket_playback == null:
		return
	var frames = min(_cricket_playback.get_frames_available(), 512)
	for i in range(frames):
		var sample := 0.0
		var dt := 1.0 / float(CRICKET_SAMPLE_RATE)
		if _cricket_chirp > 0.0:
			var envelope = min(_cricket_chirp * 42.0, 1.0)
			sample = sin(_cricket_phase) * 0.18 * envelope
			_cricket_phase = fmod(_cricket_phase + CRICKET_TAU * 4300.0 * dt, CRICKET_TAU)
			_cricket_chirp -= dt
		else:
			_cricket_gap -= dt
			if _cricket_gap <= 0.0:
				_cricket_chirp = 0.038
				_cricket_gap = 0.52 + 0.34 * abs(sin(_time * 0.37))
		_cricket_playback.push_frame(Vector2(sample, sample * 0.82))

func _on_begin():
	# a fresh game opens on the winter cold-open cinematic (Continue skips it)
	GameState.reset_for_new_game()
	get_tree().change_scene_to_file("res://scenes/ui/intro_prologue.tscn")

func _on_continue():
	GameState.set_var("load_on_start", 1)
	get_tree().change_scene_to_file("res://game/game.tscn")

func _on_quit():
	get_tree().quit()
