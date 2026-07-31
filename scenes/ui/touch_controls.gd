extends CanvasLayer

## On-screen touch controls for the mobile web build. Each button is a
## TouchScreenButton mapped straight to a game input action, so it drives
## the very same movement / hit / interact / cycle everything else reads —
## with native multitouch (walk and act at once).
##
## Shown on web and touch devices (NOT on desktop native — mobile browsers
## often misreport touchscreen availability, so we key off the web platform
## rather than DisplayServer.is_touchscreen_available). Hidden during
## dialogue so choices stay tappable and the hero holds still while reading.

@export var force_show := false

func _process(_delta):
	var active := force_show or OS.has_feature("web") or DisplayServer.is_touchscreen_available()
	visible = active and get_tree().get_first_node_in_group("dialogue_balloon") == null
