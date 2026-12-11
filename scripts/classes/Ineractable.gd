extends Area2D
class_name Interactable

@export var sprite: Node2D
@export var options: Array[String] = ["INTERACT"]

func _init() -> void :
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func interact(_option_id: String) -> void :

	pass


func _on_body_entered(player: Player) -> void :
	player.register_interactable(self, options)
	if sprite:
		shining()

func _on_body_exited(player: Player) -> void :
	player.unregister_interactable()
	if sprite:
		stop_shining()


func shining():
	sprite.material.set_shader_parameter("outline_width", 1.0)

func stop_shining():
	sprite.material.set_shader_parameter("outline_width", 0.0)
