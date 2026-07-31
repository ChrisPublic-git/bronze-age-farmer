extends Node2D

## A loosed missile (sling stone / arrow / atlatl dart). Carries a
## HitComponent stamped with the weapon's tool type, so the same hit/hurt
## grammar that fells trees also takes game. Flies a fixed RANGE, drifting
## with the wind (a long shot is a less certain one), and despawns on the
## first hurtbox it touches or when its range runs out.

var direction := Vector2.DOWN
var speed := 200.0
var range_left := 180.0
var wind := Vector2.ZERO

var _tool := DataTypes.Tools.NONE
var _damage := 1

@onready var hit_component := $HitComponent

## Called before add_child, so stash into plain vars and apply in _ready
## (the @onready hit_component isn't resolved yet at setup time).
func setup(dir: Vector2, spd: float, rng: float, dmg: int, tool, wind_vec: Vector2) -> void:
	direction = dir.normalized()
	speed = spd
	range_left = rng
	_damage = dmg
	_tool = tool
	wind = wind_vec

func _ready() -> void:
	hit_component.current_tool = _tool
	hit_component.hit_damage = _damage
	hit_component.area_entered.connect(_on_hit)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	global_position += (direction * speed + wind) * delta
	range_left -= speed * delta
	if range_left <= 0.0:
		queue_free()

func _on_hit(area) -> void:
	# The hurtbox itself applies the damage (it listens for our HitComponent);
	# we just spend the missile on contact with anything that can be hurt.
	if area is HurtComponent:
		queue_free()
