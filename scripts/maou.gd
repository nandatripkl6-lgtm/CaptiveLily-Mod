extends CharacterBody2D
class_name Maou



@export var player: Player
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var chain_bind_heroine: Sprite2D = $ChainBindHeroine

@export var medkit_scene: PackedScene

var has_thrown_medkit_this_battle: = false

var acceleration: = 1500.0

var anim_state: String = ""
var pending_state: String = ""


const TRANSITIONS: = {
	"idle": {
		"walk": "idle_to_walk", 
		"back_walk": "idle_to_back_walk", 
		"run": "idle_to_run", 
	}, 
	"walk": {
		"idle": "walk_to_idle", 
	}, 
	"back_walk": {
		"idle": "back_walk_to_idle", 
	}, 
	"run": {
		"idle": "run_to_idle", 
	}, 
}

func _ready() -> void :

	if not player:
		var target = get_tree().get_first_node_in_group("Player")
		player = target
	player.maou = self



func face_to(target: Node2D):

	var dir_to_target = (target.global_position - global_position).normalized()
	if dir_to_target.x > 0:
		sprite_2d.flip_h = false
		%Weapon.scale.y = 1
	else:
		sprite_2d.flip_h = true
		%Weapon.scale.y = -1


func set_anim(target_state: String) -> void :
	if anim_state == target_state:
		return


	if pending_state != "":
		return

	if TRANSITIONS.has(anim_state) and TRANSITIONS[anim_state].has(target_state):
		pending_state = target_state
		var transition_name = TRANSITIONS[anim_state][target_state]
		animation_player.play(resolve_anim_name(transition_name))
	else:
		anim_state = target_state
		animation_player.play(resolve_anim_name(target_state))


func use_alt_anim_set() -> bool:

	return Game.current_chapter == 2 and Game.current_level <= 7 and get_tree().current_scene.name != "SafeRoom"


func resolve_anim_name(base_name: String) -> String:
	if use_alt_anim_set():
		var alt_name: = base_name + "_2"
		if animation_player.has_animation(alt_name):
			return alt_name
	return base_name


func _on_animation_player_animation_finished(_anim_name: StringName) -> void :
	if pending_state != "":
		anim_state = pending_state
		pending_state = ""
		animation_player.play(resolve_anim_name(anim_state))


func throw_medkit() -> void :
	if medkit_scene == null:
		return
	if player == null or not is_instance_valid(player):
		return

	var medkit = medkit_scene.instantiate()
	get_tree().current_scene.add_child(medkit)
	medkit.setup(sprite_2d.global_position, player.global_position)
