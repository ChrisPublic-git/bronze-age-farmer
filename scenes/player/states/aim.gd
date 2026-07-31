extends NodeState

## Draw-aim-loose (the ranged half of the unified grammar: press begins the
## draw, holding aims and builds power, release looses). Power scales range
## and speed — a fuller draw reaches farther but takes longer, exposing you.
## Movement input while drawn re-aims without walking.

const MAX_DRAW := 0.5
const MIN_POWER := 0.15

@onready var player = owner

var draw_time := 0.0

func _on_enter():
	draw_time = 0.0
	player.velocity = Vector2.ZERO
	player.play_anim("action")

func _on_physics_process(delta):
	draw_time += delta
	var dir = GameInputEvents.movement_input()
	if dir != Vector2.ZERO:
		player.player_direction = dir
		player.play_anim("action")
	player.velocity = Vector2.ZERO
	player.move_and_slide()

func _on_next_transitions():
	if GameInputEvents.release_tool_input():
		var power = clampf(draw_time / MAX_DRAW, MIN_POWER, 1.0)
		player.loose_projectile(power)
		transition.emit("Idle")
