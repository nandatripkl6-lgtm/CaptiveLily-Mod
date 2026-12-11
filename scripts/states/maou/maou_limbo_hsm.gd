extends LimboHSM

@export var character: Maou

@onready var off_combat: LimboState = $OffCombat
@onready var in_combat: LimboState = $InCombat


func _ready() -> void :
	_binding_setup()
	initialize(character)
	set_active(true)

func _binding_setup():
	add_transition(off_combat, in_combat, "off_to_in")
	add_transition(in_combat, off_combat, "in_to_off")
