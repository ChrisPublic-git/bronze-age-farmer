extends SceneTree

## Generates placeholder swing SFX (two short thumps at different pitches)
## and an AudioStreamRandomizer combining them with pitch variance — the
## pattern all future ambient/NPC sounds follow (brief: AudioStreamRandomizer
## for varied sounds). Run: Godot --headless --path . -s tools/gen_placeholder_audio.gd

const MIX_RATE = 22050

func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://resources/sfx"))
	var low = _thump(95.0, 0.12)
	var high = _thump(130.0, 0.10)
	ResourceSaver.save(low, "res://resources/sfx/swing_low.tres")
	ResourceSaver.save(high, "res://resources/sfx/swing_high.tres")

	var randomizer = AudioStreamRandomizer.new()
	randomizer.random_pitch = 1.15
	randomizer.add_stream(0, load("res://resources/sfx/swing_low.tres"))
	randomizer.add_stream(1, load("res://resources/sfx/swing_high.tres"))
	var err = ResourceSaver.save(randomizer, "res://resources/sfx/swing_randomizer.tres")
	if err == OK:
		print("AUDIO: DONE")
		quit(0)
	else:
		push_error("AUDIO FAILED: %s" % err)
		quit(1)

## Decaying sine burst, 16-bit mono PCM.
func _thump(freq, seconds):
	var frames = int(MIX_RATE * seconds)
	var data = PackedByteArray()
	data.resize(frames * 2)
	for i in frames:
		var t = i / float(MIX_RATE)
		var envelope = pow(1.0 - i / float(frames), 2.0)
		var sample = int(sin(TAU * freq * t) * envelope * 12000.0)
		data.encode_s16(i * 2, sample)
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream
