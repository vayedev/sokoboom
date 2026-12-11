class_name Level_0
extends BaseLevel

@onready var player_spawn_point: Marker2D = $playerSpawn

func get_default_player_spawn() -> Vector2:
	return player_spawn_point.global_position
