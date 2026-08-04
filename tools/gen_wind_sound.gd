extends SceneTree

## Synthesizes a looping winter-wind bed -> assets/audio/wind.res (the game
## ships no recorded audio; this is procedural). Filtered noise for the rush,
## slow gust LFOs whose periods divide the buffer length (so the amplitude
## envelope is seamless at the loop point), plus a wavering band-pass "howl".
## Saved as an AudioStreamWAV resource so loop_mode survives (no import step).
## Run: Godot --headless --path . -s tools/gen_wind_sound.gd

const RATE := 22050
const SECS := 8.0  # loop length; LFO freqs below are multiples of 1/SECS

func _init():
	var n := int(RATE * SECS)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# one-pole lowpass states (the wind "body") and a state-variable band-pass
	# (the "howl") whose centre frequency drifts slowly
	var lp := 0.0
	var lp2 := 0.0
	var sv_low := 0.0
	var sv_band := 0.0
	for i in n:
		var t := float(i) / RATE
		var white := rng.randf_range(-1.0, 1.0)
		lp += (white - lp) * 0.06
		lp2 += (lp - lp2) * 0.10
		# gusts: LFO periods = SECS / k, so they close the loop seamlessly
		var w := TAU / SECS
		var gust := 0.6 + 0.30 * sin(w * 1.0 * t) + 0.18 * sin(w * 2.0 * t + 1.3) \
			+ 0.12 * sin(w * 3.0 * t + 2.6) + 0.08 * sin(w * 5.0 * t + 0.7)
		gust = clampf(gust, 0.08, 1.5)
		# wavering howl: band-pass centre drifts 260..820 Hz
		var fc := 540.0 + 280.0 * sin(w * 1.0 * t + 0.5)
		var f := 2.0 * sin(PI * fc / RATE)
		sv_low += f * sv_band
		var hi := lp - sv_low - 0.55 * sv_band
		sv_band += f * hi
		var sample := lp2 * gust + sv_band * 0.35 * gust
		sample += (white - lp) * 0.12 * gust  # a little top-end hiss
		sample = clampf(sample * 0.7, -1.0, 1.0)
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
	var err := ResourceSaver.save(stream, "res://assets/audio/wind.res")
	if err == OK:
		print("WIND SOUND: DONE (%d samples, %.1fs)" % [n, SECS])
		quit(0)
	else:
		push_error("WIND SOUND FAILED: %s" % err)
		quit(1)
