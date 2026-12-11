extends Control

@export var main_menu 		: String 	= "uid://dtrggko3s8tat"
@export var splash_rect		: TextureRect


@export var in_time		: float		= 0.5
@export var fade_in_time: float 	= 1.0
@export var pause_time	: float		= 1.5
@export var fade_out_time: float	= 1.0
@export var out_time	: float		= 0.5

func _ready() -> void:
	fade()

func fade() -> void:
	splash_rect.modulate.a = 0.0
	var tween = self.create_tween()
	tween.tween_interval(in_time)
	tween.tween_property(splash_rect, "modulate:a", 1.0, fade_in_time)
	tween.tween_interval(pause_time)
	tween.tween_property(splash_rect, "modulate:a", 0.0, fade_out_time)
	tween.tween_interval(out_time)
	await tween.finished
	get_tree().change_scene_to_file(main_menu)
