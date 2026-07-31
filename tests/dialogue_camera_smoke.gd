extends Node

## The camera leans in during dialogue and eases back out afterwards.
## Drives the camera's _process with a fixed delta so the result doesn't
## depend on headless frame timing.
## Run: Godot --headless --path <abs> res://tests/dialogue_camera_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _settle(cam, frames):
	for i in frames:
		cam._process(0.1)

func _ready():
	get_tree().create_timer(30.0).timeout.connect(func():
		print("CAMERA SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	await get_tree().physics_frame
	var cam = game.get_node("Nature/Player/Camera")

	# at rest: no zoom, no framing shift
	_settle(cam, 30)
	check(cam.zoom.is_equal_approx(Vector2.ONE), "camera rests at 1x zoom")
	check(cam.offset.is_equal_approx(Vector2.ZERO), "camera rests with no framing shift")

	# a conversation opens -> lean in
	var talker = Node.new()
	talker.add_to_group("dialogue_balloon")
	add_child(talker)
	_settle(cam, 30)
	check(cam.zoom.x > 1.5, "camera leans in when talking (zoom %.2f)" % cam.zoom.x)
	check(cam.offset.y > 20.0, "framing lifts the speakers above the box")

	# conversation ends -> ease back out
	talker.free()
	await get_tree().process_frame
	_settle(cam, 40)
	check(cam.zoom.is_equal_approx(Vector2.ONE), "camera eases back to 1x when done")
	check(cam.offset.is_equal_approx(Vector2.ZERO), "framing returns to normal")

	if failures == 0:
		print("CAMERA SMOKE: PASS")
	else:
		print("CAMERA SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)
