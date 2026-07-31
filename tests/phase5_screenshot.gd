extends Node

## Visual verification for the user's Phase 4/5 checks (windowed run):
##  A) player just NORTH of the lone tree's base at the same X -> tree
##     trunk must draw IN FRONT of the player;
##  B) player just SOUTH of the base -> player draws in front;
##  C) player inside the canopy cluster -> feathered reveal, no popping.
## Run: Godot --path . res://tests/phase5_screenshot.tscn

func _shot(player, pos, path):
	player.global_position = pos
	for i in 12:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path)

func _ready():
	var game = load("res://game/game.tscn").instantiate()
	add_child(game)
	var player = game.get_node("Nature/Player")
	var tree_obj = game.get_node("Nature/TestTree")
	await get_tree().process_frame

	await _shot(player, tree_obj.global_position + Vector2(0, -10), "res://tests/out_phase5_north.png")
	await _shot(player, tree_obj.global_position + Vector2(0, 12), "res://tests/out_phase5_south.png")
	await _shot(player, Vector2(522, 148), "res://tests/out_phase5_canopy.png")

	print("SCREENSHOTS SAVED")
	get_tree().quit(0)
