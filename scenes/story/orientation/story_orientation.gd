extends Control

@onready var dialogue: Label = %dialogue
const mainGameScene : String = "uid://b1h3wvhoctjh1"

var monologue_dialogue_index : int = 0
const monologue_dialogue : Array = ["Time to move some boxes!", "And time to blow up some walls!"]

func _ready() -> void:
	show_dialogue()
	print(monologue_dialogue_index)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("next_level"):
		print("sigma ", monologue_dialogue_index) 
		show_next_dialogue()
		
func show_dialogue() -> void:
	dialogue.text = monologue_dialogue[monologue_dialogue_index]
	
		
func show_next_dialogue() -> void:
	monologue_dialogue_index += 1
	if monologue_dialogue_index >= len(monologue_dialogue):
		get_tree().change_scene_to_file(mainGameScene)
		return
	show_dialogue()
