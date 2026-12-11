extends LimboState

var character: Boss
var anime: AnimationPlayer

var towers: Array
var tower_summoned: = false

func _enter() -> void :
	tower_summoned = false
	character = agent
	anime = character.animation_player
	if character.from_weak_to_stand:
		character.from_weak_to_stand = false
	else:
		anime.play("pray_start")
		await anime.animation_finished
	anime.play("pray_loop")
	summon_towers()


func _update(delta: float) -> void :
	if character.stats.health <= 0:
		dispatch("any_to_dead")

	if tower_summoned and towers.is_empty():
		tower_summoned = false
		dispatch("chase_to_attack")


func summon_towers():
	var dir = character.get_parent()
	var po = [Vector2(170, 170), Vector2(-170, 170), Vector2(170, -170), Vector2(-170, -170)]
	for i in range(4):
		var tower = preload("res://enemies/1_st_summon.tscn").instantiate()
		tower.died.connect(_tower_destoried)
		tower.source = character
		tower.position = po[i]
		towers.append(tower)
		dir.add_child(tower)
	tower_summoned = true


func _tower_destoried(node):
	towers.erase(node)
