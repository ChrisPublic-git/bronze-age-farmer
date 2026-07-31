extends Camera2D

## Cinematic dialogue framing. When a conversation opens (a node joins the
## "dialogue_balloon" group), the camera eases into a lean-in zoom, shifts
## halfway toward the person being spoken to so both speakers are framed,
## and lifts the view so they sit above the carved-wood box. Eases back out
## when the conversation ends. Purely presentational and decoupled — the
## balloon simply carries the speaker's position for the camera to read.

const TALK_ZOOM := Vector2(1.7, 1.7)
const REST_ZOOM := Vector2.ONE
## Positive Y shifts the view down in the world, lifting the characters up
## the screen and clear of the bottom-anchored dialogue box.
const TALK_LIFT := Vector2(0, 34)
## Cap the toward-speaker pan so an unexpectedly distant speaker can't yank
## the framing off the player.
const MAX_MIDPOINT_SHIFT := 70.0
const RESPONSE := 6.0

func _process(delta: float) -> void:
	var balloon = get_tree().get_first_node_in_group("dialogue_balloon")
	var target_zoom := REST_ZOOM
	var target_offset := Vector2.ZERO

	if balloon != null:
		target_zoom = TALK_ZOOM
		var shift := Vector2.ZERO
		if "speaker_world_position" in balloon and balloon.speaker_world_position.is_finite():
			# halfway from the player (our parent) to the speaker
			var to_speaker: Vector2 = balloon.speaker_world_position - get_parent().global_position
			shift = (to_speaker * 0.5).limit_length(MAX_MIDPOINT_SHIFT)
		target_offset = shift + TALK_LIFT

	# framerate-independent smoothing toward the target
	var t := 1.0 - exp(-RESPONSE * delta)
	zoom = zoom.lerp(target_zoom, t)
	offset = offset.lerp(target_offset, t)
