extends Node
class_name DialogueManager
signal set_dialogue



var seen_dialogues: Dictionary = {}

func has_seen(dialogue_id: StringName) -> bool:
	return seen_dialogues.has(dialogue_id)

func has_seen_all(dialogue_ids: Array[StringName]) -> bool:
	for id in dialogue_ids:
		if not seen_dialogues.has(id):
			return false
	return true

func mark_seen(dialogue_id: StringName) -> void :
	seen_dialogues[dialogue_id] = true


func reset():
	seen_dialogues.clear()
