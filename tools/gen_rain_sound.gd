extends SceneTree

## Synthesizes a looping rain bed -> assets/audio/rain.res: filtered white
## noise for the steady hiss plus randomized decaying "drop" clicks scattered
## through the loop (skipped near the very end so no click straddles the
## seam). Saved as a .res so loop_mode persists (no import step), same
## approach as tools/gen_wind_sound.gd.
## Run: Godot --headless --path . -s tools/gen_rain_sound.gd

const RATE := 22050
const SECS := 8.0

func _init():
	var n := int(RATE * SECS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var samples := PackedFloat32Array()
	samples.resize(n)
	var lp := 0.0
	for i in n:
		var white := rng.randf_range(-1.0, 1.0)
		lp += (white - lp) * 0.35  # brighter/thinner than the wind's rush
		samples[i] = lp * 0.45
	var drop_count := int(SECS * 55)
	var safe_end := n - int(RATE * 0.1)
	for d in drop_count:
		var start := rng.randi_range(0, safe_end)
		var amp := rng.randf_range(0.08, 0.22)
		var decay := rng.randf_range(0.35, 0.9)
		var length := mini(int(RATE * 0.03), n - start)
		for j in length:
			var t := float(j) / RATE
			samples[start + j] += amp * exp(-t * decay * 90.0) * (1.0 if j % 2 == 0 else -0.6)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var sample := clampf(samples[i], -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = data
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = n
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/audio"))
	var err := ResourceSaver.save(stream, "res://assets/audio/rain.res")
	if err == OK:
		print("RAIN SOUND: DONE (%d samples, %.1fs)" % [n, SECS])
		quit(0)
	else:
		push_error("RAIN SOUND FAILED: %s" % err)
		quit(1)
