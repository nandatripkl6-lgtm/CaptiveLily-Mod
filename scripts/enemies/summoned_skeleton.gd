extends Enemy


func boss4_summon_skill():
	Game.effect_manager.spawn_boss_4_summoned_effect(global_position)
