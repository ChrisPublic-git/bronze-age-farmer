extends CanvasLayer

## On-screen touch controls for the mobile web build. Each button is a
## TouchScreenButton mapped straight to a game input action, so it drives
## the very same movement / hit / interact / cycle everything else reads —
## with native multitouch (walk and act at once).
##
## Shown on mobile web and touch devices (NOT on desktop, including desktop
## browsers — OS.has_feature("web") is true for ANY web export, so it can't
## tell a phone browser from a laptop one; DisplayServer.is_touchscreen_
## available() alone is unreliable on mobile web too, so on web builds we
## additionally sniff the user agent via JS). Hidden during dialogue so
## choices stay tappable and the hero holds still while reading.

@export var force_show := false

var _is_mobile_web := false

func _ready():
	if OS.has_feature("web"):
		var is_mobile = JavaScriptBridge.eval(
			"/Mobi|Android|iPhone|iPad|iPod/i.test(navigator.userAgent)", true)
		_is_mobile_web = bool(is_mobile)

func _process(_delta):
	var active := force_show or _is_mobile_web or DisplayServer.is_touchscreen_available()
	visible = active and get_tree().get_first_node_in_group("dialogue_balloon") == null
