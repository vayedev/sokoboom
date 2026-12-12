extends Control
const mainGameScene : String = "uid://b1h3wvhoctjh1"

@onready var dialogue: Label = %dialogue
@onready var user_confirm: Label = $user_confirm

var monologue_dialogue_index : int = 0
const monologue_dialogue : Array = ["Time to move some boxes!", "And time to blow up some walls!"]


func _ready() -> void:
	show_dialogue()
	fading_user_confirm()
	
func fading_user_confirm() -> void:
	var tween = user_confirm.create_tween()
	var fade_time = 0.8
	tween.set_loops()
	tween.tween_property(user_confirm, "modulate:a", 0, fade_time)
	tween.tween_interval(0.2)
	tween.tween_property(user_confirm, "modulate:a", 1, fade_time)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("next_level"):
		print("monologue index: ", monologue_dialogue_index)
		show_next_dialogue()
		
func show_dialogue() -> void:
	dialogue.text = monologue_dialogue[monologue_dialogue_index]
	
		
func show_next_dialogue() -> void:
	monologue_dialogue_index += 1
	if monologue_dialogue_index >= len(monologue_dialogue):
		get_tree().change_scene_to_file(mainGameScene)
		return
	show_dialogue()
