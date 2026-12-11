extends PanelContainer

signal b_pressed
signal show_description(str)

@export_enum(
	"extended_mag", 
	"extended_tube", 
	"speed_loader", 
	"quick_mag", 
	"extended_sniper_mag", 
	"penetrator_round", 
	"heavy_round", 
	"AP_core_round", 
	"dense_pellet_load", 
	"split_shot_module", 

	"precision_optics", 
	"vertical_grip", 
	"rapid_trigger", 
	"auto_burst_unit", 
	"pump_accelerator", 
	"shard_core_enhancer", 
	"high_impact_filler", 
	"cluster_core"
)
var attachment_type: String = ""

@onready var attachment_sprite: TextureRect = $HBoxContainer / AttachmentSprite
@onready var price_label: RichTextLabel = $HBoxContainer / VBoxContainer / PriceLabel
@onready var button: Button = $HBoxContainer / VBoxContainer / Button


func _ready() -> void :

	attachment_sprite.texture = load("res://weapons_system/attachment_sprite/%s.png" % attachment_type)


func refresh() -> void :
	if Game.current_chapter == 3:
		hide()
		return

	var attachment_dic: Dictionary = Game.weapon_current_stats.attachment_data
	var attachment_stats: Array = attachment_dic[attachment_type]

	if attachment_stats[0] <= 0:
		price_label.text = ""
		button.text = "UNOWNED"
		button.disabled = true
		attachment_sprite.self_modulate = Color(0, 0, 0, 1)
	elif attachment_stats[0] >= attachment_stats[1]:
		price_label.text = ""
		button.text = "MAX"
		button.disabled = true
		attachment_sprite.self_modulate = Color(1, 1, 1, 1)
	else:
		var price = attachment_stats[0] * 150
		button.text = "UPGRA"
		attachment_sprite.self_modulate = Color(1, 1, 1, 1)
		if price > Game.inventory_data.money:
			price_label.text = "[img=20]res://resources/UI/ice.png[/img][color=red]%d[/color]" % price
			button.disabled = true
		else:
			price_label.text = "[img=20]res://resources/UI/ice.png[/img][color=green]%d[/color]" % price
			button.disabled = false


func _on_button_focus_entered() -> void :
	self_modulate = Color(1, 1, 1, 1)
	show_description.emit(attachment_type)
	SoundManager.play_sfx("CursorMoveA")


func _on_button_focus_exited() -> void :
	self_modulate = Color(0.25, 0.25, 0.25, 1)


func _on_button_pressed() -> void :

	var attachment_dic: Dictionary = Game.weapon_current_stats.attachment_data
	var attachment_stats: Array = attachment_dic[attachment_type]
	var price = attachment_stats[0] * 150
	if Game.inventory_data.money < price or attachment_stats[0] >= attachment_stats[1]:
		return
	Game.inventory_data.money -= price
	attachment_stats[0] += 1
	b_pressed.emit()
	show_description.emit(attachment_type)
	SoundManager.play_sfx("BuyAmmo")



func _on_mouse_entered() -> void :
	button.grab_focus()
