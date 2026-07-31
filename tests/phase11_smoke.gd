extends Node

## Phase 11 smoke test — randomized wildlife: seeded population is
## deterministic, spans multiple species, produces both herds (clusters)
## and solo animals, keeps animals in-habitat, and configures temperament
## (dangerous boar charges & gores; flighty prey flees fast).
## Run: Godot --headless --path <abs> res://tests/phase11_smoke.tscn

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _finish():
	if failures == 0:
		print("PHASE11 SMOKE: PASS")
	else:
		print("PHASE11 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _rng(seed_value):
	var r = RandomNumberGenerator.new()
	r.seed = seed_value
	return r

func _populate(seed_value):
	var root = Node2D.new()
	add_child(root)
	Wildlife.populate(root, _rng(seed_value))
	return root

func _ready():
	get_tree().create_timer(30.0).timeout.connect(func():
		print("PHASE11 SMOKE: WATCHDOG TIMEOUT")
		get_tree().quit(1)
	)

	# --- a seeded population is deterministic ---
	var a = _populate(4242)
	var b = _populate(4242)
	check(a.get_child_count() == b.get_child_count(), "same seed -> same population size")
	var a0 = a.get_child(0)
	var b0 = b.get_child(0)
	check(a0.name == b0.name and a0.position.distance_to(b0.position) < 0.01, "same seed -> same layout")

	# --- variety, and a decent population ---
	check(a.get_child_count() >= 20, "the wilderness is populated")
	var species := {}
	for animal in a.get_children():
		species[animal.species] = true
		check(animal.is_in_group("huntable"), "every animal is huntable game")
	check(species.size() >= 4, "several species roam (got %d)" % species.size())

	# --- herds cluster; solo animals stand apart ---
	var deer = []
	for animal in a.get_children():
		if animal.species == "deer":
			deer.append(animal)
	check(deer.size() >= 3, "deer appear in numbers")
	var close_pairs := 0
	for i in deer.size():
		for j in range(i + 1, deer.size()):
			if deer[i].position.distance_to(deer[j].position) < 120.0:
				close_pairs += 1
	check(close_pairs >= 1, "at least one deer herd clusters together")

	# --- animals spawn within their land habitats ---
	var world := Rect2(120, 140, 2820, 1720)
	var in_bounds := true
	for animal in a.get_children():
		if not world.has_point(animal.position):
			in_bounds = false
	check(in_bounds, "all game spawn on the land, clear of the borders")

	# --- temperament: boar is dangerous & gores; deer is flighty ---
	var boar = Wildlife.make_animal("boar", Vector2(1000, 500))
	add_child(boar)
	var player = CharacterBody2D.new()
	player.add_to_group("player")
	player.global_position = Vector2(1030, 500)
	add_child(player)
	await get_tree().physics_frame
	check(boar.dangerous and boar.contact_damage >= 2, "boar is dangerous with a goring contact")
	check(boar.get_node("ContactHit/ContactShape").disabled, "the boar's gore is sheathed until it charges")
	boar.get_node("HurtComponent")._on_area_entered(_bow_hit())
	await get_tree().physics_frame
	check(boar.mode == boar.Mode.CHARGE, "a wounding hit turns the boar to charge")
	check(not boar.get_node("ContactHit/ContactShape").disabled, "the boar's gore is live while charging")

	var deer_one = Wildlife.make_animal("deer", Vector2(1000, 800))
	add_child(deer_one)
	await get_tree().physics_frame
	check(deer_one.flighty and not deer_one.dangerous, "deer are flighty, not dangerous")
	deer_one.alert(Vector2(1000, 820))
	check(deer_one.mode == deer_one.Mode.FLEE, "startled deer flee")

	# --- a different seed gives a different world ---
	var c = _populate(99)
	var differ = c.get_child_count() != a.get_child_count() or c.get_child(0).name != a.get_child(0).name or c.get_child(0).position.distance_to(a.get_child(0).position) > 0.01
	check(differ, "a different seed yields a different wilderness")

	_finish()

func _bow_hit():
	var h = HitComponent.new()
	h.current_tool = DataTypes.Tools.BOW
	h.hit_damage = 1
	return h
