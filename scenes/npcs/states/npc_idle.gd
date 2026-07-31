extends NodeState

## Grazing pause between wanders; duration randomized per entry (brief).

@export var min_wait = 1.0
@export var max_wait = 3.0

@onready var npc = owner

var wait_time = 0.0
var elapsed = 0.0

func _on_enter():
	elapsed = 0.0
	wait_time = randf_range(min_wait, max_wait)
	npc.play_anim("idle")

func _on_physics_process(delta):
	elapsed += delta

func _on_next_transitions():
	if npc.get("threat_target") != null:
		transition.emit("Chase")
		return
	if elapsed >= wait_time:
		transition.emit("Wander")
