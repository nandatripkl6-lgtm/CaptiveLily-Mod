extends TextureProgressBar

@onready var player: Player = $".."
@onready var timer: Timer = $Timer

func _process(_delta: float) -> void :
	var stamina = player.stamina
	value = stamina
	if stamina != 100:
		visible = true
	elif timer.is_stopped() and visible:
		timer.start()

func _on_timer_timeout() -> void :
	visible = false
