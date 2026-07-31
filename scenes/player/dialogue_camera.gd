extends Camera2D

## Cinematic dialogue framing. When a conversation opens (a node joins the
## "dialogue_balloon" group), the camera eases into a lean-in zoom and lifts
## the framing so the speakers sit above the carved-wood box; when the
## conversation ends it eases back out. Purely presentational — decoupled
## from the balloon, which never needs to know the camera exists.
##
## The player usually stands right beside whoever they hailed, so a
## player-centred zoom naturally frames both of them.

const TALK_ZOOM := Vector2(1.7, 1.7)
const REST_ZOOM := Vector2.ONE
## Positive Y shifts the view down in the world, lifting the characters up
## the screen and clear of the bottom-anchored dialogue box.
const TALK_OFFSET := Vector2(0, 34)
const REST_OFFSET := Vector2.ZERO
const RESPONSE := 6.0

func _process(delta: float) -> void:
	var talking := get_tree().get_first_node_in_group("dialogue_balloon") != null
	# framerate-independent smoothing toward the target
	var t := 1.0 - exp(-RESPONSE * delta)
	zoom = zoom.lerp(TALK_ZOOM if talking else REST_ZOOM, t)
	offset = offset.lerp(TALK_OFFSET if talking else REST_OFFSET, t)
