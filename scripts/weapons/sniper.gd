extends RangedWeapon

func fire_bullet():
	super ()
	Game.shake_screen(20.0, 0.12)
	SoundManager.play_sfx("sniper_fire")
