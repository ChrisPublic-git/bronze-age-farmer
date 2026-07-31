extends Node

## Phase 2 smoke test. Run headless:
##   Godot --headless res://tests/phase2_smoke.tscn
## Exercises the state machine, ToolManager autoload, and the
## Hit/Hurt/Damage/Collectible components, then quits with exit code 0/1.

var failures = 0

func check(condition, message):
	if not condition:
		failures += 1
		push_error("FAIL: " + message)

func _ready():
	_test_tool_manager()
	_test_state_machine()
	_test_damage_component()
	_test_hit_hurt()
	_test_collectible()

	if failures == 0:
		print("PHASE2 SMOKE: PASS")
	else:
		print("PHASE2 SMOKE: %d FAILURE(S)" % failures)
	get_tree().quit(1 if failures > 0 else 0)

func _test_tool_manager():
	check(ToolManager.selected_tool == DataTypes.Tools.NONE, "ToolManager starts with no tool")
	var received = []
	ToolManager.tool_selected.connect(func(tool): received.append(tool))
	ToolManager.select_tool(DataTypes.Tools.SICKLE)
	check(ToolManager.selected_tool == DataTypes.Tools.SICKLE, "select_tool updates selected_tool")
	check(received == [DataTypes.Tools.SICKLE], "tool_selected signal emitted")
	ToolManager.select_tool(DataTypes.Tools.NONE)

func _test_state_machine():
	var machine = NodeStateMachine.new()
	var idle = NodeState.new()
	idle.name = "Idle"
	var walk = NodeState.new()
	walk.name = "Walk"
	machine.add_child(idle)
	machine.add_child(walk)
	machine.initial_node_state = idle
	add_child(machine)

	check(machine.current_node_state == idle, "initial state entered")
	machine.transition_to("Walk")
	check(machine.current_node_state == walk, "transition_to switches state")
	machine.transition_to("walk")
	check(machine.current_node_state == walk, "re-entering same state is a no-op")
	machine.transition_to("Idle")
	check(machine.current_node_state_name == "idle", "state name tracked lowercase")

	idle.transition.emit("Walk")
	check(machine.current_node_state == walk, "states drive transitions via signal")
	machine.queue_free()

func _test_damage_component():
	var damage = DamageComponent.new()
	damage.max_damage = 2
	var maxed = []
	var ticks = []
	damage.max_damage_reached.connect(func(): maxed.append(true))
	damage.damaged.connect(func(current): ticks.append(current))
	damage.apply_damage(1)
	check(maxed.is_empty(), "no max_damage_reached below threshold")
	damage.apply_damage(1)
	check(ticks == [1, 2], "damaged emitted per hit with running total")
	check(maxed.size() == 1, "max_damage_reached at threshold")
	damage.free()

func _test_hit_hurt():
	var hit = HitComponent.new()
	hit.current_tool = DataTypes.Tools.AXE
	hit.hit_damage = 2
	var hurt_comp = HurtComponent.new()
	hurt_comp.tool = DataTypes.Tools.AXE
	var received = []
	hurt_comp.hurt.connect(func(damage): received.append(damage))

	# Physics overlap is exercised in-game; here we validate the filter logic.
	hurt_comp._on_area_entered(hit)
	check(received == [2], "matching tool passes damage through")

	hit.current_tool = DataTypes.Tools.WATER
	hurt_comp._on_area_entered(hit)
	check(received == [2], "wrong tool is ignored")

	hit.free()
	hurt_comp.free()

func _test_collectible():
	var root = Node2D.new()
	var collectible = CollectibleComponent.new()
	collectible.collectible_name = "flint"
	collectible.quantity = 3
	root.add_child(collectible)
	collectible.owner = root
	add_child(root)

	var got = []
	collectible.collected.connect(func(item, quantity): got.append([item, quantity]))

	var stranger = CharacterBody2D.new()
	collectible._on_body_entered(stranger)
	check(got.is_empty(), "non-player bodies ignored")

	var player = CharacterBody2D.new()
	player.add_to_group("player")
	collectible._on_body_entered(player)
	check(got == [["flint", 3]], "player pickup emits collected")
	check(root.is_queued_for_deletion(), "collectible scene removed on pickup")

	stranger.free()
	player.free()
