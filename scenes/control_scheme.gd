extends Control
@onready var content: Label = %content
@onready var control_scheme: Control = $"."

@onready var tuto_video_1: VideoStreamPlayer = $TUTO_VIDEO_1
@onready var tuto_video_2: VideoStreamPlayer = $TUTO_VIDEO_2

var control_scheme_index : int = 0
var control_scheme_inside : Array = [
	"WASD / Arrow to walk
	Z: Undo move
	E: Activate bombs
	R: Reset level
	M: Mute music
	Esc / P to pause",
	"How To Play",
	"How To Play"]
	
func _ready() -> void:
	show_control_scheme()

func show_control_scheme() -> void:
	content.text = control_scheme_inside[control_scheme_index]

var tuto_video_index = 1
func show_video() -> void:
	if tuto_video_index == 1:
		tuto_video_1.visible = true
	elif tuto_video_index == 2:
		tuto_video_1.visible = false
		tuto_video_2.visible = true
	elif tuto_video_index >= 3:
		return
	print("heyya video #", tuto_video_index)
	tuto_video_index += 1

func show_next_control_scheme() -> void:
	control_scheme_index += 1
	if control_scheme_index >= len(control_scheme_inside) && tuto_video_index >= 2:
		control_scheme.visible = false
		tuto_video_1.visible = false
		tuto_video_2.visible = false
		return
	if control_scheme_index >= 1:
		show_video()
	show_control_scheme()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		show_next_control_scheme()
	elif event.is_action_pressed("bring_up_control_dialogue"):
		control_scheme.visible = true
		control_scheme_index = 0
		content.text = control_scheme_inside[control_scheme_index]
