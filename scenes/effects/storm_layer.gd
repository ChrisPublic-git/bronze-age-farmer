extends Node

## Storm ambience: dark clouds (parallax, tied to the world/camera) with
## lightning flashing up from behind them, foreground rain, and the wind/rain
## audio bed. Purely reactive to the Weather autoload's signals — carries no
## world-position knowledge itself (see scripts/effects/lightning_bolt.gd for
## the world-space bolt + telegraph that actually threatens the player).
## Instanced once by game.gd; only exists while the game scene is loaded, so
## storm audio can never bleed into the title screen even though Weather
## itself keeps ticking in the background.
##
## Layer order (screen space, all well under the UI layers: touch controls 8,
## minigames 9, dialogue balloon 10, epilogue 20):
##   2 flash   -- full-screen wash, lightning "behind" the clouds
##   3 clouds  -- parallax, tied to the active Camera2D
##   4 rain    -- foreground streaks, screen-space

const WIND := preload("res://assets/audio/wind.res")
const RAIN := preload("res://assets/audio/rain.res")
const FADE_TIME = 2.5

var _flash_rect: ColorRect
var _cloud_bg: ParallaxBackground
var _cloud_sprites: Array = []
var _rain_particles: CPUParticles2D
var _wind_player: AudioStreamPlayer
var _rain_player: AudioStreamPlayer

func _ready():
	_build_flash()
	_build_clouds()
	_build_rain()
	_build_audio()
	Weather.storm_started.connect(_on_storm_started)
	Weather.storm_ended.connect(_on_storm_ended)
	Weather.lightning_strike.connect(_on_lightning_strike)
	if Weather.active:
		_on_storm_started()

# --- flash (behind the clouds) ----------------------------------------------

func _build_flash():
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	_flash_rect = ColorRect.new()
	_flash_rect.color = Color(0.82, 0.88, 1.0, 0.0)
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_flash_rect)

# --- clouds (parallax, in front of the flash) -------------------------------

func _build_clouds():
	_cloud_bg = ParallaxBackground.new()
	_cloud_bg.layer = 3
	add_child(_cloud_bg)
	_add_cloud_layer(96, Vector2(0.05, 0.05), Color(0.16, 0.17, 0.22, 0.0), 4.0)
	_add_cloud_layer(150, Vector2(0.11, 0.11), Color(0.07, 0.07, 0.10, 0.0), -3.0)

func _add_cloud_layer(blot_size, motion_scale, color, drift_speed):
	var layer := ParallaxLayer.new()
	layer.motion_scale = motion_scale
	_cloud_bg.add_child(layer)
	var sprite := Sprite2D.new()
	sprite.texture = _cloud_texture(blot_size)
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, 9000, 7000)  # generously covers the world
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.position = Vector2(-4500, -3500)
	sprite.modulate = color
	sprite.set_meta("drift_speed", drift_speed)
	layer.add_child(sprite)
	_cloud_sprites.append(sprite)

## A soft, blotchy cloud tile, drawn on the CPU (no external art) — a few
## overlapping radial gradients, wrapped at the edges so tiling doesn't read
## as an obvious grid.
func _cloud_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = size
	var blots = []
	for i in 6:
		blots.append(Vector2(rng.randf_range(0, size), rng.randf_range(0, size)))
	for y in size:
		for x in size:
			var a := 0.0
			for b in blots:
				var dx = wrapf(x - b.x, -size / 2.0, size / 2.0)
				var dy = wrapf(y - b.y, -size / 2.0, size / 2.0)
				var d = Vector2(dx, dy).length()
				a = max(a, clampf(1.0 - d / (size * 0.45), 0.0, 1.0))
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

# --- rain (foreground, screen-space) ----------------------------------------

func _build_rain():
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	var vp = get_viewport().get_visible_rect().size
	_rain_particles = CPUParticles2D.new()
	_rain_particles.texture = _streak_texture()
	_rain_particles.amount = 160
	_rain_particles.lifetime = 0.7
	_rain_particles.position = Vector2(vp.x * 0.5, -8)
	_rain_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_rain_particles.emission_rect_extents = Vector2(vp.x * 0.65, 4)
	_rain_particles.direction = Vector2(-0.28, 1.0)
	_rain_particles.spread = 6.0
	_rain_particles.gravity = Vector2(-60, 1000)
	_rain_particles.initial_velocity_min = 280.0
	_rain_particles.initial_velocity_max = 360.0
	_rain_particles.scale_amount_min = 0.7
	_rain_particles.scale_amount_max = 1.2
	_rain_particles.color = Color(0.75, 0.82, 0.95, 0.0)
	layer.add_child(_rain_particles)

func _streak_texture() -> ImageTexture:
	var img := Image.create(2, 10, false, Image.FORMAT_RGBA8)
	for y in 10:
		var a = clampf(1.0 - abs(y - 5) / 6.0, 0.0, 1.0)
		for x in 2:
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

# --- audio -------------------------------------------------------------------

func _build_audio():
	_wind_player = AudioStreamPlayer.new()
	_wind_player.stream = WIND
	_wind_player.volume_db = -80.0
	add_child(_wind_player)
	_rain_player = AudioStreamPlayer.new()
	_rain_player.stream = RAIN
	_rain_player.volume_db = -80.0
	add_child(_rain_player)

# --- reactions ---------------------------------------------------------------

func _process(delta):
	for sprite in _cloud_sprites:
		sprite.position.x += sprite.get_meta("drift_speed") * delta

func _on_storm_started():
	create_tween().tween_property(_cloud_sprites[0], "modulate:a", 0.55, FADE_TIME)
	create_tween().tween_property(_cloud_sprites[1], "modulate:a", 0.65, FADE_TIME)
	create_tween().tween_property(_rain_particles, "color:a", 0.55, FADE_TIME)
	if not _wind_player.playing:
		_wind_player.play()
	if not _rain_player.playing:
		_rain_player.play()
	create_tween().tween_property(_wind_player, "volume_db", -14.0, FADE_TIME)
	create_tween().tween_property(_rain_player, "volume_db", -10.0, FADE_TIME)

func _on_storm_ended():
	create_tween().tween_property(_cloud_sprites[0], "modulate:a", 0.0, FADE_TIME)
	create_tween().tween_property(_cloud_sprites[1], "modulate:a", 0.0, FADE_TIME)
	create_tween().tween_property(_rain_particles, "color:a", 0.0, FADE_TIME)
	create_tween().tween_property(_wind_player, "volume_db", -80.0, FADE_TIME).finished.connect(_wind_player.stop)
	create_tween().tween_property(_rain_player, "volume_db", -80.0, FADE_TIME).finished.connect(_rain_player.stop)

func _on_lightning_strike(_pos):
	_flash_rect.color.a = 0.85
	create_tween().tween_property(_flash_rect, "color:a", 0.0, 0.35)
