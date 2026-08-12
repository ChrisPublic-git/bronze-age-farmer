extends Node

## Storm weather smoke test — the Weather autoload's randomized-storm state,
## wind resistance, GameState.wind gusts, the lightning telegraph -> strike ->
## knock chain, and the player's Stagger state.
## Run: Godot --headless --path <abs> res://tests/storm_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("STORM SMOKE: PASS")
	else:
		print("STORM SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _ready():
	get_tree().create_timer(20.0).timeout.connect(func():
		print("STORM SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var nature = game.get_node("Nature")
	var player = nature.get_node("Player")
	var state_machine = player.get_node("StateMachine")
	await get_tree().physics_frame
	await get_tree().physics_frame

	# --- quiet by default ---
	check(not Weather.active, "no storm at boot")
	check(Weather.speed_factor() == 1.0, "full speed with no storm")
	check(GameState.wind == Vector2.ZERO, "no ambient wind with no storm")

	# --- deterministic knock: strike resolved right on the player ---
	player.invulnerable = false
	state_machine.transition_to("Idle")
	Weather._resolve_strike(player.global_position)
	await get_tree().physics_frame
	check(state_machine.current_node_state_name == "stagger", "a strike on the player forces Stagger")
	check(player.velocity.length() > 0.0, "the knock gives the player a shove")
	check(player.invulnerable, "briefly invulnerable after a knock")
	var scorch_found = false
	for n in nature.get_children():
		var script = n.get_script()
		if script and script.resource_path.ends_with("scorch_mark.gd"):
			scorch_found = true
	check(scorch_found, "every landed strike leaves a permanent scorch mark")

	# --- a second knock is ignored while invulnerable (checked with no
	# physics frame in between, since Stagger's own friction decays velocity
	# every tick regardless of whether a second knock landed) ---
	var v_before = player.velocity
	Weather._resolve_strike(player.global_position + Vector2(5, 0))
	check(player.velocity == v_before, "consecutive strikes don't stack while invulnerable")

	# --- Stagger bleeds off and hands control back ---
	await get_tree().create_timer(0.7).timeout
	check(state_machine.current_node_state_name != "stagger", "stagger wears off")

	# --- a strike far from the player is a no-op ---
	player.invulnerable = false
	var v_far_before = player.velocity
	Weather._resolve_strike(player.global_position + Vector2(500, 0))
	await get_tree().physics_frame
	check(player.velocity.distance_to(v_far_before) < 1.0, "a distant strike doesn't knock the player")
	check(not player.invulnerable, "a distant strike doesn't trigger the knock cooldown")

	# --- lightning_warning spawns a world-space bolt ---
	var warned = []
	Weather.lightning_warning.connect(func(pos, t): warned.append([pos, t]))
	Weather._schedule_strike()
	await get_tree().physics_frame
	check(warned.size() == 1, "scheduling a strike telegraphs a warning")
	var bolt_found = false
	for n in nature.get_children():
		var script = n.get_script()
		if script and script.resource_path.ends_with("lightning_bolt.gd"):
			bolt_found = true
	check(bolt_found, "the warning spawns a world-space bolt/telegraph")

	# --- lightning can't reach indoors ---
	player.global_position = game.HERO_HOME_INTERIOR_POS
	check(Weather._is_indoors(player.global_position), "the hero's home interior is a registered indoor zone")
	var indoor_warned = []
	Weather.lightning_warning.connect(func(pos, _t): indoor_warned.append(pos))
	Weather._schedule_strike()
	await get_tree().physics_frame
	check(indoor_warned.is_empty(), "no strike is scheduled while the player is indoors")
	player.invulnerable = false
	Weather._resolve_strike(player.global_position)
	check(not player.invulnerable, "a strike resolved over an indoor position doesn't knock the player")
	player.global_position = Vector2(500, 300)  # back outside for the rest of the test

	# --- force_storm flips state and drives wind resistance + gusts ---
	check(not Weather.active, "storm inactive going into force_storm")
	Weather.force_storm(6.0)
	check(Weather.active, "force_storm starts a storm")
	check(Weather.speed_factor() == Weather.WIND_RESISTANCE, "wind resistance slows the legs during a storm")
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(GameState.wind != Vector2.ZERO, "the storm drives ambient wind gusts (also drifts arrows)")

	# a second force_storm call while one is active is a no-op (doesn't restart the timer)
	Weather.force_storm(999.0)
	check(Weather.active, "still active")

	# --- storm ends on its own and cleans up ---
	await get_tree().create_timer(6.3).timeout
	check(not Weather.active, "the storm ends after its duration")
	check(GameState.wind == Vector2.ZERO, "ambient wind clears when the storm ends")

	_finish()
