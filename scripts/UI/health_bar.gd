extends TextureProgressBar

@export var stats: Stats
@onready var eased_health_bar: TextureProgressBar = $EasedHealthBar
@onready var health_bar: TextureProgressBar = $HealthBar

func _ready() -> void :
	stats.health_changed.connect(update_health)
	update_health(stats.health, stats.max_health)

func update_health(current, max_health) -> void :
	if current == max_health or current == 0:
		visible = false
	else:
		visible = true
	var percentage: float = current / float(max_health)
	health_bar.value = percentage
	create_tween().tween_property(eased_health_bar, "value", percentage, 0.3)
