extends NodeState

## Pursuit layered over wander (bear/threat NPCs): re-targets the threat on
## an interval and moves through the same avoidance pipeline as Wander.

@export var chase_speed = 55.0
@export var retarget_interval = 0.2

@onready var npc = owner

var retarget = 0.0

func _on_enter():
	retarget = 0.0

func _on_physics_process(delta):
	if npc.threat_target == null:
		return
	retarget -= delta
	if retarget <= 0.0:
		retarget = retarget_interval
		npc.nav_agent.target_position = npc.threat_target.global_position
	if not npc.nav_agent.is_navigation_finished():
		var next = npc.nav_agent.get_next_path_position()
		npc.nav_agent.velocity = npc.global_position.direction_to(next) * chase_speed

func _on_next_transitions():
	if npc.threat_target == null:
		transition.emit("Wander")
