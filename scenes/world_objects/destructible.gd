extends StaticBody2D

## Shared behavior for choppable/breakable world objects (trees, rocks).
## Scene contract: children named HurtComponent, DamageComponent, and a
## "Visual" Sprite2D (hit_shake material). Node origin = ground contact.
## On max damage, scatters collectible drops and frees itself.

@export var drop_scene: PackedScene
@export var drop_count = 2

@onready var visual = $Visual

var shake_tween

func _ready():
	$HurtComponent.hurt.connect(_on_hurt)
	$DamageComponent.max_damage_reached.connect(_on_destroyed)
	if visual.material:
		# duplicate so each instance shakes independently (tree counts are
		# modest; canopy fade stays on the shared global-uniform material)
		visual.material = visual.material.duplicate()

func _on_hurt(hit_damage):
	$DamageComponent.apply_damage(hit_damage)
	_shake()

func _shake():
	if visual.material == null:
		return
	if shake_tween:
		shake_tween.kill()
	visual.material.set_shader_parameter("intensity", 1.6)
	shake_tween = create_tween()
	shake_tween.tween_property(visual, "material:shader_parameter/intensity", 0.0, 0.25)

func _on_destroyed():
	if drop_scene:
		for i in drop_count:
			var drop = drop_scene.instantiate()
			drop.position = position + Vector2(randf_range(-12.0, 12.0), randf_range(0.0, 10.0))
			get_parent().add_child.call_deferred(drop)
	queue_free()
