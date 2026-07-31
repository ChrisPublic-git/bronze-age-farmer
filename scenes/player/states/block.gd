extends NodeState

## Hold-to-guard (unified grammar: press strikes, hold blocks — any tool,
## even a shovel, per the brief). The first PARRY_WINDOW seconds of the
## hold negate a hit entirely (perfect parry); after that the held guard
## soaks 1 damage per hit. Feedback is diegetic: a cool tint while
## guarding, no stamina bar, no icons.

const PARRY_WINDOW = 0.15

@onready var player = owner

var held_time = 0.0

func _on_enter():
	held_time = 0.0
	player.velocity = Vector2.ZERO
	player.blocking = true
	player.parry_active = true
	player.play_anim("idle")
	player.sprite.modulate = Color(0.8, 0.88, 1.0)

func _on_exit():
	player.blocking = false
	player.parry_active = false
	player.sprite.modulate = Color.WHITE

func _on_physics_process(delta):
	held_time += delta
	if held_time >= PARRY_WINDOW:
		player.parry_active = false
	player.velocity = Vector2.ZERO
	player.move_and_slide()

func _on_next_transitions():
	if not GameInputEvents.hold_tool_input():
		transition.emit("Idle")
