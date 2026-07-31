class_name NodeState
extends Node

## Base class for a single state. Add as a child of a NodeStateMachine.
## Concrete states (Idle, Walk, Chop, Till, Water, Fish, Forge, Bellows,
## Loom, Block, ActionA, ActionB, ...) override the _on_* hooks.

signal transition(new_state_name)

func _on_enter():
	pass

func _on_exit():
	pass

func _on_process(_delta):
	pass

func _on_physics_process(_delta):
	pass

## Called every physics frame after _on_physics_process; concrete states
## emit `transition` from here when their exit condition is met.
func _on_next_transitions():
	pass
