extends StaticBody2D

func open_the_door():

	$AnimatedSprite2D.play("default")
	$CollisionShape2D.set_deferred("disabled", true)
