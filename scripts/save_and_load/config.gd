extends Node

var config = ConfigFile.new()
const SETTINGS_FILE_PATH = "user://settings.ini"





func _ready() -> void :
	if !FileAccess.file_exists(SETTINGS_FILE_PATH):
		config.set_value("Preference", "Language", 5)
		config.set_value("Preference", "SFX", 1.0)
		config.set_value("Preference", "BGM", 1.0)
		config.set_value("Preference", "Voice", 1.0)
		config.set_value("Preference", "Resolution", "FullScreen")

		config.set_value("SaveInfo", "IsGameCleared", false)
		config.set_value("SaveInfo", "ValetteChat", false)
		config.set_value("SaveInfo", "EvelynChat", false)
		config.set_value("SaveInfo", "NoaChat", false)
		config.set_value("SaveInfo", "SuiChat", false)
		config.set_value("SaveInfo", "V7thChat", false)
		config.save(SETTINGS_FILE_PATH)

	else:
		config.load(SETTINGS_FILE_PATH)


func ini_set_save_info(key: String, value):
	config.set_value("SaveInfo", key, value)
	config.save(SETTINGS_FILE_PATH)

func load_save_info():
	var save_info = {}
	for key in config.get_section_keys("SaveInfo"):
		save_info[key] = config.get_value("SaveInfo", key)
	return save_info


func ini_set_preference(key: String, value):
	config.set_value("Preference", key, value)
	config.save(SETTINGS_FILE_PATH)

func load_preference():
	var preference = {}
	for key in config.get_section_keys("Preference"):
		preference[key] = config.get_value("Preference", key)
	return preference
