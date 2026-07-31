extends SceneTree

## SpriteFrames for each NPC species (idle 1f, walk 2f @6fps).
## Run AFTER gen_placeholder_npcs.gd + --import:
##   Godot --headless --path . -s tools/build_npc_frames.gd

const SPECIES = {
	"goat": Vector2i(24, 18),
	"boar": Vector2i(24, 16),
	"bear": Vector2i(36, 26),
}

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/npcs"))
	for animal_name in SPECIES:
		var cell = SPECIES[animal_name]
		var sheet = load("res://assets/characters/placeholder/%s_sheet.png" % animal_name)
		var frames = SpriteFrames.new()
		frames.remove_animation("default")
		_add(frames, sheet, "idle", cell, [0], 5.0)
		_add(frames, sheet, "walk", cell, [0, 1], 6.0)
		var err = ResourceSaver.save(frames, "res://scenes/npcs/%s_frames.tres" % animal_name)
		if err != OK:
			push_error("NPC FRAMES FAILED for %s: %s" % [animal_name, err])
			quit(1)
			return
	print("NPC FRAMES: DONE")
	quit(0)

func _add(frames, sheet, anim_name, cell, cols, fps):
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, true)
	for col in cols:
		var tex = AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(col * cell.x, 0, cell.x, cell.y)
		frames.add_frame(anim_name, tex)
