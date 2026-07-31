class_name DamageComponent
extends Node

## Tracks accumulated damage for a destructible (tree, rock, hut, NPC).
## Owner connects HurtComponent.hurt -> apply_damage, and
## max_damage_reached -> its own destruction/drop logic.

signal damaged(current_damage)
signal max_damage_reached

@export var max_damage = 3

var current_damage = 0

func apply_damage(damage):
	current_damage += damage
	damaged.emit(current_damage)
	if current_damage >= max_damage:
		max_damage_reached.emit()
