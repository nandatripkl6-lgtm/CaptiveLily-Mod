extends Node2D
class_name Level

@onready var phantom_camera_2d: PhantomCamera2D = $PhantomCamera2D
@onready var player: Player = $Player
@onready var ui: UIControler = $UI
@onready var directional_light_2d: DirectionalLight2D = $DirectionalLight2D




func _ready() -> void :
	Dialogic.signal_event.connect(_on_dialogic_signal)
	Game.cinema_mode.cinema_start.connect(_on_cinima_start)
	Game.cinema_mode.cinema_finish.connect(_on_cinima_finish)
	Game.weapon_current_stats.update_stats()
	directional_light_2d.show()







func set_camera_shake(amplitude: float, duration: float) -> void :
	phantom_camera_2d.noise.amplitude = max(amplitude, 0.0)

	var tween = get_tree().create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(phantom_camera_2d.noise, "amplitude", 0.0, duration)


func _on_cinima_start():
	ui.visible = false

func _on_cinima_finish():
	ui.visible = true

func _on_dialogic_signal(_argument: String):
	pass
