extends RangedWeapon

func fire_bullet():
	super ()
	Game.shake_screen(5.0, 0.05)
	SoundManager.play_sfx("SMG_fire")
