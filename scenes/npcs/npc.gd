extends CharacterBody2D

## Base for wandering NPCs (goat, boar; bear extends this with a threat
## layer). Shares the player's NodeStateMachine architecture. Movement runs
## through NavigationAgent2D *avoidance*: states set nav_agent.velocity as
## the desired velocity, the agent calls back here with a safe one.

@export var speed = 30.0

var facing = Vector2.DOWN

@onready var nav_agent = $NavigationAgent2D
@onready var sprite = $Sprite

func _ready():
	nav_agent.velocity_computed.connect(_on_velocity_computed)

func _on_velocity_computed(safe_velocity):
	velocity = safe_velocity
	move_and_slide()
	if velocity.length() > 1.0:
		facing = velocity.normalized()
		sprite.flip_h = facing.x < 0
		play_anim("walk")

func play_anim(anim_name):
	if sprite.animation != anim_name or not sprite.is_playing():
		sprite.play(anim_name)
