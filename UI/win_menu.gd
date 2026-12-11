class_name UI_WIN
extends Control

#yessa pantat bergoyang besar 42069

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("next_level") and systemManager.level_completed:
		print(systemManager.next_level_confirm)
		systemManager.next_level_confirm = true
		print("IMA SEND YOU TO THE |next| SHADOW REALM")
		print(systemManager.next_level_confirm)
	else:
		pass
