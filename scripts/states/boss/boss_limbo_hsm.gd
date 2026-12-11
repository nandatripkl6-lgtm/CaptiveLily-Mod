extends LimboHSM
@export var character: Boss

@onready var chase: LimboState = $Chase
@onready var attack: LimboState = $Attack
@onready var dead: LimboState = $Dead


func _ready() -> void :
	_binding_setup()
	initialize(character)
	set_active(true)

func _binding_setup():
	add_transition(ANYSTATE, dead, "any_to_dead")
	add_transition(chase, attack, "chase_to_attack")
	add_transition(attack, chase, "attack_to_chase")
