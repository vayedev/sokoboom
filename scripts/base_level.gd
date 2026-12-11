@abstract
class_name BaseLevel
extends Node2D
## Abstract class for levels
## Provides default global position for player to be placed in level
@abstract func get_default_player_spawn() -> Vector2

@export var is_boss_level : bool = false

func _ready() -> void:
	systemManager.goals_reached.connect(on_goals_filled)
	
func on_goals_filled() -> void:
	if is_boss_level:
		boss_hit() # is not implemented yet
		return
	else:
		systemManager.complete_level()
		
func boss_hit() -> void:
	pass
