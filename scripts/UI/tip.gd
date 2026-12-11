extends PanelContainer

var viewport_size: Vector2
var initial_pos: Vector2
const mouse_offset: = Vector2.ONE * 5.0

func _ready() -> void :
	viewport_size = get_viewport_rect().size
	hide()


func set_mouse_tip(content: String) -> void :

	%Content.text = content


func _on_resized() -> void :
	if get_global_mouse_position().y + size.y > viewport_size.y:
		initial_pos.y = get_global_mouse_position().y - size.y - mouse_offset.y
	else:
		initial_pos.y += mouse_offset.y

	if get_global_mouse_position().x + size.x > viewport_size.x:
		initial_pos.x = get_global_mouse_position().x - size.x
	else:
		initial_pos.x += mouse_offset.x
	global_position = initial_pos


func _input(event: InputEvent) -> void :
	if visible and event is InputEventMouseMotion:
		initial_pos = get_global_mouse_position()
	_on_resized()
