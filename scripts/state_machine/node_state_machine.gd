class_name NodeStateMachine
extends Node

## Generic state machine shared by the player and NPCs.
## Add NodeState children in the editor, point initial_node_state at one,
## and states drive transitions by emitting their `transition` signal.
## State names are matched case-insensitively by node name.

@export var initial_node_state: NodeState

var node_states = {}
var current_node_state
var current_node_state_name = ""

func _ready():
	for child in get_children():
		if child is NodeState:
			node_states[child.name.to_lower()] = child
			child.transition.connect(transition_to)

	if initial_node_state:
		# A parent's @onready vars are not set until after its children are
		# ready, so wait for the owning scene before states touch them.
		if owner and not owner.is_node_ready():
			await owner.ready
		initial_node_state._on_enter()
		current_node_state = initial_node_state
		current_node_state_name = initial_node_state.name.to_lower()

func _process(delta):
	if current_node_state:
		current_node_state._on_process(delta)

func _physics_process(delta):
	if current_node_state:
		current_node_state._on_physics_process(delta)
		current_node_state._on_next_transitions()

func transition_to(node_state_name):
	var key = node_state_name.to_lower()
	if key == current_node_state_name:
		return
	if not node_states.has(key):
		push_warning("NodeStateMachine: unknown state '%s'" % node_state_name)
		return

	if current_node_state:
		current_node_state._on_exit()
	current_node_state = node_states[key]
	current_node_state_name = key
	current_node_state._on_enter()
