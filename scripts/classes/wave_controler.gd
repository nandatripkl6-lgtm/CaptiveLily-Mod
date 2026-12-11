extends Node2D
class_name WaveController

signal finish

@export var wave_strength: Array[int] = [80, 100, 120]
@export var room_size: Vector2 = Vector2(400, 200)
@export var simple_enemies: Array[PackedScene]

const ENEMY_BIRTH_EFFECT = preload("res://effects/enemy_birth_effect.tscn")

var current_wave: int = 0
var active_enemies: Array = []

func start_wave(wave_index: int):
	Game.event_bus.wave_cleared_gap.emit()
	current_wave = wave_index
	var total_strength = 0
	var wave_limit = wave_strength[wave_index]
	SoundManager.play_sfx("EnemyGenerate")

	while total_strength < wave_limit:
		var simple_enemy: PackedScene = simple_enemies.pick_random()
		var instance = simple_enemy.instantiate()
		spawn_enemy(instance)
		total_strength += instance.strength

func spawn_enemy(instance):
	Game.is_in_battle = true
	var rand_pos = Vector2(
		randf_range(position.x - room_size.x, position.x + room_size.x), 
		randf_range(position.y - room_size.y, position.y + room_size.y)
	)
	var effect = ENEMY_BIRTH_EFFECT.instantiate()
	effect.global_position = rand_pos + global_position
	instance.position = rand_pos
	call_deferred("add_child", instance)
	get_tree().current_scene.get_node("Effects").add_child(effect)
	instance.died.connect(_on_enemy_died)
	active_enemies.append(instance)


func _on_enemy_died(enemy):
	active_enemies.erase(enemy)
	if active_enemies.size() == 0:

		if current_wave + 1 < wave_strength.size():
			await get_tree().create_timer(1.0, false).timeout
			start_wave(current_wave + 1)
		else:
			finish.emit()
