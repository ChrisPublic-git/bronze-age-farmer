class_name HitComponent
extends Area2D

## The striking side of an interaction (player's tool swing, a bear's paw).
## The matching HurtComponent on the target validates current_tool before
## taking damage, so an axe fells trees but bounces off stone, etc.
## The owner enables/positions this only during the active animation window.

@export var current_tool: DataTypes.Tools = DataTypes.Tools.NONE
@export var hit_damage = 1
