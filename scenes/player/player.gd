extends CharacterBody2D

## The young chieftain. Node origin sits at the feet (ground contact) so
## Y-sort compares the right point — the sprite is offset upward to match.
## Movement: states set `velocity`, then call move_and_slide() (no manual
## position math, so collision always applies). Motion mode is Floating
## (top-down, no gravity).

const SPEED = 70.0

## Ranged weapon stats (hunting progression: sling -> bow -> atlatl). speed
## and range scale with draw power; noise is the alert radius on loosing.
const PROJECTILE = preload("res://scenes/combat/projectile.tscn")
const WEAPONS = {
	DataTypes.Tools.SLING: {"speed": 190.0, "range": 130.0, "damage": 1, "noise": 95.0},
	DataTypes.Tools.BOW: {"speed": 250.0, "range": 210.0, "damage": 2, "noise": 60.0},
	DataTypes.Tools.ATLATL: {"speed": 310.0, "range": 270.0, "damage": 3, "noise": 75.0},
}

## Last non-zero movement direction; drives idle facing and hit-box aim.
var player_direction = Vector2.DOWN

## Defensive state, managed by the Block state (see states/block.gd).
var blocking = false
var parry_active = false
var invulnerable = false

@onready var sprite = $Sprite
@onready var hit_component = $HitComponent
@onready var hit_shape = $HitComponent/HitShape

func _ready():
	$HurtComponent.hurt.connect(_on_hurt)
	$DamageComponent.max_damage_reached.connect(_on_downed)

func _on_hurt(hit_damage):
	if invulnerable:
		return
	if parry_active:
		return  # perfect parry — the strike glances off entirely
	var damage = hit_damage
	if blocking:
		damage = max(damage - 1, 0)
	if damage <= 0:
		return
	$DamageComponent.apply_damage(damage)
	sprite.modulate = Color(1, 0.5, 0.5)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.4)
	invulnerable = true
	await get_tree().create_timer(0.6).timeout
	invulnerable = false

## Pillar 7: no death, ever. Going down means waking at the last save
## point — the world simply moves on without the hours between.
func _on_downed():
	$DamageComponent.current_damage = 0
	SaveManager.respawn_at_save_point()

func _physics_process(_delta):
	# polled like every other input in this codebase; lives on the physics
	# tick so just-pressed stamps and polls share the same frame id
	if GameInputEvents.cycle_tool_input():
		ToolManager.cycle_tool()

func _process(_delta):
	# One global write per frame; every canopy_reveal shader instance reads
	# this — never set per-tree shader params (see DESIGN_NOTES).
	RenderingServer.global_shader_parameter_set("player_world_position", global_position)

## Maps the selected tool to the state that handles it ("" = none).
func tool_state_name():
	match ToolManager.selected_tool:
		DataTypes.Tools.AXE:
			return "Chop"
		DataTypes.Tools.TILL:
			return "Till"
		DataTypes.Tools.WATER:
			return "Water"
		DataTypes.Tools.SICKLE:
			return "Sickle"
		DataTypes.Tools.SLING, DataTypes.Tools.BOW, DataTypes.Tools.ATLATL:
			return "Aim"
	return ""

func is_ranged_tool():
	return WEAPONS.has(ToolManager.selected_tool)

## Looses a missile in the facing direction; power (0.15..1) scales reach
## and speed. Loosing makes noise that scatters nearby game.
func loose_projectile(power):
	var stats = WEAPONS.get(ToolManager.selected_tool)
	if stats == null:
		return
	var dir = player_direction.normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN
	var proj = PROJECTILE.instantiate()
	proj.setup(
		dir,
		stats["speed"] * (0.6 + 0.4 * power),
		stats["range"] * (0.5 + 0.5 * power),
		stats["damage"],
		ToolManager.selected_tool,
		GameState.wind)
	proj.global_position = global_position + Vector2(0, -8) + dir * 10.0
	get_parent().add_child(proj)
	_make_noise(stats["noise"] * (1.0 if power > 0.5 else 0.7))

## A loosed shot startles game within earshot into flight.
func _make_noise(radius):
	for game in get_tree().get_nodes_in_group("huntable"):
		if game.global_position.distance_to(global_position) <= radius:
			game.alert(global_position)

## Plays a directional variant of `base` ("idle"/"walk"/"action"); the sheet
## has down/up/side rows, side faces right and flips for left.
func play_anim(base, restart = false):
	var suffix = "down"
	if abs(player_direction.x) > abs(player_direction.y):
		suffix = "side"
		sprite.flip_h = player_direction.x < 0
	elif player_direction.y < 0:
		suffix = "up"
	var anim_name = base + "_" + suffix
	if restart or sprite.animation != anim_name or not sprite.is_playing():
		sprite.play(anim_name)

## Repositions the strike area to the facing side; enabled only during the
## active animation window by the tool states.
func aim_hit_box():
	if abs(player_direction.x) > abs(player_direction.y):
		hit_component.position = Vector2(14 * sign(player_direction.x), -8)
	elif player_direction.y < 0:
		hit_component.position = Vector2(0, -20)
	else:
		hit_component.position = Vector2(0, 6)

func set_hit_active(active):
	hit_shape.set_deferred("disabled", not active)

func play_swing_sfx():
	var sfx = get_node_or_null("SwingSfx")
	if sfx:
		sfx.play()
