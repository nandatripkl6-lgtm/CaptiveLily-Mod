extends HBoxContainer

@onready var pendant: TextureRect = $pendant
@onready var ring: TextureRect = $ring
@onready var heart: TextureRect = $heart
@onready var heart_2: TextureRect = $heart2
@onready var heart_3: TextureRect = $heart3


var tip
var tip_tscn = preload("res://UI/tip.tscn")

func refresh():
	pendant.visible = true if Game.inventory_data.items["old_pendant"] != 0 else false
	ring.visible = true if Game.inventory_data.items["ring"] != 0 else false
	heart.visible = true if Game.inventory_data.items["heart_container"] >= 1 else false
	heart_2.visible = true if Game.inventory_data.items["heart_container"] >= 2 else false
	heart_3.visible = true if Game.inventory_data.items["heart_container"] == 3 else false






func _on_pendant_mouse_entered() -> void :
	var content: String
	if Game.current_chapter == 4:
		content = "[color=yellow]" + tr("EVELYN_PENDANT") + "[/color]\n" + "[color=dim_gray][font_size=12]" + tr("EVELYN_PENDANT_DES") + "[/font_size][/color]"
	else:
		content = "[color=yellow]" + tr("OLD_PENDANT") + "[/color]\n" + "[color=dim_gray][font_size=12]" + tr("OLD_PENDANT_DES") + "[/font_size][/color]"
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()


func _on_pendant_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()



func _on_ring_mouse_entered() -> void :
	var content: String
	content = "[color=yellow]" + tr("LILIANE_RING") + "[/color]\n" + "[color=dim_gray][font_size=12]" + tr("LILIANE_RING_DES") + "[/font_size][/color]"
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()


func _on_ring_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()


func _on_heart_mouse_entered() -> void :
	var content: String
	content = "[color=yellow]" + tr("HEART_CONTAINER") + "[/color]\n" + "[color=dim_gray][font_size=12]" + tr("HEART_CONTAINER_DES") + "[/font_size][/color]"
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()


func _on_heart_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()


func _on_heart_2_mouse_entered() -> void :
	var content: String
	content = "[color=yellow]" + tr("HEART_CONTAINER") + "[/color]\n" + "[color=dim_gray][font_size=12]" + tr("HEART_CONTAINER_DES") + "[/font_size][/color]"
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()


func _on_heart_2_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()


func _on_heart_3_mouse_entered() -> void :
	var content: String
	content = "[color=yellow]" + tr("HEART_CONTAINER") + "[/color]\n" + "[color=dim_gray][font_size=12]" + tr("HEART_CONTAINER_DES") + "[/font_size][/color]"
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()



func _on_heart_3_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()
