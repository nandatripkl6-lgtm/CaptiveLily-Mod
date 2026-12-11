extends LimboHSM

@export var character: Enemy

@onready var chase_state: LimboState = $ChaseState
@onready var idle_state: LimboState = $IdleState
@onready var move_state: LimboState = $MoveState
@onready var attack_state: LimboState = $AttackState
@onready var hurt_state: LimboState = $HurtState
@onready var dead_state: LimboState = $DeadState


func _ready() -> void :
	_binding_setup()
	initialize(character)
	set_active(true)

func _binding_setup():
	add_transition(ANYSTATE, dead_state, "any_to_dead")
	add_transition(ANYSTATE, hurt_state, "any_to_hurt")
	add_transition(chase_state, idle_state, "chase_to_idle")
	add_transition(chase_state, attack_state, "chase_to_attack")
	add_transition(idle_state, chase_state, "idle_to_chase")
	add_transition(idle_state, move_state, "idle_to_move")
	add_transition(move_state, chase_state, "move_to_chase")
	add_transition(move_state, idle_state, "move_to_idle")
	add_transition(attack_state, chase_state, "attack_to_chase")
	add_transition(hurt_state, chase_state, "hurt_to_chase")
