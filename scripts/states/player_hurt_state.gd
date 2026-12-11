

extends LimboState

var character: Player

var roll_invincible_id: = -1

func _enter() -> void :
    if Game != null and Game.cheat_god_mode:
        character = agent
        character.pending_damage = null
        dispatch("hurt_to_move")
        return
    character = agent
    character.cancel_reload()
    var dmg = character.pending_damage
    character.stats.take_damage()
    SoundManager.play_sfx("Damaged")
    Game.red_flash()
    if character.stats.health <= 0:
        dispatch("any_to_dead")
    else:
        var direction = Vector2.ZERO
        if dmg.source:
            direction = (character.global_position - dmg.source.global_position).normalized()
        character.velocity += direction * dmg.knockback

        if dmg.knockback < 150.0:
            character.animation_player.play("hurt_a")
            roll_invincible_id = agent.request_invincible("hurt")
            character.invincible_timer.start(0.5)
        else:

            character.animation_player.play("hurt_b")
            roll_invincible_id = agent.request_invincible("hurt")
            character.invincible_timer.start(2.5)
    character.pending_damage = null

func _update(delta: float) -> void :
    move_to_direction(delta)

    if not character.animation_player.is_playing():
        dispatch("hurt_to_move")


func move_to_direction(delta: float) -> void :
    agent.velocity.x = move_toward(agent.velocity.x, 0.0, agent.acceleration * delta)
    agent.velocity.y = move_toward(agent.velocity.y, 0.0, agent.acceleration * delta)
    agent.move_and_slide()


func _on_invincible_timer_timeout() -> void :
    agent.release_invincible(roll_invincible_id)
    roll_invincible_id = -1
