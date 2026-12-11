extends Control
@onready var quit_button: TextureButton = %QuitButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void:
	quit_button.grab_focus()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
