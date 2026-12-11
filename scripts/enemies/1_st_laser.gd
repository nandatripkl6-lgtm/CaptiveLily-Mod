extends Node2D

@onready var beam_loop: AnimatedSprite2D = $"Beam-loop"
@onready var predict: Sprite2D = $predict
@onready var impact: AnimatedSprite2D = $impact
@onready var impact_2: AnimatedSprite2D = $impact2


var type: = 1
var source: AttackTower

func _ready() -> void :
	set_physics_process(false)
	var damage = Damage.new()
	damage.knockback = 100.0
	damage.source = self
	$Hitbox.damage = damage

	if type == 1:
		var player: Player = get_tree().get_first_node_in_group("Player")
		if not player:
			return
		var target_pos = player.sprite_2d.global_position
		look_at(target_pos)
		await get_tree().process_frame
		await get_tree().process_frame
		predict.show()
		await get_tree().create_timer(0.6, false).timeout
		predict.hide()
		$Hitbox / CollisionShape2D.set_deferred("disabled", false)
		beam_loop.show()
		impact.show()
		impact_2.show()
		SoundManager.play_sfx("SkillLaser")
		beam_loop.play("end")
		impact.play("end")
		impact_2.play("end")
		await beam_loop.animation_finished
		queue_free()

	if type == 2:
		source.died.connect(_source_destoried)
		set_physics_process(true)
		$Hitbox / CollisionShape2D.set_deferred("disabled", false)
		beam_loop.show()
		impact.show()
		impact_2.show()
		beam_loop.play("default")
		impact.play("default")
		impact_2.play("default")


func _physics_process(delta: float) -> void :
	rotation += PI / 4.0 * delta
	impact.rotation = - rotation
	impact_2.rotation = - rotation + PI
	if rotation >= 2 * PI:
		set_physics_process(false)
		attack2_finish()

func attack2_finish():
	beam_loop.play("end")
	impact.play("end")
	impact_2.play("end")
	await beam_loop.animation_finished
	queue_free()


func _source_destoried(_node):
	set_physics_process(false)
	attack2_finish()
