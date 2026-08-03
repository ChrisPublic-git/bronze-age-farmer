extends SceneTree

## Builds the player SpriteFrames resource from the placeholder sheet.
## Animations: idle_/walk_/action_/swim_ x down/up/side. Side faces right.
## Run AFTER gen_placeholder_player.gd + --import:
##   Godot --headless --path . -s tools/build_player_frames.gd

const CELL = 32
const SHEET = "res://assets/characters/placeholder/player_sheet.png"
const ROWS = {"down": 0, "up": 1, "side": 2}

func _init():
	var sheet = load(SHEET)
	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	for dir_name in ROWS:
		var row = ROWS[dir_name]
		_add_anim(frames, sheet, "idle_" + dir_name, row, [0], 5.0, true)
		_add_anim(frames, sheet, "walk_" + dir_name, row, [1, 0, 2, 0], 6.0, true)
		_add_anim(frames, sheet, "action_" + dir_name, row, [3, 4, 5], 8.0, false)
		_add_anim(frames, sheet, "swim_" + dir_name, row, [6, 7], 3.5, true)
	var err = ResourceSaver.save(frames, "res://scenes/player/player_frames.tres")
	if err == OK:
		print("PLAYER FRAMES: DONE")
		quit(0)
	else:
		push_error("PLAYER FRAMES FAILED: %s" % err)
		quit(1)

func _add_anim(frames, sheet, anim_name, row, cols, fps, looped):
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, looped)
	for col in cols:
		var tex = AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(col * CELL, row * CELL, CELL, CELL)
		frames.add_frame(anim_name, tex)
