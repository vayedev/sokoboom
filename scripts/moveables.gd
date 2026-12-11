extends Node2D
class_name Moveables
# credit to @devpoodle and @MostlyMadProductions on youtube, because without them 
# this game will be the jankiest thing you've ever played

@export var sprite: Node2D


var sprite_node_pos_tween: Tween

func _enter_tree() -> void:
	systemManager.moveables.append(self)
	
func _exit_tree() -> void:
	systemManager.moveables.erase(self)

func can_move(direction: Vector2i) -> bool:
	if systemManager.is_tile_a_wall(tile() + direction):
		print("nope, you can't go there mate")
		return false
	var moveables  := systemManager.find_blocks(tile() + direction)
	if moveables:
		return moveables.can_move(direction)
	return true
	
func tile() -> Vector2i:
	return Vector2i((global_position / 16.0).floor())

func _move(direction: Vector2i) -> void:
	var moveables  := systemManager.find_blocks(tile() + direction)
	if moveables:
		moveables._move(direction)
	_slide(direction)
	
	systemManager.add_move_toTurns(self, direction)
 
func _slide(direction: Vector2i) -> void:
	var sprite_pos := sprite.global_position
	global_position = Vector2(tile() + direction) * 16.0 + Vector2(8.0, 8.0)
	sprite.global_position = sprite_pos
 	
	#this one is from @MostlyMadProductions
	if sprite_node_pos_tween:
		sprite_node_pos_tween.kill()
	sprite_node_pos_tween = create_tween()
	sprite_node_pos_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	sprite_node_pos_tween.tween_property(sprite, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)
