extends CharacterBody2D

## A villager mustered under the horn (Y3 Fall raid). Never individually
## controlled: obeys the last horn call HEARD — sound has a radius, so
## stragglers keep old orders — filtered through hidden courage. Orders are
## requests; morale decides, and you read it in whether the line holds
## (no meters, ever). At zero courage, or too bruised to stand, they break
## for home and live: nobody dies on this field.

const SPEED = 55.0
const HEARING = 140.0
const SWIPE_RANGE = 22.0
const SWIPE_COOLDOWN = 1.2

enum Order { HOLD, RALLY, ATTACK, SCATTER }

var order = Order.HOLD
var home = Vector2.ZERO
var courage = 1
var swipe_timer = 0.0
var _layers := {}

func _ready():
	home = global_position
	_layers = WaterTerrain.find_layers(self)
	_layers.merge(BarrierTerrain.find_layers(self))
	$HurtComponent.hurt.connect(_on_hurt)
	# hidden morale: three years of kept rites and a mythic blade decide
	# who stands with you
	courage = 1
	if GameState.get_var("village_favor") >= 2:
		courage += 1
	if GameState.get_var("sword_forged") == 1:
		courage += 1

func receive_order(call_name, from_position):
	if global_position.distance_to(from_position) > HEARING:
		return  # out of earshot — commands travel at the speed of sound
	match call_name:
		"rally":
			order = Order.RALLY
			courage = max(courage, 1)  # the chieftain's horn steadies them
		"attack":
			if courage >= 1:
				order = Order.ATTACK
		"scatter":
			order = Order.SCATTER

func _physics_process(delta):
	swipe_timer = max(swipe_timer - delta, 0.0)
	match order:
		Order.RALLY:
			_seek(_player_position(), 24.0)
		Order.ATTACK:
			var raider = _nearest_raider()
			if raider == null:
				order = Order.HOLD
				velocity = Vector2.ZERO
			else:
				_seek(raider.global_position, SWIPE_RANGE - 6.0)
				if swipe_timer <= 0.0 and global_position.distance_to(raider.global_position) <= SWIPE_RANGE:
					_swipe(raider.global_position)
		Order.SCATTER:
			_seek(home, 6.0)
			if global_position.distance_to(home) <= 8.0:
				order = Order.HOLD
				velocity = Vector2.ZERO
		_:
			velocity = Vector2.ZERO
	# holds at the bank rather than wading after a target across deep water
	velocity = WaterTerrain.avoid(_layers, global_position, velocity)
	velocity = BarrierTerrain.block(_layers, global_position, velocity)
	move_and_slide()

func _seek(target, stop_distance):
	var offset = target - global_position
	if offset.length() <= stop_distance:
		velocity = Vector2.ZERO
	else:
		velocity = offset.normalized() * SPEED

func _player_position():
	var players = get_tree().get_nodes_in_group("player")
	return players[0].global_position if players.size() > 0 else home

func _nearest_raider():
	var nearest = null
	var best = INF
	for raider in get_tree().get_nodes_in_group("raider"):
		var d = global_position.distance_to(raider.global_position)
		if d < best:
			best = d
			nearest = raider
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
	courage -= 1
	modulate = Color(1, 0.6, 0.6)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.3)
	if courage <= 0 or $DamageComponent.current_damage >= $DamageComponent.max_damage:
		order = Order.SCATTER
