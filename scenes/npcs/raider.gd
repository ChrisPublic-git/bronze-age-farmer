extends CharacterBody2D

## A collapse-era raider — displaced men driven ahead of the kingdom's
## spears, not monsters. Mobs the nearest defender; two true strikes break
## his nerve and he runs for the river (queue_free; the aftermath narrates
## the running). Survival-framed like all violence in this game.

const SPEED = 48.0
const SWIPE_RANGE = 22.0
const SWIPE_COOLDOWN = 1.5

var swipe_timer = 0.0
var _layers := {}

func _ready():
	_layers = WaterTerrain.find_layers(self)
	_layers.merge(BarrierTerrain.find_layers(self))
	$HurtComponent.hurt.connect(_on_hurt)
	$DamageComponent.max_damage_reached.connect(_on_broken)

func _physics_process(delta):
	swipe_timer = max(swipe_timer - delta, 0.0)
	var target = _nearest_defender()
	if target == null:
		velocity = Vector2.ZERO
	else:
		var offset = target.global_position - global_position
		velocity = Vector2.ZERO if offset.length() <= SWIPE_RANGE - 6.0 else offset.normalized() * SPEED
		if swipe_timer <= 0.0 and offset.length() <= SWIPE_RANGE:
			_swipe(target.global_position)
	# won't wade a defender across deep water (esp. now the player can swim off)
	velocity = WaterTerrain.avoid(_layers, global_position, velocity)
	velocity = BarrierTerrain.block(_layers, global_position, velocity)
	move_and_slide()

func _nearest_defender():
	var nearest = null
	var best = INF
	for group in ["militia", "player"]:
		for defender in get_tree().get_nodes_in_group(group):
			var d = global_position.distance_to(defender.global_position)
			if d < best:
				best = d
				nearest = defender
	return nearest

func _swipe(at):
	swipe_timer = SWIPE_COOLDOWN
	$SwipeHit.position = (at - global_position).normalized() * 10.0 + Vector2(0, -6)
	$SwipeHit/SwipeShape.set_deferred("disabled", false)
	get_tree().create_timer(0.25).timeout.connect(func():
		if is_instance_valid(self) and is_inside_tree():
			$SwipeHit/SwipeShape.set_deferred("disabled", true)
	)

func _on_hurt(hit_damage):
	$DamageComponent.apply_damage(hit_damage)
	modulate = Color(1, 0.6, 0.6)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.3)

func _on_broken():
	queue_free()
