extends Control


@onready var close_button: TextureButton = $PanelContainer / CloseButton

@onready var noa: HBoxContainer = $PanelContainer / MarginContainer / Noa
@onready var campfire: GridContainer = $PanelContainer / MarginContainer / Campfire
@onready var sui: HBoxContainer = $PanelContainer / MarginContainer / Sui
@onready var valette: HBoxContainer = $PanelContainer / MarginContainer / Valette
@onready var v_7_th: HBoxContainer = $PanelContainer / MarginContainer / V7th



@export_enum("Valette", "Sui", "Noa", "Campfire", "V7th")
var character_id: = ""



func _ready() -> void :
	Game.cursor.change_cursor(1)
	close_button.pressed.connect(close)
	match character_id:
		"Valette":
			valette.show()
		"Sui":
			sui.show()
		"Noa":
			noa.show()
		"Campfire":
			campfire.show()
		"V7th":
			v_7_th.show()

	for button: TextureButton in get_tree().get_nodes_in_group("RecollectionButton"):
		button.pressed.connect(react_to_button_pressed.bind(button.name))



func react_to_button_pressed(which_button: String) -> void :
	match which_button:
		"LiliFera":
			Dialogic.start("hscene", "h1a")
		"NoaFera":
			Dialogic.start("hscene", "h2a")
		"NoaHandjob":
			Dialogic.start("hscene", "h3a")
		"ValetteKunni":
			Dialogic.start("hscene", "h4a")
		"LiliSex":
			Dialogic.start("hscene", "h6a")
		"NoaBack":
			Dialogic.start("hscene", "h7a")
		"SuiSex":
			Dialogic.start("hscene", "h8a")
		"LilianeSex":
			Dialogic.start("hscene", "h9a")
		"LilianeHandjob":
			Dialogic.start("hscene", "h10a")
		"EvelynSex":
			Dialogic.start("hscene", "h11a")
		"SuiStand":
			Dialogic.start("hscene", "h12a")
		"LilianeStand":
			Dialogic.start("chapter3", "3-3-Lili")
		"EvelynFootjob":
			Dialogic.start("hscene", "h14a")
		"EvelynFera":
			Dialogic.start("gallary", "Evelyn1")
		"NoaSex":
			Dialogic.start("hscene", "h16a")
		"SuiFootjob":
			Dialogic.start("hscene", "h17a")
		"V7th":
			Dialogic.start("hscene", "h18a")
	Game.is_in_story = true
	queue_free()


func close():
	Game.cursor.check_weapon_cursor()
	queue_free()
