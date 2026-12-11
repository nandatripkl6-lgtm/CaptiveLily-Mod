extends Interactable


func _ready() -> void :
	Game.event_bus.open_box_prop.connect(_play_ani)

func interact(option_id: String) -> void :
	print("BOXDBG interact ", option_id, " galeri=", Game.in_gallary_mode)
	print("BOXDBG koneksi ", Game.event_bus.open_box_prop.get_connections())
	if Game.in_gallary_mode:
		Game.UI.show_cg_gallery_panel()
	else:
		Game.event_bus.open_box_prop.emit(true)

func _play_ani(v: bool):
	if v:
		$AnimatedSprite2D.play("default")
		SoundManager.play_sfx("OpenBox")
	else:
		$AnimatedSprite2D.play_backwards("default")
		SoundManager.play_sfx("CloseBox")
