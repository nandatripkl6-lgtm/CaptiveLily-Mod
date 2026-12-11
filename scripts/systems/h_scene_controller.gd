extends Node2D
class_name HSceneController

@export var player: Player
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var semen_bar: TextureProgressBar = $CanvasLayer / Control / ProgressBar / Semen / SemenBar
@onready var love_bar: TextureProgressBar = $CanvasLayer / Control / ProgressBar / Love / LoveBar
@onready var semen_icon: TextureRect = $CanvasLayer / Control / ProgressBar / Semen / SemenIcon
@onready var love_icon: TextureRect = $CanvasLayer / Control / ProgressBar / Love / LoveIcon

@onready var semen: VBoxContainer = $CanvasLayer / Control / ProgressBar / Semen
@onready var love: VBoxContainer = $CanvasLayer / Control / ProgressBar / Love
@onready var rich_text_label: RichTextLabel = $CanvasLayer / Control / VBoxContainer / RichTextLabel
@onready var change_cloth: TextureButton = $CanvasLayer / Control / VBoxContainer / ChangeCloth

@onready var love_exceed: ColorRect = $CanvasLayer / Control / ProgressBar / Love / LoveBar / ColorRect

@onready var hsfx_player: AudioStreamPlayer = $HSFXPlayer
@onready var h_voice_player: AudioStreamPlayer = $HVoicePlayer

const SND_MASTER_CUM = preload("res://sound/hvoice/snd_master_cum.ogg")
const SND_MASTER_FAST = preload("res://sound/hvoice/snd_master_fast.ogg")
const SND_MASTER_SLOW = preload("res://sound/hvoice/snd_master_slow.ogg")
const SND_KUNNI_FAST = preload("res://sound/hvoice/snd_kunni_fast.ogg")
const SND_KUNNI_SLOW = preload("res://sound/hvoice/snd_kunni_slow.ogg")
const SND_MASTER_SLOWSLOW = preload("res://sound/hvoice/snd_master_slowslow.ogg")
const SND_MASTER_CLIMAX = preload("res://sound/hvoice/snd_master_climax.ogg")

enum PHASE{STOP, NORMAL, FAST, PAUSE, FINISHING}

var h_phase: = PHASE.STOP
var phase_before_pause: = PHASE.NORMAL
var index: = 0

var semen_climax_threshold: = 0.92
var love_climax_threshold: = 0.92
var slow_speed: = 0.03
var fast_speed: = 0.06

var slow_voice: AudioStream = null
var fast_voice: AudioStream = null
var slow_sfx: AudioStream = null
var fast_sfx: AudioStream = null
var finish_sound = []


var hvoice_slow_pos: = 0.0
var hvoice_fast_pos: = 0.0


var hsfx_slow_pos: = 0.0
var hsfx_fast_pos: = 0.0

@export var can_nake: = true


func h_scene_enter() -> void :
	SoundManager.play_bgm(null)
	match index:
		1:
			can_nake = false
			global_position = Vector2(1664, -1931)
			player.global_position = Vector2(1684, -1872)
			animation_player.play("H1")
			animation_player.stop()
		2:
			can_nake = true
			global_position = Vector2(3510, -956)
			player.global_position = Vector2(3501, -912)
			animation_player.play("H2")
			animation_player.stop()
		3:
			can_nake = true
			global_position = Vector2(3503, -965)
			player.global_position = Vector2(3501, -912)
			animation_player.play("H3")
			animation_player.stop()
		4:
			can_nake = true
			global_position = Vector2(52, -1021)
			player.global_position = Vector2(78, -1000)
			animation_player.play("H4")
			animation_player.stop()
		5:
			can_nake = true
			global_position = Vector2(162, -1023)
			player.global_position = Vector2(78, -1000)
			animation_player.play("H5")
			animation_player.stop()
		6:
			can_nake = false
			global_position = Vector2(1662, -1939)
			player.global_position = Vector2(1684, -1872)
			player.sprite_2d.flip_h = true
			animation_player.play("H6")
			animation_player.stop()
		7:
			can_nake = true
			global_position = Vector2(3502, -970)
			player.global_position = Vector2(3546, -916)
			animation_player.play("H7")
			animation_player.stop()
		8:
			can_nake = true
			global_position = Vector2(3514, -982)
			player.global_position = Vector2(3501, -912)
			animation_player.play("H8")
			animation_player.stop()
		9:
			can_nake = true
			global_position = Vector2(1658, -1941)
			player.global_position = Vector2(1684, -1872)
			animation_player.play("H9")
			animation_player.stop()
		10:
			can_nake = false
			global_position = Vector2(1694, -1917)
			player.global_position = Vector2(1684, -1872)
			animation_player.play("H10")
			animation_player.stop()
		11:
			can_nake = false
			global_position = Vector2(3497, -976)
			player.global_position = Vector2(3465, -912)
			animation_player.play("H11")
			animation_player.stop()
		12:
			can_nake = true
			global_position = Vector2(3590, -950)
			player.global_position = Vector2(3582, -912)
			animation_player.play("H12naked")
			animation_player.stop()
		13:
			can_nake = false
			global_position = Vector2(1748, -1909)
			player.global_position = Vector2(1785, -1871)
			player.sprite_2d.flip_h = true
			animation_player.play("H13")
			animation_player.stop()
		14:
			can_nake = true
			global_position = Vector2(3506, -965)
			player.global_position = Vector2(3508, -916)
			animation_player.play("H14")
			animation_player.stop()
		15:
			can_nake = false
			global_position = Vector2(3495, -948)
			player.global_position = Vector2(3508, -916)
			animation_player.play("H15")
			animation_player.stop()
		16:
			can_nake = true
			global_position = Vector2(3513, -982)
			player.global_position = Vector2(3508, -916)
			animation_player.play("H16")
			animation_player.stop()
		17:
			can_nake = true
			global_position = Vector2(3518, -960)
			player.global_position = Vector2(3508, -916)
			animation_player.play("H17")
			animation_player.stop()
		18:
			can_nake = true
			global_position = Vector2(3512, -968)
			player.global_position = Vector2(3508, -916)
			animation_player.play("H18")
			animation_player.stop()

	show()

	change_cloth.visible = can_nake

	Game.pause = true

	player.sprite_2d.hide()
	player.char_shadow.hide()

	h_phase = PHASE.STOP

	rich_text_label.text = "[img=24]res://resources/UI/icon/mouse_left_outline.png[/img]" + tr("LEFT_ACCELERATE") + "\n" + "[img=24]res://resources/UI/icon/mouse_right_outline.png[/img]" + tr("RIGHT_PAUSE")


func h_scene_start() -> void :
	if Dialogic.has_subsystem("Voice"):
		Dialogic.Voice.stop_audio()

	semen_bar.max_value = 1.0
	love_bar.max_value = 1.0
	semen_bar.value = 0.0
	love_bar.value = 0.0

	semen_climax_threshold = 0.92
	love_climax_threshold = 0.92
	slow_speed = 0.03
	fast_speed = 0.06
	love_exceed.hide()


	hvoice_slow_pos = 0.0
	hvoice_fast_pos = 0.0
	hsfx_slow_pos = 0.0
	hsfx_fast_pos = 0.0

	slow_voice = null
	fast_voice = null
	slow_sfx = null
	fast_sfx = null
	finish_sound.clear()
	match index:
		1:
			animation_player.play("H1")
			semen.show()
			slow_sfx = null
			fast_sfx = null
			slow_voice = load("res://sound/hvoice/h1slow.ogg")
			fast_voice = load("res://sound/hvoice/h1fast.ogg")
			finish_sound = [load("res://sound/hvoice/h1finish_a.ogg"), load("res://sound/hvoice/h1finish_b.ogg")]
		2:
			animation_player.play("H2")
			semen.show()
			slow_sfx = null
			fast_sfx = null
			slow_voice = load("res://sound/hvoice/h2slow.ogg")
			fast_voice = load("res://sound/hvoice/h2fast.ogg")
			finish_sound = [load("res://sound/hvoice/h2finish_a.ogg"), load("res://sound/hvoice/h2finish_b.ogg")]
		3:
			animation_player.play("H3")
			semen.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h3slow.ogg")
			fast_voice = load("res://sound/hvoice/h3fast.ogg")
			finish_sound = [load("res://sound/hvoice/h3finish_a.ogg"), load("res://sound/hvoice/h3finish_b.ogg")]
		4:
			animation_player.play("H4")
			love.show()
			slow_sfx = SND_KUNNI_SLOW
			fast_sfx = SND_KUNNI_FAST
			slow_voice = load("res://sound/hvoice/h4slow.ogg")
			fast_voice = load("res://sound/hvoice/h4fast.ogg")
			finish_sound = [load("res://sound/hvoice/h4finish_a.ogg"), load("res://sound/hvoice/h4finish_b.ogg")]
		5:
			animation_player.play("H5")

			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h5slow.ogg")
			fast_voice = load("res://sound/hvoice/h5fast.ogg")
			finish_sound = [load("res://sound/hvoice/h5finish_a.ogg"), load("res://sound/hvoice/h5finish_b.ogg")]
		6:
			animation_player.play("H6")

			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h6slow.ogg")
			fast_voice = load("res://sound/hvoice/h6fast.ogg")
			finish_sound = [load("res://sound/hvoice/h6finish_a.ogg"), load("res://sound/hvoice/h6finish_b.ogg")]
		7:
			animation_player.play("H7")

			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h11slow.ogg")
			fast_voice = load("res://sound/hvoice/h11fast.ogg")
			finish_sound = [load("res://sound/hvoice/h5finish_a.ogg"), load("res://sound/hvoice/h5finish_b.ogg")]
		8:
			animation_player.play("H8")

			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h8slow.ogg")
			fast_voice = load("res://sound/hvoice/h8fast.ogg")
			finish_sound = [load("res://sound/hvoice/h8finish_a.ogg"), load("res://sound/hvoice/h8finish_b.ogg")]
		9:
			animation_player.play("H9")
			semen.show()
			love.show()
			love_bar.max_value = 10.0
			love_climax_threshold = 10.0
			slow_sfx = SND_MASTER_SLOWSLOW
			fast_sfx = SND_MASTER_SLOW
			slow_voice = load("res://sound/hvoice/h9slow.ogg")
			fast_voice = load("res://sound/hvoice/h9fast.ogg")
			finish_sound = [load("res://sound/hvoice/h9finish_a.ogg"), load("res://sound/hvoice/h9finish_b.ogg")]
		10:
			animation_player.play("H10")
			semen.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h10slow.ogg")
			fast_voice = load("res://sound/hvoice/h10fast.ogg")
			finish_sound = [load("res://sound/hvoice/h10finish_a.ogg"), load("res://sound/hvoice/h10finish_b.ogg")]
		101:
			animation_player.play("H10")


			semen.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h10slow.ogg")
			fast_voice = load("res://sound/hvoice/h10fast.ogg")
			finish_sound = [load("res://sound/hvoice/h10finish_a.ogg"), load("res://sound/hvoice/h10finish_b.ogg")]
		11:
			animation_player.play("H11")
			semen.show()
			love.show()
			love_bar.max_value = 0.333
			love_climax_threshold = 0.307
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h11slow.ogg")
			fast_voice = load("res://sound/hvoice/h11fast.ogg")
			finish_sound = [load("res://sound/hvoice/h11finish_a.ogg"), load("res://sound/hvoice/h11finish_b.ogg")]
		111:
			animation_player.play("H11")
			semen_bar.value = 0.333
			love_bar.max_value = 0.333
			love_climax_threshold = 0.307
			semen.show()
			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h11slow.ogg")
			fast_voice = load("res://sound/hvoice/h11fast.ogg")
			finish_sound = [load("res://sound/hvoice/h11finish_a.ogg"), load("res://sound/hvoice/h11finish_b.ogg")]
		12:
			animation_player.play("H12naked")

			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h12slow.ogg")
			fast_voice = load("res://sound/hvoice/h12fast.ogg")
			finish_sound = [load("res://sound/hvoice/h12finish_a.ogg"), load("res://sound/hvoice/h12finish_b.ogg")]
		13:
			animation_player.play("H13")
			love_bar.max_value = 10.0
			love_climax_threshold = 10.0
			semen.show()
			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = null
			fast_voice = null
			finish_sound = []
		131:
			animation_player.play("H13")
			love_bar.max_value = 10.0
			love_climax_threshold = 10.0
			love_bar.value = 0.92
			semen.show()
			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = null
			fast_voice = null
			finish_sound = []
		132:
			animation_player.play("H13")
			love_bar.max_value = 10.0
			love_climax_threshold = 10.0
			love_bar.value = 0.92 * 2
			semen.show()
			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = null
			fast_voice = null
			finish_sound = []
		14:
			animation_player.play("H14")
			semen.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h14slow.ogg")
			fast_voice = load("res://sound/hvoice/h14fast.ogg")
			finish_sound = [load("res://sound/hvoice/h14finish_a.ogg"), load("res://sound/hvoice/h14finish_b.ogg")]
		15:
			animation_player.play("H15")
			semen.show()
			slow_sfx = null
			fast_sfx = null
			slow_voice = load("res://sound/hvoice/h15slow.ogg")
			fast_voice = load("res://sound/hvoice/h15fast.ogg")
			finish_sound = [load("res://sound/hvoice/h15finish_b.ogg")]
		16:
			animation_player.play("H16")
			love.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h5slow.ogg")
			fast_voice = load("res://sound/hvoice/h5fast.ogg")
			finish_sound = [load("res://sound/hvoice/h5finish_a.ogg"), load("res://sound/hvoice/h5finish_b.ogg")]
		17:
			animation_player.play("H17")
			semen.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h17slow.ogg")
			fast_voice = load("res://sound/hvoice/h17fast.ogg")
			finish_sound = [load("res://sound/hvoice/h17finish_a.ogg"), load("res://sound/hvoice/h17finish_b.ogg")]
		18:
			animation_player.play("H18")
			semen.show()
			slow_sfx = SND_MASTER_SLOW
			fast_sfx = SND_MASTER_FAST
			slow_voice = load("res://sound/hvoice/h6slow.ogg")
			fast_voice = load("res://sound/hvoice/h6fast.ogg")
			finish_sound = [load("res://sound/hvoice/h6finish_a.ogg"), load("res://sound/hvoice/h6finish_b.ogg")]


	canvas_layer.show()

	h_phase = PHASE.NORMAL
	phase_before_pause = PHASE.NORMAL
	await get_tree().create_timer(1.0).timeout
	Game.cursor.change_cursor(1)




func _process(delta: float) -> void :
	match h_phase:
		PHASE.STOP:
			return

		PHASE.NORMAL:
			semen_bar.value += slow_speed * delta
			love_bar.value += slow_speed * delta
			play_h_sfx(slow_sfx)
			play_h_voice(slow_voice)

		PHASE.FAST:
			semen_bar.value += fast_speed * delta
			love_bar.value += fast_speed * delta
			play_h_sfx(fast_sfx)
			play_h_voice(fast_voice)

		PHASE.PAUSE:
			return

		PHASE.FINISHING:
			return

	if semen_bar.value >= semen_climax_threshold or love_bar.value >= love_climax_threshold:
		h_scene_finish()



func _unhandled_input(event: InputEvent) -> void :
	if h_phase == PHASE.STOP or h_phase == PHASE.FINISHING:
		return

	if event.is_action_pressed("shoot") and h_phase == PHASE.NORMAL:
		animation_player.speed_scale = 1.73
		h_phase = PHASE.FAST

	if event.is_action_released("shoot") and h_phase == PHASE.FAST:
		animation_player.speed_scale = 1.0
		h_phase = PHASE.NORMAL

	if event.is_action_pressed("melee_attack"):
		if animation_player.is_playing():
			phase_before_pause = h_phase
			animation_player.pause()
			pause_h_audio()
			h_phase = PHASE.PAUSE
		else:
			animation_player.play()
			h_phase = phase_before_pause

			if h_phase == PHASE.FAST:
				animation_player.speed_scale = 1.73
			else:
				animation_player.speed_scale = 1.0

			resume_h_audio()



func h_scene_finish() -> void :
	h_phase = PHASE.FINISHING

	hsfx_player.stop()
	h_voice_player.stop()


	if semen_bar.value >= semen_climax_threshold:
		semen_icon.show()
	if love_bar.value >= love_climax_threshold:
		love_icon.show()


	animation_player.speed_scale = 1.0
	if animation_player.current_animation.ends_with("naked"):
		animation_player.play("H" + true_index(index) + "finishnaked")
	else:
		animation_player.play("H" + true_index(index) + "finish")
	if finish_sound.is_empty():
		await animation_player.animation_finished
		await get_tree().create_timer(2.0, false, false, false).timeout
	else:
		play_h_voice(finish_sound.pick_random())
		await h_voice_player.finished
		await get_tree().create_timer(2.0, false, false, false).timeout
	Dialogic.start("hscene", "h" + str(index) + "b")
	Game.is_in_story = true

	semen.hide()
	love.hide()
	semen_icon.hide()
	love_icon.hide()
	canvas_layer.hide()


func shoot_effct():
	play_h_sfx(SND_MASTER_CUM)
	Game.white_flash()

func climax_effct():
	play_h_sfx(SND_MASTER_CLIMAX)
	Game.white_flash()


func true_index(index2) -> String:
	if index2 == 101:
		return "10"
	if index2 == 111:
		return "11"
	if index2 in [131, 132]:
		return "13"
	else:
		return str(index2)



func h_scene_exit() -> void :
	h_phase = PHASE.STOP
	Game.pause = false

	if index != 15:
		player.sprite_2d.show()
		player.char_shadow.show()

	index = 0

	animation_player.stop()
	hsfx_player.stop()
	h_voice_player.stop()
	SoundManager.play_bgm(load("res://sound/bgm/bgm_saferoom.ogg"))
	hide()


func _on_texture_button_pressed() -> void :

	if not can_nake:
		return
	if h_phase != PHASE.NORMAL:
		return

	var cur_anim: String = animation_player.current_animation
	if cur_anim == "":
		return

	var cur_pos: float = animation_player.current_animation_position




	var target_anim: String
	if cur_anim.ends_with("naked"):
		target_anim = cur_anim.trim_suffix("naked")
	else:
		target_anim = cur_anim + "naked"


	if not animation_player.has_animation(target_anim):
		return


	animation_player.play(target_anim)
	animation_player.seek(cur_pos, true)


	h_phase = PHASE.NORMAL


func show_exceed(arg: bool):
	if arg:
		semen_bar.value = 0

		canvas_layer.show()
		semen.show()
		love.show()
		love_exceed.show()
	else:
		canvas_layer.hide()
		semen.hide()
		love.hide()
		love_exceed.hide()


func save_current_hvoice_pos() -> void :
	if not h_voice_player.playing or h_voice_player.stream == null:
		return

	if h_voice_player.stream == slow_voice:
		hvoice_slow_pos = h_voice_player.get_playback_position()
	elif h_voice_player.stream == fast_voice:
		hvoice_fast_pos = h_voice_player.get_playback_position()


func save_current_hsfx_pos() -> void :
	if not hsfx_player.playing or hsfx_player.stream == null:
		return

	if hsfx_player.stream == slow_sfx:
		hsfx_slow_pos = hsfx_player.get_playback_position()
	elif hsfx_player.stream == fast_sfx:
		hsfx_fast_pos = hsfx_player.get_playback_position()


func play_h_voice(stream: AudioStream) -> void :
	if stream == null:
		save_current_hvoice_pos()
		h_voice_player.stop()
		return

	if h_voice_player.stream == stream and h_voice_player.playing:
		return

	save_current_hvoice_pos()

	var pos: = 0.0
	if stream == slow_voice:
		pos = hvoice_slow_pos
	elif stream == fast_voice:
		pos = hvoice_fast_pos

	h_voice_player.stream = stream
	h_voice_player.play(pos)


func play_h_sfx(stream: AudioStream) -> void :
	if stream == null:
		save_current_hsfx_pos()
		hsfx_player.stop()
		return

	if hsfx_player.stream == stream and hsfx_player.playing:
		return

	save_current_hsfx_pos()

	var pos: = 0.0
	if stream == slow_sfx:
		pos = hsfx_slow_pos
	elif stream == fast_sfx:
		pos = hsfx_fast_pos

	hsfx_player.stream = stream
	hsfx_player.play(pos)


func pause_h_audio() -> void :
	save_current_hvoice_pos()
	save_current_hsfx_pos()
	h_voice_player.stop()
	hsfx_player.stop()


func resume_h_audio() -> void :
	match h_phase:
		PHASE.FAST:
			play_h_sfx(fast_sfx)
			play_h_voice(fast_voice)
		PHASE.NORMAL:
			play_h_sfx(slow_sfx)
			play_h_voice(slow_voice)


func _on_h_voice_player_finished() -> void :
	if h_voice_player.stream == slow_voice:
		hvoice_slow_pos = 0.0
	elif h_voice_player.stream == fast_voice:
		hvoice_fast_pos = 0.0


func _on_hsfx_player_finished() -> void :
	if hsfx_player.stream == slow_sfx:
		hsfx_slow_pos = 0.0
	elif hsfx_player.stream == fast_sfx:
		hsfx_fast_pos = 0.0
