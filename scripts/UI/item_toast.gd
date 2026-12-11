extends HBoxContainer
class_name ItemToast

var item_name = ""

func _ready() -> void :
	var text: String = ""
	match TranslationServer.get_locale():
		"en":
			text = "Obtained [color=yellow]%s[/color]" % item_name
		"id":
			text = "Memperoleh [color=yellow]%s[/color]" % item_name
		"ja":
			text = "[color=yellow]%s[/color] を入手した" % item_name
		"zh_CN":
			text = "获得了 [color=yellow]%s[/color]" % item_name
		"zh_TW":
			text = "獲得了 [color=yellow]%s[/color]" % item_name
		"ko":
			text = "[color=yellow]%s[/color]를 획득했습니다" % item_name
	$RichTextLabel.text = text
	SoundManager.play_sfx("popup")
	await get_tree().create_timer(2.0).timeout
	var tween = get_tree().create_tween()
	tween.tween_property(self, "modulate:a", 0, 1)
	tween.tween_callback(self.queue_free)
