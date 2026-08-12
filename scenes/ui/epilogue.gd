extends CanvasLayer

## The reflective epilogue (bible: Journey-style — no score, no rank, just
## what remains). Framed as an excavation centuries later, with a Time Team
## wink: the slides assemble from what THIS playthrough actually left in
## the ground, so every valley's dig reads differently.

signal epilogue_finished

const SLIDE_TIME = 2.8

var slides = []
var index = -1

@onready var text_label = $Text

func _ready():
	_build_slides()
	advance()

func _build_slides():
	slides.append("Centuries later. A river terrace, a survey grid, a kneeling student with a brush.")
	slides.append("Layer IV: a hearth, rebuilt many times over. Someone kept this fire burning for a very long time.")
	if GameState.get_var("fraud_revealed") == 1:
		slides.append("A clay tablet, badly fired and furious: 'EA-NASIR SELLS BAD COPPER.' Some things survive because they are true.")
	if GameState.get_var("sword_forged") == 1:
		slides.append("A blade of meteoric iron on a bronze spine, seven stars cut into the hilt. Catalogued 'ceremonial(?)'. The excavators argue still.")
	if GameState.get_var("ship_refloated") == 1:
		slides.append("Blue glass beads, very far from any sea. A ship's debt, paid in friendship.")
	if GameState.get_var("children_trained") == 1:
		slides.append("A child's toy horn of river clay, worn smooth at the mouthpiece.")
	if GameState.get_var("nature_favor") >= 2:
		slides.append("Ash lenses in the shrine floor, one per autumn, generations deep. The rites were kept.")
	match GameState.get_var("ending_choice"):
		1:
			slides.append("Three settlements, one pottery style, and no burn layer anywhere. They chose each other.")
		3:
			slides.append("The village ends mid-layer, without violence. Downstream, a younger site begins: same pots, same stars.")
		_:
			slides.append("Tribute lists in a foreign hand. And beneath them, unbroken, century over century — the hearth.")
	slides.append("The Seven Sisters still rise over the valley. Sowing time still comes when they go from the sky.")
	slides.append("BRONZE AGE FARMER")

func advance():
	index += 1
	if index >= slides.size():
		GameState.set_var("game_complete", 1)
		epilogue_finished.emit()
		get_tree().change_scene_to_file("res://scenes/ui/play_again_screen.tscn")
		return
	text_label.text = slides[index]
	text_label.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(text_label, "modulate:a", 1.0, 0.7)
	tween.tween_interval(SLIDE_TIME - 1.4)
	tween.tween_property(text_label, "modulate:a", 0.0, 0.7)
	tween.tween_callback(advance)
