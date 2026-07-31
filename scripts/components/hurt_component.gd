class_name HurtComponent
extends Area2D

## The receiving side of an interaction. Emits `hurt` only when the incoming
## HitComponent carries the tool type this target responds to. Decoupled:
## the owner (tree, rock, NPC) connects `hurt` to its own DamageComponent.

signal hurt(hit_damage)

@export var tool: DataTypes.Tools = DataTypes.Tools.NONE
## Additional tool types this target also responds to (e.g. huntable game
## accepts BOW, SLING and ATLATL). Kept empty for single-tool targets, so
## every existing tree/rock/NPC is unaffected.
@export var extra_tools: Array[int] = []

func _ready():
	area_entered.connect(_on_area_entered)

func _on_area_entered(area):
	if area is HitComponent and (area.current_tool == tool or extra_tools.has(area.current_tool)):
		hurt.emit(area.hit_damage)
