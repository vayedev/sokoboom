extends Moveables
class_name Bomb

@onready var explode_sfx: AudioStreamPlayer = $explode_sfx
var exploded : bool = false

func _input(event: InputEvent) -> void:
	if exploded || systemManager.level_completed:
		return
	if event.is_action_pressed("interact"):
		var broken := systemManager.destroy_block(tile())
		systemManager.explosion_record(self, broken)
		explode_sfx.play()
		set_exploded(true)

func set_exploded(value_true : bool) -> void:
	exploded = value_true
	visible = not value_true
	if value_true:
		systemManager.moveables.erase(self)
	elif not systemManager.moveables.has(self):
		systemManager.moveables.append(self)
