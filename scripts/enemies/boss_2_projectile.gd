extends Hitbox

@export var speed: float = 250.0


var direction: Vector2

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer



func _ready() -> void :
	animated_sprite_2d.play("loop")
	damage = Damage.new()
	damage.damage_type = damage.DamageType.PROJECTILE


func _physics_process(delta: float) -> void :

	global_position += direction.normalized() * speed * delta


func _on_area_entered(target: Area2D) -> void :
	if target is Hurtbox:



		hit.emit(target)
		target.receive_hit(damage)
		set_deferred("monitorable", false)
		set_deferred("monitoring", false)
		animated_sprite_2d.play("hit")
		await animated_sprite_2d.animation_finished
		queue_free()


func parry():
	var normal = (global_position - Game.player.sprite_2d.global_position).normalized()
	var reflected_direciton = direction.bounce(normal).normalized()
	direction = reflected_direciton

	set_collision_mask_value(5, false)
	set_collision_mask_value(6, true)
	damage.amount = 50
	damage.random_variation = 0.0






func _on_timer_timeout() -> void :

	monitorable = false
	monitoring = false
	animated_sprite_2d.play("destroy")
	await animated_sprite_2d.animation_finished
	queue_free()
