extends Area2D





var velocity: = Vector2.ZERO
var friction: = 400.0
var follow_ui: = false
var collected: = false
@export var follow_speed: = 400.0
@export var rotate_speed: = 12.0
var player: Player

func _process(delta):
	if follow_ui and player:





		var target_pos = player.sprite_2d.global_position

		var desired_dir = (target_pos - global_position).normalized()
		var current_dir = Vector2.RIGHT.rotated(randf_range(0.5, 1.0) * TAU) if velocity.length() == 0.0 else velocity.normalized()


		var angle_diff = current_dir.angle_to(desired_dir)
		var max_rotation = rotate_speed * delta
		var rotation_angle = clamp(angle_diff, - max_rotation, max_rotation)

		var new_dir = current_dir.rotated(rotation_angle)
		velocity = new_dir * follow_speed
		global_position += velocity * delta
		rotation = velocity.angle()

		if global_position.distance_to(target_pos) < 25.0:
			_on_reached_ui()
	else:
		position += velocity * delta
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

func initialize_random_velocity():
	var angle = randf() * TAU
	var speed = randf_range(100, 200)
	velocity = Vector2.RIGHT.rotated(angle) * speed


func start_auto_collect() -> void :
	if collected:
		return
	z_index = 100
	player = get_tree().get_first_node_in_group("Player")
	follow_ui = true


func _on_body_entered(_body: Node2D) -> void :
	start_auto_collect()


func _on_reached_ui():
	Game.effect_manager.spawn_mana_particles(global_position)
	SoundManager.play_sfx("ManaAbsorb")
	Game.inventory_data.money += 10
	if Game.current_chapter == 4 and Game.current_level <= 3:
		Game.player_skill.blessing_of_the_angel_current_energy += 50
		Game.player_skill.matter_creation_current_energy += 50
		Game.player_skill.law_of_time_current_energy += 50
		Game.player_skill.power_of_maou_current_energy += 50
	else:
		Game.player_skill.blessing_of_the_angel_current_energy += 10
		Game.player_skill.matter_creation_current_energy += 10
		Game.player_skill.law_of_time_current_energy += 10
		Game.player_skill.power_of_maou_current_energy += 10
	queue_free()
