extends Hurtbox


func _on_hurt(damage: Damage) -> void :
	$SheildFlash.play()

func _process(delta: float) -> void :
	scale.x = 1.0 if $"../Sprite2D".flip_h == false else -1.0
