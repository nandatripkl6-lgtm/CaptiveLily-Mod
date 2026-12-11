extends Sprite2D
class_name Cursor


const DOT_LARGE = preload("res://resources/UI/cursor/dot_large.png")
const POINTER_SCIFI_A = preload("res://resources/UI/cursor/pointer_scifi_a.png")
const TARGET_A = preload("res://resources/UI/cursor/target_a.png")

var current_cursor: = 0


func _ready() -> void :
	change_cursor(0)


func _process(_delta: float) -> void :
	global_position = get_viewport().get_mouse_position()


func check_weapon_cursor():
	var player = Game.player
	if !player:
		return
	if player.weapon_manager.current_weapon == null:
		change_cursor(0)
	elif player.weapon_manager.current_weapon is RangedWeapon:
		change_cursor(2)
	elif player.weapon_manager.current_weapon is ThrowableWeapon:
		change_cursor(3)


func change_cursor(mode):
	if mode == -1:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		texture = null
		offset = Vector2(0, 0)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		set_cursor_size(0)
		match mode:
			0:
				texture = null
				offset = Vector2(0, 0)
			1:
				texture = POINTER_SCIFI_A
				offset = Vector2(13, 13)
			2:
				texture = TARGET_A
				offset = Vector2(0, 0)
			3:
				texture = DOT_LARGE
				offset = Vector2(0, 0)


func set_cursor_size(v):
	var num = 0.75 + 0.5 * v
	scale = Vector2(num, num)
