extends Control
class_name MainMenuParent

#DONE add an actually(well it's stylized okay) good main menu

const mainStoryOrientationScene : String = "uid://diyr2bl26c2n3"
@onready var quit_button: Button = $QuitButton
@onready var start_button: Button = $StartButton


func _ready():
	start_button.grab_focus.call_deferred()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file(mainStoryOrientationScene)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
