extends Node

## Phase 9 smoke test — hidden hunger (decay, dawn meal, spoilage, hungry
## morning, speed-in-the-legs), diegetic tool cycling + hand token, and the
## save-fire points.
## Run: Godot --headless --path . res://tests/phase9_smoke.tscn

var failures = 0
var went_hungry = false

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE9 SMOKE: PASS")
	else:
		print("PHASE9 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _on_hungry():
	went_hungry = true

func _ready():
	get_tree().create_timer(60.0).timeout.connect(func():
		print("PHASE9 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	await get_tree().physics_frame
	await get_tree().physics_frame

	check(nature.has_node("HearthFire") and nature.has_node("ShrineFire"), "two save-fires burn in the village")

	# --- the camera follows, clamped to the painted map ---
	var camera = player.get_node("Camera")
	check(camera.enabled and camera.is_current(), "the player carries the camera")
	check(camera.limit_right == 3072 and camera.limit_bottom == 2048, "camera bounds come from the painted water layer")
	# Following is structural (the camera is the player's child); clamping
	# depends on the real window viewport, so it's verified visually via
	# camera_screenshot — headless screen-center math is meaningless when
	# the headless viewport is wider than the whole map.

	# --- satiety burns across a working half-day ---
	InventoryManager.replace_all({})
	Hunger.satiety = 0.8
	Hunger.calories = 0.8
	DayNightCycle.advance_minutes(720)
	check(Hunger.satiety > 0.25 and Hunger.satiety < 0.35, "half a day burns half a belly")

	# --- dawn meals and the third-day spoilage ---
	InventoryManager.replace_all({"emmer": 5})
	Hunger.days_since_spoil = 0
	for i in 3:
		DayNightCycle.advance_minutes(1440)
	check(InventoryManager.count("emmer") == 1, "three dawns: three meals eaten, one measure turned")

	# --- the hollow morning ---
	InventoryManager.replace_all({})
	Hunger.hungry_morning.connect(_on_hungry)
	DayNightCycle.advance_minutes(1440)
	check(went_hungry, "an empty larder is a hollow morning")

	# --- hunger shows in the legs, never on screen ---
	Hunger.calories = 0.1
	check(Hunger.speed_factor() == 0.65, "starvation slows the stride")
	Hunger.calories = 0.5
	Hunger.satiety = 0.0
	check(Hunger.speed_factor() == 0.8, "an empty belly drags")
	Hunger.satiety = 0.8
	Hunger.calories = 0.8
	check(Hunger.speed_factor() == 1.0, "fed legs are quick legs")

	# --- diegetic tool cycling ---
	ToolManager.select_tool(DataTypes.Tools.NONE)
	var seen = []
	for i in 5:
		ToolManager.cycle_tool()
		seen.append(ToolManager.selected_tool)
	check(seen == [DataTypes.Tools.AXE, DataTypes.Tools.TILL, DataTypes.Tools.WATER, DataTypes.Tools.SICKLE, DataTypes.Tools.NONE], "the hand cycles the field rotation")
	InventoryManager.add_item("signal_horn", 1)
	for i in 5:
		ToolManager.cycle_tool()
	check(ToolManager.selected_tool == DataTypes.Tools.HORN, "the horn joins the rotation once carried")
	ToolManager.cycle_tool()
	check(ToolManager.selected_tool == DataTypes.Tools.NONE, "and the rotation closes")

	# --- cycling from the button, hand token follows ---
	Input.action_press("cycle_tool")
	for i in 3:
		await get_tree().physics_frame
	Input.action_release("cycle_tool")
	check(ToolManager.selected_tool == DataTypes.Tools.AXE, "one button turns the hand")
	var hand = game.get_node("InventoryPanel").hand_slot
	check("tool_axe" in hand.texture.resource_path, "the hand token shows the axe")

	# --- banking the fire saves here ---
	var hearth = nature.get_node("HearthFire")
	player.global_position = hearth.global_position + Vector2(0, 10)
	for i in 3:
		await get_tree().physics_frame
	var interact = InputEventAction.new()
	interact.action = "interact"
	interact.pressed = true
	Input.parse_input_event(interact)
	for i in 3:
		await get_tree().physics_frame
	check(SaveManager.last_save_point.distance_to(hearth.global_position) < 1.0, "the fire is banked HERE")
	check(GameState.get_var("last_saved_day") == DayNightCycle.day, "the day is kept")

	_finish()
