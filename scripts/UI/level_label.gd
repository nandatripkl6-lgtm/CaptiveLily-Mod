extends Control

@onready var label: Label = $Label



var tween: Tween

func _ready() -> void :
	if get_tree().current_scene.name != "SafeRoom":
		return
	if not Game.dialogue_manager.has_seen("1-5-Sui"):
		return
	show_level()
	tween = get_tree().create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 3.5)
	tween.tween_property(label, "modulate:a", 0.0, 1.5)
	tween.tween_callback(self.hide)



func show_level():
	if get_tree().current_scene.name != "SafeRoom":
		return
	if not Game.dialogue_manager.has_seen("1-5-Sui"):
		return
	if tween:
		tween.kill()
		tween = null
	show()
	label.modulate.a = 1.0
	label.text = tr("SAFE_HOUSE_LEVEL").format({"level": Game.current_level})
