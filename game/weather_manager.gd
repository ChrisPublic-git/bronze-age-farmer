extends Node

## WeatherManager (autoload "Weather"): randomized storms layered onto normal
## gameplay — dark parallax clouds, foreground rain, wind resistance, and
## telegraphed lightning strikes that can knock the player back. Visuals and
## audio live in scenes/effects/storm_layer.gd and
## scripts/effects/lightning_bolt.gd (both only instanced by game.gd, so
## nothing plays outside real gameplay) — this autoload just tracks state and
## emits signals for them to react to.
##
## Rolled on a REAL-time cooldown, not the game clock: a fast-forwarded
## in-game day (sleep, festivals) can never trigger one mid-test. The
## shortest roll interval (170s) comfortably exceeds every existing smoke
## test's watchdog (<=90s).

signal storm_started
signal storm_ended
## Telegraphed a beat before the actual strike, so a player who moves off
## the marked spot escapes unscathed.
signal lightning_warning(strike_pos: Vector2, telegraph_time: float)
## Fired for every strike that actually lands (whether or not it catches the
## player) — game.gd listens to leave a permanent scorch at strike_pos.
signal lightning_strike(strike_pos: Vector2)

const ROLL_MIN = 170.0
const ROLL_MAX = 300.0
const STORM_CHANCE = 0.4
const STORM_MIN_DURATION = 40.0
const STORM_MAX_DURATION = 90.0
## Rare on purpose — a storm is mostly just wind, rain and dark clouds; a
## strike is a special, occasional hazard, not a constant threat.
const LIGHTNING_MIN_INTERVAL = 22.0
const LIGHTNING_MAX_INTERVAL = 50.0
const TELEGRAPH_TIME = 0.5
const STRIKE_RADIUS = 28.0
const KNOCK_STRENGTH = 260.0
const WIND_RESISTANCE = 0.75
const GUST_MIN = 25.0
const GUST_MAX = 70.0

var active := false

var _roll_timer := 0.0
var _duration_left := 0.0
var _lightning_timer := 0.0
var _gust_phase := 0.0

## Rects (world space) lightning can't reach — the enterable interiors,
## registered once by game.gd from its INTERIOR_POSITIONS. Roofed, so a
## storm outside is just weather to whoever stepped indoors.
var _indoor_zones: Array = []

func _ready():
	_roll_timer = randf_range(ROLL_MIN, ROLL_MAX)

func _process(delta):
	if not active:
		_roll_timer -= delta
		if _roll_timer <= 0.0:
			_roll_timer = randf_range(ROLL_MIN, ROLL_MAX)
			if randf() < STORM_CHANCE:
				_start_storm()
		return
	_gust_phase += delta
	var gust = lerpf(GUST_MIN, GUST_MAX, 0.5 + 0.5 * sin(_gust_phase * 0.6))
	GameState.wind = Vector2.RIGHT.rotated(sin(_gust_phase * 0.23) * 0.6) * gust
	_duration_left -= delta
	if _duration_left <= 0.0:
		_end_storm()
		return
	_lightning_timer -= delta
	if _lightning_timer <= 0.0:
		_lightning_timer = randf_range(LIGHTNING_MIN_INTERVAL, LIGHTNING_MAX_INTERVAL)
		_schedule_strike()

## Public so a dev/test can trigger a storm without waiting on the real-time
## roll (mirrors DayNightCycle.advance_minutes's role for the day clock).
func force_storm(duration := -1.0):
	if active:
		return
	_start_storm(duration)

func _start_storm(duration := -1.0):
	active = true
	_duration_left = duration if duration > 0.0 else randf_range(STORM_MIN_DURATION, STORM_MAX_DURATION)
	_lightning_timer = randf_range(LIGHTNING_MIN_INTERVAL, LIGHTNING_MAX_INTERVAL)
	storm_started.emit()

func _end_storm():
	active = false
	GameState.wind = Vector2.ZERO
	storm_ended.emit()

## Public — game.gd calls this once, after placing the interiors, with a
## Rect2 per hidden interior slot (INTERIOR_POS and friends).
func register_indoor_zones(zones: Array):
	_indoor_zones = zones

func _is_indoors(pos: Vector2) -> bool:
	for zone in _indoor_zones:
		if zone.has_point(pos):
			return true
	return false

func _schedule_strike():
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player_pos = players[0].global_position
	if _is_indoors(player_pos):
		return  # can't strike inside; the next interval will try again
	var strike_pos = player_pos + Vector2(randf_range(-140, 140), randf_range(-140, 140))
	lightning_warning.emit(strike_pos, TELEGRAPH_TIME)
	get_tree().create_timer(TELEGRAPH_TIME).timeout.connect(_resolve_strike.bind(strike_pos))

func _resolve_strike(strike_pos):
	lightning_strike.emit(strike_pos)
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player = players[0]
	if _is_indoors(player.global_position):
		return  # ducked inside during the telegraph — the bolt still lands, just not on them
	if player.global_position.distance_to(strike_pos) <= STRIKE_RADIUS:
		player.knock(strike_pos, KNOCK_STRENGTH)

## Read by movement — wind resistance shows in the legs, never on screen
## (mirrors Hunger.speed_factor()).
func speed_factor():
	return WIND_RESISTANCE if active else 1.0
