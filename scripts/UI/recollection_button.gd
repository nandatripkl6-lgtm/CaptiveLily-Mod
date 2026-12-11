extends TextureButton


var scene_name: = ""


func _ready() -> void :
	scene_name = name
	texture_normal = load("res://resources/UI/recollection/%s_unfocused.png" % scene_name)
	texture_focused = load("res://resources/UI/recollection/%s.png" % scene_name)



func _on_mouse_entered() -> void :
	grab_focus()



func _on_focus_entered() -> void :
	SoundManager.play_sfx("CursorMoveA")
