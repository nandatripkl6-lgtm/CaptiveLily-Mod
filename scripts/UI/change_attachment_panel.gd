extends Control




var weapon_name: String
var attachment: String
var attachment_slot: AttachmentSlot


const name_transfer = {
	"Revolver": "M500", 
	"SMG": "MP7", 
	"Rifle": "AK-74", 
	"Shotgun": "M870", 
	"Sniper": "TAC-50", 
	"Grenade": "M67", 
	"GrenadeLauncher": "M32", 
	"RocketLauncher": "RPG-7"
}


func _ready() -> void :
	%Label.text = tr("ATTACHMENT_REPLACE_CONFIRM").format({"weapon": name_transfer[weapon_name]})
	$PanelContainer / VBoxContainer / HBoxContainer / Yes.grab_focus()


func _on_yes_pressed() -> void :
	attachment_slot.attachment_equiped(attachment, weapon_name)
	queue_free()


func _on_no_pressed() -> void :
	queue_free()


func _unhandled_input(event: InputEvent) -> void :
	if event is InputEventKey:
		get_viewport().set_input_as_handled()

	if event.is_action_pressed("escape"):
		queue_free()
