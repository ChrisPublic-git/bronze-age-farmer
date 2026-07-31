extends Node2D

## A planted crop. Advances one growth stage per day tick IF watered that
## day (brief: growth gated on watering). Watering and harvesting both run
## through the normal tool grammar: WaterReceiver/HarvestReceiver are
## HurtComponents validating the Water jar and the Sickle respectively.
## Persisted via SaveManager ("persist_node" group + save_data/apply_save).

@export var crop_name = "emmer"
@export var growth_stages = 4
@export var yield_count = 2

var stage = 0
var watered_today = false

@onready var sprite = $Sprite

func _ready():
	add_to_group("crop")
	add_to_group("persist_node")
	DayNightCycle.time_tick_day.connect(_on_day_tick)
	$WaterReceiver.hurt.connect(_on_watered)
	$HarvestReceiver.hurt.connect(_on_harvest)
	_update_visual()

func _on_watered(_hit_damage):
	watered_today = true
	_update_visual()

func _on_day_tick(_day):
	if watered_today and stage < growth_stages:
		stage += 1
	elif not watered_today and DayNightCycle.season() == "summer" and stage > 0:
		# high summer: a dry day withers the crop back one stage
		stage -= 1
	watered_today = false
	_update_visual()

func _on_harvest(_hit_damage):
	if stage >= growth_stages:
		var total = yield_count
		if InventoryManager.count("bronze_sickle") > 0:
			total += 1  # a true edge cuts clean — first bronze pays off
		if GameState.get_var("blessing_yield") == 1:
			total += 1  # festival blessing, hidden favor made mechanical
		InventoryManager.add_item(crop_name, total)
		queue_free()

func _update_visual():
	sprite.frame = stage
	# subtle damp tint instead of any watered-status icon (no-meters pillar)
	sprite.modulate = Color(0.82, 0.85, 1.0) if watered_today else Color.WHITE

func save_data():
	return {"stage": stage, "watered": watered_today}

func apply_save(data):
	stage = data.get("stage", 0)
	watered_today = data.get("watered", false)
	_update_visual()
