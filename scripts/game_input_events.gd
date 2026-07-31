class_name GameInputEvents

## Static input helper — the single place that reads the input map, so the
## unified control grammar (press = hit/use, hold = block/parry/aim,
## release = fire) stays consistent across every tool and weapon.

static var direction = Vector2.ZERO

static func movement_input():
	direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return direction

static func is_movement_input():
	return direction != Vector2.ZERO

## Press: strike / use tool.
static func use_tool_input():
	return Input.is_action_just_pressed("hit")

## Hold: block/parry, or draw a bow/sling while aiming.
static func hold_tool_input():
	return Input.is_action_pressed("hit")

## Release after a hold: loose the aimed shot.
static func release_tool_input():
	return Input.is_action_just_released("hit")

static func interact_input():
	return Input.is_action_just_pressed("interact")

## One button turns the hand (diegetic tool switching).
static func cycle_tool_input():
	return Input.is_action_just_pressed("cycle_tool")
