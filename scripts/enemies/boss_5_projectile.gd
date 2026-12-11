extends Hurtbox






@export var speed: float = 250.0
var direction: Vector2

@export var boss5_yes_rat_no: bool


var player: Player
var initial_dir: Vector2

func _ready() -> void :
	if not player:
		player = get_tree().get_first_node_in_group("Player")
	initial_dir = global_position.direction_to(player.sprite_2d.global_position)

func _physics_process(delta: float) -> void :
	if boss5_yes_rat_no:
		var direction = global_position.direction_to(player.sprite_2d.global_position)
		global_position += direction.normalized() * speed * delta
	else:
		global_position += initial_dir.normalized() * speed * delta
	var distance = global_position.distance_squared_to(player.sprite_2d.global_position)



	if distance < 1000:
		queue_free()


func _on_tree_exited() -> void :
	if not Game.is_in_battle:
		return
	if boss5_yes_rat_no:
		Game.effect_manager.spawn_boss_5_summoned_effect(global_position)
		SoundManager.play_sfx("Boss5Explode2")
	else:
		Game.effect_manager.spawn_rat_potion_effect(global_position)


func _on_hurt(damage: Damage) -> void :
	queue_free()
