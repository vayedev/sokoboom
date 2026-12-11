extends Moveables
class_name Player

func _input(event: InputEvent) -> void:
	if systemManager.level_completed: 
		return
	if !event.is_pressed():
		return
	var direction := Vector2i.ZERO	
	if event.is_action_pressed("up"):
		direction = Vector2i.UP
	elif event.is_action_pressed("down"):
		direction = Vector2i.DOWN
	elif event.is_action_pressed("left"):
		direction = Vector2i.LEFT
	elif event.is_action_pressed("right"):
		direction = Vector2i.RIGHT
	elif Input.is_action_just_pressed("undo"):
		systemManager.undo_last_move()
		return
	
	if direction == Vector2i.ZERO:
		return
	if can_move(direction):
		systemManager.past_turns.append([])
		_move(direction)
		systemManager.check_win()

func _process(_delta: float) -> void:

	pass
