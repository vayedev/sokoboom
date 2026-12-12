class_name mainGame
extends Node

const LEVEL_DEMO	: String = "placeholder"

#DONE add music theme
#DONE add rudimentary dialogues (kinda wip i guess)
#DONE add a restart level button
#DONE add pause menu
#OK beautify the pause menu
#DONE add a control scheme to tell the players about controls
#DONE add the ability to mute music
#TODO make the explosion effect good for the bomb
#TODO add more levels, probably
#DONE add story dialogue orientation
#TODO add story dialogue ending
#TODO add a boss fight, probably
#TODO make the main music theme more groovy

const mainMenuScene : String = "uid://dtrggko3s8tat"

#credit to @FatEarthStudio on youtube because I can't fathom how to load a scene myself
#WorldRoot nodes
@onready var level_root	: Node2D = %LevelRoot
@onready var entity_root: Node2D = %EntityRoot
const LEVEL_0		: String = "uid://v2mjn4qxkmm" # tutorial level
const LEVEL_1		: String = "uid://dyvfnibbus0kg"
const LEVEL_2		: String = "uid://cgr01vo716145"
const LEVEL_3		: String = "uid://c7cgryblqs0mw"
const LEVEL_4		: String = "uid://dghqp2fuxv4x1"
const LEVEL_5		: String = "uid://dg56uwvm2pgnt"

const LEVEL_BOSS_1 	: String = "uid://ixl2goxild84"
const LEVEL_LIST: Array[String] = 	[ LEVEL_0,
									LEVEL_1,
									LEVEL_2,
									LEVEL_3,
									LEVEL_4,
									LEVEL_5,
									]
const PLAYER 	: String = "uid://cl13fcer0suuv"

var player 			: Player 	= null
var _current_level 	: BaseLevel = null
var _current_level_index : int	= 0

#UIRoot nodes
@onready var pause_root		: Control = %PauseRoot
@onready var transition_root: Control = %TransitionRoot
@onready var control_scheme: Control = %control_scheme

#AudioMaster nodes
@onready var main_music: AudioStreamPlayer = %MainMusic


func _ready() -> void:
	_init_player()
	load_level(LEVEL_LIST[_current_level_index])
	systemManager.level_won.connect(_on_level_won)
	main_music.play()
	control_scheme.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		control_scheme.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		print("trying to pause")
		if get_tree().paused:
			pause_root.visible = false
			get_tree().paused = false
		else:
			pause_root.visible = true
			get_tree().paused = true
	elif event.is_action_pressed("restart_level"):
		load_level(LEVEL_LIST[_current_level_index])
	elif event.is_action_pressed("mute"):
		if main_music.volume_linear == 0:
			main_music.volume_linear = 1
		else:
			main_music.volume_linear = 0
##func _input(event: InputEvent) -> void:
##	if not OS.is_debug_build():
##		return
##
##	if event.is_action_pressed(&"debug_quit"):
##		quit_game()


## Called to quit the application
## Propagates the close request notification to every node, and then quits the application
##func quit_game() -> void:
##	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
##	get_tree().quit()


## Loads a level scene that must extend BaseLevel
func load_level(level_scene : String) -> void:
	# Make sure this is called during idle time
	print("loading: ", level_scene)
	_perform_level_load.call_deferred(level_scene)


func _perform_level_load(level_scene_uid : String) -> void:
	if is_instance_valid(_current_level):
		_current_level.queue_free()
		_current_level = null
		# Wait to allow the queued deletion to process so it is out of the scene tree
		await get_tree().process_frame
	

	var new_level_packed : PackedScene = (
			ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene
	)

	if new_level_packed == null:
		push_error("Could not load level as a packed scene: " + level_scene_uid)
		return

	var new_level : Node = new_level_packed.instantiate()

	if not new_level:
		push_error("Could not instantiate new level " + level_scene_uid)
		return

	if new_level is not BaseLevel:
		new_level.free()  # Level must be freed to avoid unreferenced orphan nodes
		push_error("Loaded level is not of type BaseLevel " + level_scene_uid)
		return
	# FUTURE (main menu): Should have a fall back scene

	_current_level = new_level as BaseLevel

	level_root.add_child(_current_level)
	systemManager.level_changed()
	_place_player_at_level_spawn()

func load_next_level() -> void:
	_current_level_index += 1
	transition_root.get_node("WinMenu").visible = false
	if _current_level_index >= len(LEVEL_LIST):
		print("next level is out of bounds. or game done?")
		_current_level_index = 0
		print("setting level index to ", _current_level_index)
		get_tree().change_scene_to_file(mainMenuScene)
		return
	await get_tree().process_frame
	load_level(LEVEL_LIST[_current_level_index])

	

## Instantiates the player and adds it to the entity layer
func _init_player() -> void:
	var player_scene : PackedScene = ResourceLoader.load(PLAYER) as PackedScene
	if player_scene == null:
		push_error("Could not load player scene: " + PLAYER)
		return

	var player_instance : Node = player_scene.instantiate()
	if not player_instance:
		push_error("Could not instantiate player scene " + PLAYER)
		return

	if player_instance is not Player:
		player_instance.free() # Node must be freed to avoid unreferenced orphan nodes
		push_error("Loaded player scene is not of type Player " + PLAYER)
		return

	player = player_instance as Player

	entity_root.add_child(player)


## Finds the default spawn location in currently loaded level, and places
## the Player at that position.
func _place_player_at_level_spawn() -> void:
	if player == null:
		push_error("Cannot place player in level because it is null")
		return
	if _current_level == null:
		push_error("Cannot place player into level because level is null")
		return

	player.global_position = _current_level.get_default_player_spawn()


func _init_systems() -> void:
	pass # FUTURE (systems): Will be called to set up high level systems

func _on_level_won() -> void:
	transition_root.get_node("WinMenu").visible = true
	load_next_level()
