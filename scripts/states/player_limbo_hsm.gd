extends LimboHSM

@export var character: Player

@onready var move_state: LimboState = $MoveState
@onready var roll_state: LimboState = $RollState
@onready var buffer_state: LimboState = $BufferState
@onready var hurt_state: LimboState = $HurtState
@onready var dead_state: LimboState = $DeadState
@onready var melee_attack: LimboState = $MeleeAttack
@onready var perfect_roll: LimboState = $PerfectRoll



func _ready() -> void :
	_binding_setup()
	initialize(character)
	set_active(true)

func _binding_setup():
	add_transition(move_state, roll_state, "move_to_roll")
	add_transition(move_state, melee_attack, "move_to_melee")
	add_transition(melee_attack, move_state, "melee_to_move")
	add_transition(roll_state, move_state, "roll_to_move")
	add_transition(dead_state, move_state, "dead_to_move")
	add_transition(ANYSTATE, hurt_state, "any_to_hurt")
	add_transition(ANYSTATE, dead_state, "any_to_dead")
	add_transition(ANYSTATE, buffer_state, "any_to_buffer")
	add_transition(buffer_state, roll_state, "buffer_to_roll")
	add_transition(buffer_state, hurt_state, "buffer_to_hurt")
	add_transition(hurt_state, move_state, "hurt_to_move")
	add_transition(buffer_state, perfect_roll, "buffer_to_perfect")
	add_transition(perfect_roll, move_state, "perfect_to_move")
	add_transition(buffer_state, melee_attack, "buffer_to_melee")
	add_transition(melee_attack, roll_state, "move_to_roll")
