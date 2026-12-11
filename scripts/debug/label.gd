extends Label

@export var state: LimboState

func _process(_delta: float) -> void :
	text = str(state.current_move_state)
