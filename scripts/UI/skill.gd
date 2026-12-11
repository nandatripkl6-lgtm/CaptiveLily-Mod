extends PanelContainer

@export_enum("body_of_plunder", "matter_creation", "power_of_maou", "eye_of_insight", "blessing_of_the_angel", "law_of_time")
var skill_name: String = "body_of_plunder"

@onready var texture_rect: TextureRect = $TextureRect
@onready var color_rect: Sprite2D = $ColorRect

var tip_tscn = preload("res://UI/tip.tscn")
var tip
@export var content: String = ""

var can_read: bool
var mat: ShaderMaterial
@onready var label: Label = $Label



func _ready() -> void :
	Game.player_skill.skill_energy_update.connect(update_energy)
	mat = $TextureRect / ColorRect2.material
	texture_rect.texture = load("res://weapons_system/weapon_sprites/%s.png" % skill_name)
	update_energy()
	match skill_name:
		"matter_creation":
			label.text = "T"
		"power_of_maou":
			label.text = "Q"
		"law_of_time":
			label.text = "E"
		_:
			label.text = ""

func _process(delta: float) -> void :
	if get_tree().current_scene.name == "SafeRoom":
		visible = false
	else:
		visible = true if Game.inventory_data.items[skill_name] == 1 else false
	can_read = Game.UI.pause_menu.visible and visible


func update_energy():
	check_light_up(skill_name)
	match skill_name:
		"matter_creation":
			color_rect.scale.y = 1.0 - float(Game.player_skill.matter_creation_current_energy) / Game.player_skill.matter_creation_max_energy
		"power_of_maou":
			color_rect.scale.y = 1.0 - float(Game.player_skill.power_of_maou_current_energy) / Game.player_skill.power_of_maou_max_energy
		"blessing_of_the_angel":
			color_rect.scale.y = 1.0 - float(Game.player_skill.blessing_of_the_angel_current_energy) / Game.player_skill.blessing_of_the_angel_max_energy
		"law_of_time":
			color_rect.scale.y = 1.0 - float(Game.player_skill.law_of_time_current_energy) / Game.player_skill.law_of_time_max_energy
		_:
			color_rect.scale.y = 0.0

func check_light_up(name2):
	if name2 in ["matter_creation", "power_of_maou", "law_of_time", "blessing_of_the_angel"]:
		if Game.player_skill.check_if_max(name2):
			mat.set_shader_parameter("maxLineWidth", 3.0)
		else:
			mat.set_shader_parameter("maxLineWidth", 0.0)
	else:
		mat.set_shader_parameter("maxLineWidth", 0.0)


func set_tooltip():






	var title: String = ""
	var trigger: String = ""
	var effect: String = ""
	var description: String = ""
	match skill_name:
		"body_of_plunder":
			title = "[color=yellow]" + tr("BODY_OF_PLUNDER") + "[/color]\n"
			trigger = "[font_size=12]" + tr("PASSIVE_SKILL") + "[/font_size]\n"
			effect = "[font_size=12]" + tr("BODY_OF_PLUNDER_SPEC") + "[/font_size]\n"
			description = "[color=dim_gray][font_size=12]" + tr("BODY_OF_PLUNDER_DES") + "[/font_size][/color]"
		"eye_of_insight":
			title = "[color=yellow]" + tr("EYE_OF_INSIGHT") + "[/color]\n"
			trigger = "[font_size=12]" + tr("PASSIVE_SKILL") + "[/font_size]\n"
			effect = "[font_size=12]" + tr("EYE_OF_INSIGHT_SPEC") + "[/font_size]\n"
			description = "[color=dim_gray][font_size=12]" + tr("EYE_OF_INSIGHT_DES") + "[/font_size][/color]"
		"blessing_of_the_angel":
			title = "[color=yellow]" + tr("BLESSING_OF_THE_ANGEL") + "[/color]\n"
			trigger = "[font_size=12]" + tr("PASSIVE_SKILL") + "[/font_size]\n"
			effect = "[font_size=12]" + tr("BLESSING_OF_THE_ANGEL_SPEC") + "[/font_size]\n"
			description = "[color=dim_gray][font_size=12]" + tr("BLESSING_OF_THE_ANGEL_DES") + "[/font_size][/color]"
		"matter_creation":
			title = "[color=yellow]" + tr("MATTER_CREATION") + "[/color]\n"
			trigger = "[font_size=12]" + tr("ACTIVE_SKILL") + "[/font_size]\n"
			effect = "[font_size=12]" + tr("MATTER_CREATION_SPEC").format({"time": Game.player_skill.matter_creation_lasttime}) + "[/font_size]\n"
			description = "[color=dim_gray][font_size=12]" + tr("MATTER_CREATION_DES") + "[/font_size][/color]"
		"power_of_maou":
			title = "[color=yellow]" + tr("POWER_OF_MAOU") + "[/color]\n"
			trigger = "[font_size=12]" + tr("ACTIVE_SKILL") + "[/font_size]\n"
			effect = "[font_size=12]" + tr("POWER_OF_MAOU_SPEC").format({"time": Game.player_skill.power_of_maou_lasttime}) + "[/font_size]\n"
			description = "[color=dim_gray][font_size=12]" + tr("POWER_OF_MAOU_DES") + "[/font_size][/color]"
		"law_of_time":
			title = "[color=yellow]" + tr("LAW_OF_TIME") + "[/color]\n"
			trigger = "[font_size=12]" + tr("ACTIVE_SKILL") + "[/font_size]\n"
			effect = "[font_size=12]" + tr("LAW_OF_TIME_SPEC").format({"time": Game.player_skill.law_of_time_lasttime}) + "[/font_size]\n"
			description = "[color=dim_gray][font_size=12]" + tr("LAW_OF_TIME_DES") + "[/font_size][/color]"

	content = title + trigger + effect + description





func _on_texture_rect_mouse_entered() -> void :
	if not can_read:
		return
	set_tooltip()
	tip = tip_tscn.instantiate()
	tip.set_mouse_tip(content)
	add_child(tip)
	tip.show()


func _on_texture_rect_mouse_exited() -> void :
	if tip:
		tip.hide()
		tip.queue_free()
