extends "res://scenes/npcs/npc.gd"

## Old Mr. Brown — the bear of the deep woods. A real environmental threat,
## not a joke, despite the name. Phase 6 layered detection + chase over the
## shared wander logic; the Y3 Spring encounter adds the fight: a close-
## range swipe on cooldown, a hurtable hide (axe), and a driven-off ending
## — he is a RECURRING threat, so at max damage he flees, never dies.

const SWIPE_RANGE = 26.0
const SWIPE_COOLDOWN = 1.4
const SWIPE_ACTIVE = 0.3

var threat_target = null
var swipe_timer = 0.0

func _ready():
	super()
	$ThreatRange.body_entered.connect(_on_threat_entered)
	$ThreatRange.body_exited.connect(_on_threat_exited)
	$HurtComponent.hurt.connect(_on_hurt)
	$DamageComponent.max_damage_reached.connect(_on_driven_off)
	# own tick via the tree signal — avoids overriding the base NPC loop
	get_tree().physics_frame.connect(_swipe_tick)

func _on_threat_entered(body):
	if body.is_in_group("player"):
		threat_target = body

func _on_threat_exited(body):
	if body == threat_target:
		threat_target = null

func _swipe_tick():
	if not is_inside_tree():
		return
	swipe_timer = max(swipe_timer - get_physics_process_delta_time(), 0.0)
	if threat_target and swipe_timer <= 0.0:
		if global_position.distance_to(threat_target.global_position) <= SWIPE_RANGE:
			_swipe()

func _swipe():
	swipe_timer = SWIPE_COOLDOWN
	var to_target = (threat_target.global_position - global_position).normalized()
	$SwipeHit.position = to_target * 12.0 + Vector2(0, -6)
	$SwipeHit/SwipeShape.set_deferred("disabled", false)
	get_tree().create_timer(SWIPE_ACTIVE).timeout.connect(func():
		if is_instance_valid(self) and is_inside_tree():
			$SwipeHit/SwipeShape.set_deferred("disabled", true)
	)

func _on_hurt(hit_damage):
	$DamageComponent.apply_damage(hit_damage)
	modulate = Color(1, 0.6, 0.6)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.3)

## Driven off, never killed — the wood keeps its owner.
func _on_driven_off():
	GameState.set_var("bear_driven", 1)
	queue_free()
