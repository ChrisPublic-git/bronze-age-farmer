extends Node

## Visual check: the title screen — the Sisters, the name, the choices.
## Run: Godot --path . res://tests/title_screenshot.tscn

func _ready():
	var title = load("res://scenes/ui/title_screen.tscn").instantiate()
	add_child(title)
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png("res://tests/out_title.png")
	print("SCREENSHOT SAVED")
	get_tree().quit(0)
