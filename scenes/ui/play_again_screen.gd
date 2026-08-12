extends Control

## Shown once the epilogue finishes (Design Pillar 7: no game over — this is
## the story's natural end, not a death screen). Same carved-wood language as
## the title screen. Play Again resets every autoload's transient state
## (GameState.reset_for_new_game) and opens on the cold-open cinematic, same
## as a fresh Begin from the title.

func _ready():
	$Menu/PlayAgain.grab_focus()
	$Menu/PlayAgain.pressed.connect(_on_play_again)
	$Menu/Quit.pressed.connect(_on_quit)

func _on_play_again():
	GameState.reset_for_new_game()
	get_tree().change_scene_to_file("res://scenes/ui/intro_prologue.tscn")

func _on_quit():
	get_tree().quit()
