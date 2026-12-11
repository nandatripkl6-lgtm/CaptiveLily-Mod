extends Control


@onready var close_button: TextureButton = $PanelContainer / CloseButton

var current_cgs: Array[Texture2D] = []
var current_index: = 0
var is_viewing_cg: = false



func _ready() -> void :
	Game.cursor.change_cursor(1)
	close_button.pressed.connect(close)
	for button in $PanelContainer / MarginContainer / GridContainer.get_children():
		button.pressed.connect(open_cg.bind(button.cgs))



func open_cg(cgs: Array[Texture2D]):
	if cgs.is_empty():
		return

	current_cgs = cgs.duplicate()
	current_index = 0
	is_viewing_cg = true

	_show_current_cg()



func _show_current_cg() -> void :
	Game.UI.show_cg(current_cgs[current_index])


func _next_cg() -> void :
	current_index += 1

	if current_index >= current_cgs.size():
		_close_cg_viewer()
	else:
		_show_current_cg()



func _close_cg_viewer() -> void :
	Game.UI.hide_cg()
	current_cgs.clear()
	current_index = 0
	is_viewing_cg = false



func _unhandled_input(event: InputEvent) -> void :
	if not is_viewing_cg:
		return

	if event.is_action_pressed("shoot"):
		_next_cg()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("melee_attack"):
		_close_cg_viewer()
		get_viewport().set_input_as_handled()

	if event.is_action_pressed("escape"):
		_close_cg_viewer()
		get_viewport().set_input_as_handled()


func close():
	if is_viewing_cg:
		_close_cg_viewer()
		return

	Game.cursor.check_weapon_cursor()
	queue_free()
