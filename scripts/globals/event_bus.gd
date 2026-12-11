extends Node
class_name EventBus

signal open_box_prop(v)

signal sleep_to_save

signal chain_disappear

signal wave_cleared_gap

func sleep():
	sleep_to_save.emit()
