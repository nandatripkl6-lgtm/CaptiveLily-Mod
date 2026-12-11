extends RangedWeapon

func fire_bullet():
	super ()
	Game.shake_screen(30.0, 0.12)
	SoundManager.play_sfx("rpg")
