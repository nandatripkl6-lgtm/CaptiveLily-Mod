extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
const LOADING_SCREEN = preload("res://UI/loading_screen.tscn")




func _ready() -> void :
	animation_player.play("start")
	Game.cursor.change_cursor(0)

func play_logo_sfx():
	var rand = randf()
	if rand < 0.5:
		SoundManager.play_sfx("logo1")
	else:
		SoundManager.play_sfx("logo2")


func _on_animation_player_animation_finished(_anim_name: StringName) -> void :
	var loading_scene = LOADING_SCREEN.instantiate()
	add_child(loading_scene)
