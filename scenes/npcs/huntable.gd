extends CharacterBody2D

## Wild animal base (deer, boar, pheasant, hare, duck...). Grazes with a
## gentle wander until startled — by a shot's noise or a hit — then reacts
## by temperament:
##   flighty prey (pheasant/duck/deer): bolt fast and far.
##   dangerous game (boar): a wounding hit turns it to CHARGE the shooter,
##     goring on contact, before it finally breaks off and flees.
## Brought down, it leaves meat to collect. Accepts any ranged weapon via
## its HurtComponent's extra_tools; configured per-species by Wildlife.

@export var calm_speed := 18.0
@export var flee_speed := 95.0
@export var meat_name := "raw_meat"
@export var meat_count := 1
@export var wander_radius := 70.0
@export var dangerous := false
@export var flighty := false
@export var contact_damage := 1
## Waterfowl (ducks) are at home on water and ignore the deep-water block;
## land animals wade shallows but won't swim (see _avoid_water).
@export var aquatic := false

## Stable species id (node names get auto-suffixed on duplicates; this
## doesn't). Set by Wildlife.make_animal.
var species := ""

enum Mode { GRAZE, FLEE, CHARGE }

var mode := Mode.GRAZE
var _home := Vector2.ZERO
var _wander_target := Vector2.ZERO
var _repath := 0.0
var _dir := Vector2.ZERO
var _timer := 0.0

## Terrain layers for deep-water avoidance (shared logic in WaterTerrain).
## Cached in _ready; empty in a layerless test.
var _layers := {}

const MEAT := preload("res://scenes/collectibles/collectible_meat.tscn")

func _ready():
	add_to_group("huntable")
	_layers = WaterTerrain.find_layers(self)
	_layers.merge(BarrierTerrain.find_layers(self))
	_home = global_position
	_wander_target = global_position
	$HurtComponent.hurt.connect(_on_hurt)
	$DamageComponent.max_damage_reached.connect(_on_downed)
	if has_node("ContactHit"):
		$ContactHit.hit_damage = contact_damage
		_set_contact(false)

## Startled. is_hit distinguishes a wounding strike (turns dangerous game
## to charge) from mere noise (everything flees).
func alert(from_position: Vector2, is_hit := false):
	var dmg = $DamageComponent
	if dangerous and is_hit and dmg.current_damage < dmg.max_damage - 1:
		mode = Mode.CHARGE
		_timer = 1.8
		_set_contact(true)
	else:
		mode = Mode.FLEE
		_timer = 4.0 if flighty else 2.5
		_dir = (global_position - from_position).normalized()
		if _dir == Vector2.ZERO:
			_dir = Vector2.RIGHT
		_set_contact(false)

func _physics_process(delta):
	match mode:
		Mode.CHARGE:
			_timer -= delta
			var p = _nearest_player()
			if p:
				velocity = (p.global_position - global_position).normalized() * flee_speed
			if _timer <= 0.0:
				var from = p.global_position if p else global_position + Vector2.DOWN
				mode = Mode.FLEE
				_timer = 1.5
				_dir = (global_position - from).normalized()
				_set_contact(false)
		Mode.FLEE:
			_timer -= delta
			velocity = _dir * flee_speed
			if _timer <= 0.0:
				mode = Mode.GRAZE
				_home = global_position
		_:
			_repath -= delta
			if _repath <= 0.0 or global_position.distance_to(_wander_target) < 6.0:
				_repath = randf_range(1.2, 3.0)
				_wander_target = _pick_wander_target()
			velocity = (_wander_target - global_position).normalized() * calm_speed
	velocity = _avoid_water(velocity)
	velocity = BarrierTerrain.block(_layers, global_position, velocity)
	move_and_slide()

## A grazing spot within the wander radius that isn't out in deep water
## (land animals only); falls back to the current spot if the shore boxes
## every sample in.
func _pick_wander_target() -> Vector2:
	for attempt in 6:
		var cand = _home + Vector2(
			randf_range(-wander_radius, wander_radius),
			randf_range(-wander_radius, wander_radius))
		if not _is_deep_water(cand) and not BarrierTerrain.is_barrier(_layers, cand):
			return cand
	return global_position

func _on_hurt(hit_damage):
	$DamageComponent.apply_damage(hit_damage)
	modulate = Color(1, 0.6, 0.6)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.3)
	var p = _nearest_player()
	alert(p.global_position if p else global_position + Vector2.DOWN, true)

func _on_downed():
	for i in meat_count:
		var meat = MEAT.instantiate()
		meat.position = position + Vector2(randf_range(-10, 10), randf_range(0, 10))
		get_parent().add_child.call_deferred(meat)
	queue_free()

func _set_contact(on):
	if has_node("ContactHit"):
		$ContactHit/ContactShape.set_deferred("disabled", not on)

func _nearest_player():
	var players = get_tree().get_nodes_in_group("player")
	return players[0] if players.size() > 0 else null

## Deep water is impassable to land animals (they wade shallows fine, like
## the player); waterfowl (aquatic) ignore it entirely.
func _is_deep_water(pos) -> bool:
	if aquatic:
		return false
	return WaterTerrain.is_deep_water(_layers, pos)

func _avoid_water(vel: Vector2) -> Vector2:
	if aquatic:
		return vel
	return WaterTerrain.avoid(_layers, global_position, vel)
