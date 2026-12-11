extends RangedWeapon

func fire_bullet():
	super ()
	Game.shake_screen(8.0, 0.08)
	SoundManager.play_sfx("rifle_fire")
