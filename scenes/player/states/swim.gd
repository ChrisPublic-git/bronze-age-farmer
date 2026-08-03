extends NodeState

## Deep water. The player swims: slower than a walk, tools locked (this state
## never transitions into a tool/block/aim state, so a shovel or bow simply
## can't be swung mid-stroke), and — per the design pillar — no drowning, no
## item loss. Reaching shallow or land hands control back to Walk/Idle.
## Entered from walk.gd / idle.gd when terrain_at_feet() reads DEEP.

const SWIM_FACTOR = 0.5

@onready var player = owner

func _on_enter():
	# submerged read: a cool, faintly translucent tint (diegetic, no meter).
	# Placeholder — dedicated swim frames are a later art pass.
	player.sprite.modulate = Color(0.65, 0.8, 1.0, 0.92)
	player.play_anim("idle")

func _on_exit():
	player.sprite.modulate = Color.WHITE

func _on_physics_process(delta):
	var direction = GameInputEvents.movement_input()
	if direction != Vector2.ZERO:
		player.player_direction = direction
	player.velocity = direction * player.SPEED * SWIM_FACTOR
	player.move_and_slide()
	player.maybe_ripple(delta, direction != Vector2.ZERO)
	if direction != Vector2.ZERO:
		player.play_anim("walk")
	else:
		player.play_anim("idle")

func _on_next_transitions():
	# Only leave deep water — never into a tool state, so tools stay locked.
	if player.terrain_at_feet() != player.Terrain.DEEP:
		if GameInputEvents.is_movement_input():
			transition.emit("Walk")
		else:
			transition.emit("Idle")
