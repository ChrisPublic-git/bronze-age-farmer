extends SceneTree

## Synthesizes a one-shot thunder crack -> assets/audio/thunder.res: a bright
## filtered-noise crack up front whose lowpass cutoff sweeps down into a long
## uneven low rumble. Not looping — played once per lightning strike, at the
## strike's world position (see scripts/effects/lightning_bolt.gd).
## Run: Godot --headless --path . -s tools/gen_thunder_sound.gd

const RATE := 22050
const SECS := 2.4

func _init():
	var n := int(RATE * SECS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var data := PackedByteArray()
	data.resize(n * 2)
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var t := float(i) / RATE
		var white := rng.randf_range(-1.0, 1.0)
		var cutoff := lerpf(0.5, 0.02, clampf(t / SECS, 0.0, 1.0))
		lp += (white - lp) * cutoff
		lp2 += (lp - lp2) * 0.05
		var env := exp(-t * 1.4) + 0.5 * exp(-t * 0.35) * (0.6 + 0.4 * sin(t * 5.5))
		var sample := clampf((lp * 0.6 + lp2 * 0.6) * env, -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = data
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/audio"))
	var err := ResourceSaver.save(stream, "res://assets/audio/thunder.res")
	if err == OK:
		print("THUNDER SOUND: DONE (%d samples, %.1fs)" % [n, SECS])
		quit(0)
	else:
		push_error("THUNDER SOUND FAILED: %s" % err)
		quit(1)
