extends Node
#WRITTEN IN pure pain

class Move:
	var node: Moveables
	var direction: Vector2i
	func undo() -> void:
		if is_instance_valid(node):
			node._slide(-direction) 
			## the reverse function moves here so the actual undo function doesn't have to know 
			## what kind of object is it
			## be it bomb or block
			
class ActionExplode:
	var bombnom : Bomb
	var map		: TileMapLayer
	var broken 	: Array
	func undo() -> void:
		for tile in broken:
			map.set_cell(tile.cell, tile.source, tile.atlas, tile.alt)
		if is_instance_valid(bombnom):
			bombnom.set_exploded(false)
				
signal level_won
signal goals_reached
var win_score_needed = false
var level_completed : bool = false
var is_goal_reached: bool = false

var collideable_tile_map 	: TileMapLayer
var win_tile_map			: TileMapLayer
var moveables 				: Array[Moveables]

var next_level_confirm : bool = false

var past_turns: Array[Array]	# stores a list of past turns so we can implement undo later


## tile inside every function is a variable that stores coordinates 
## in vector integers

func level_changed() -> void:
	next_level_confirm 	= false
	level_completed 	= false
	is_goal_reached 	= false
	past_turns.clear()
	collideable_tile_map = get_tree().get_first_node_in_group("LevelMapLayer")
	win_tile_map = get_tree().get_first_node_in_group("LevelWinLayer")
	
func world_to_tile_coord(tilemap : TileMapLayer, tile: Vector2i) -> Vector2i:
	var worldPosition = Vector2(tile) * 16.0 + Vector2(8.0, 8.0)
	return tilemap.local_to_map(tilemap.to_local(worldPosition))
	
func is_tile_a_wall(tile: Vector2i) -> bool:
	if collideable_tile_map == null:
		return false
	return collideable_tile_map.get_cell_source_id(world_to_tile_coord(collideable_tile_map, tile)) == 1

#func is_tile_a_win(tile: Vector2i) -> bool:
#	if win_tile_map == null:
#		return false
#	return collideable_tile_map.get_cell_source_id(world_to_tile_coord(win_tile_map, tile)) != -1

func find_blocks(tile: Vector2i) -> Moveables:
	for node: Moveables in moveables:
		if node.tile() == tile:
			return node
	return null
	
func add_move_toTurns(node: Moveables, direction: Vector2i) -> void:
	var move := Move.new()
	move.node = node
	move.direction = direction
	past_turns.back().append(move)

func undo_last_move() -> void:
	if !past_turns.is_empty():
		var last_moves: Array = past_turns.pop_back()
		for move_action in range(last_moves.size() -1, -1, -1):
			last_moves[move_action].undo()
			#i need to implement bombs aiuygfagsabsakno
	check_win() 

func break_tile_setToFloor(tile: Vector2i) -> void:
	collideable_tile_map.set_cell(world_to_tile_coord(collideable_tile_map, tile), 2, Vector2i.ZERO, 0)

func check_win() -> void:
	if level_completed or win_tile_map == null:
		return                                                                                                                         
	var filled := all_goals_covered()
	if filled and not is_goal_reached:
		goals_reached.emit()                                                                                                            
	is_goal_reached = filled

func complete_level() -> void:
	if level_completed:
		return
	level_completed = true
	await get_tree().create_timer(0.25).timeout
	level_won.emit()

## i always asks myself what's tile why did i write it so many times
## turns out i stored that information from the deepest pit of my brain
## so its not easily referenced by myself, what am i even talking about
func all_goals_covered() -> bool:
	var goals_needed := win_tile_map.get_used_cells() #this works
	if goals_needed.is_empty():
		return false
	
	for cells in goals_needed: # loop works
		var goal_tile : Vector2i = Vector2i((win_tile_map.to_global(win_tile_map.map_to_local(cells)) / 16.0).floor()) #this just make sures that the coordinates stays consistent and hopefully doest break and also to specify if the tile is a goal/win tile
		var is_covered : bool = false
		for node in moveables:
			if node is Player:
				continue
			if node is Bomb:
				continue
			if node.tile() == goal_tile:
				is_covered = true
				break #breakitralph
				
		if not is_covered:
			return false
	return true
	
func destroy_block(center: Vector2i) -> Array:
	var broken : Array = []
	for direction in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var tile_direction = center + direction
		if is_tile_a_wall(tile_direction):
			var cell := Vector2i(world_to_tile_coord(collideable_tile_map, tile_direction))
			broken.append({"cell" : cell, "source": collideable_tile_map.get_cell_source_id(cell), "atlas": collideable_tile_map.get_cell_atlas_coords(cell), "alt": collideable_tile_map.get_cell_alternative_tile(cell)})
			# remember this long ahh parameter
			collideable_tile_map.set_cell(cell, 2, Vector2i.ZERO, 0) 
		print(broken, " destroyed.")  # for debugging too
	return broken

func explosion_record(bombnom: Bomb, broken: Array) -> void:
	var bomb_exploded := ActionExplode.new()
	bomb_exploded.bombnom = bombnom
	bomb_exploded.map = collideable_tile_map
	bomb_exploded.broken = broken
	
	past_turns.append([bomb_exploded])
