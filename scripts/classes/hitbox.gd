extends Area2D
class_name Hitbox

signal hit(hurtbox)

var damage: Damage

func _init() -> void :
	area_entered.connect(_on_area_entered)

func _on_area_entered(hurtbox: Area2D) -> void :
	if hurtbox is Hurtbox:
		hit.emit(hurtbox)
		hurtbox.receive_hit(damage)
