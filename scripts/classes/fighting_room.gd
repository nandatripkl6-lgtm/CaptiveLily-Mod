extends Area2D
class_name FightingRoom

@onready var fighting_room_gate: StaticBody2D = $FightingRoomGate
@onready var fighting_room_gate_2: StaticBody2D = $FightingRoomGate2
@onready var wave_controler: WaveController = $WaveControler
@onready var animation_player: AnimationPlayer = $AnimationPlayer



const UNDEAD = preload("res://enemies/undead.tscn")
const BAT = preload("res://enemies/bat.tscn")
const SPIDER = preload("res://enemies/spider.tscn")

const VIPER = preload("res://enemies/viper.tscn")
const ORC = preload("res://enemies/orc.tscn")
const RAT = preload("res://enemies/rat.tscn")
const ORC_WARRIOR = preload("res://enemies/orc_warrior.tscn")
const DEMON = preload("res://enemies/demon.tscn")

const GOBLIN = preload("res://enemies/goblin.tscn")
const ASSASSIN = preload("res://enemies/assassin.tscn")
const POT = preload("res://enemies/pot.tscn")
const MOOSE = preload("res://enemies/moose.tscn")
const SKELETON = preload("res://enemies/skeleton.tscn")


var drop: bool = true

@export var is_player_entered: = false:
	set(v):
		is_player_entered = v
		if is_player_entered and is_maou_entered:
			player_entered()

@export var is_maou_entered: = false:
	set(v):
		is_maou_entered = v
		if is_player_entered and is_maou_entered:
			player_entered()

func _ready() -> void :
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if Game.current_chapter == 3:
		is_maou_entered = true


func _on_body_entered(body: Node2D) -> void :
	if body is Player:
		is_player_entered = true
	if body is Maou:
		is_maou_entered = true


func _on_body_exited(body: Node2D) -> void :
	if body is Player:
		is_player_entered = false
	if body is Maou:
		is_maou_entered = false

func open_the_door(v: bool):
	fighting_room_gate.open_the_door(v)
	fighting_room_gate_2.open_the_door(v)

func player_entered():
	body_entered.disconnect(_on_body_entered)
	body_exited.disconnect(_on_body_exited)

	var bool1 = Game.current_chapter == 3 and Game.current_level == 8
	var bool2 = Game.current_chapter == 4 and Game.current_level == 9
	if not (bool1 or bool2):
		open_the_door(false)

	match Game.current_chapter:
		1:
			match Game.current_level:
				9:
					wave_controler.simple_enemies = [UNDEAD]
					wave_controler.wave_strength = [60]
					wave_controler.start_wave(0)
					drop = false
				8:
					wave_controler.simple_enemies = [UNDEAD, BAT]
					wave_controler.wave_strength = [100, 100, 100]
					wave_controler.start_wave(0)
				7:
					wave_controler.simple_enemies = [UNDEAD, BAT]
					wave_controler.wave_strength = [100, 110, 110, 110]
					wave_controler.start_wave(0)
				6:
					$Boss1BirthAnime.play("default")
					SoundManager.play_bgm(load("res://sound/bgm/boss1.ogg"))
					await $Boss1BirthAnime.animation_finished
					var boss1 = load("res://enemies/sword_skeleton.tscn").instantiate()
					add_child(boss1)
					boss1.died.connect(_battle_finish)
					$Boss1BirthAnime.hide()
					Game.is_in_battle = true

				5:
					wave_controler.simple_enemies = [UNDEAD, BAT, SPIDER]
					wave_controler.wave_strength = [110, 120, 120, 120, 120, 130]
					wave_controler.start_wave(0)
				4:
					wave_controler.simple_enemies = [UNDEAD, BAT, SPIDER]
					wave_controler.wave_strength = [130, 130, 130, 140, 140, 140, 140]
					wave_controler.start_wave(0)
				3:
					drop = false
					animation_player.play("7th_birth")
					SoundManager.play_bgm(load("res://sound/bgm/7th.ogg"))
					Game.shake_screen(60, 0.15)
					await animation_player.animation_finished
					var v_7th = load("res://enemies/7_th.tscn").instantiate()
					add_child(v_7th)
					Game.is_in_battle = true
		2:
			match Game.current_level:
				9:
					wave_controler.simple_enemies = [UNDEAD]
					wave_controler.wave_strength = [60]
					wave_controler.start_wave(0)
					drop = false
				8:
					wave_controler.simple_enemies = [VIPER, ORC, RAT]
					wave_controler.wave_strength = [150, 150, 150]
					wave_controler.start_wave(0)
				7:
					wave_controler.simple_enemies = [VIPER, ORC, RAT]
					wave_controler.wave_strength = [150, 160, 160, 160]
					wave_controler.start_wave(0)
				6:
					$OtherBossBirth.show()
					$OtherBossBirth.play("default")
					SoundManager.play_bgm(load("res://sound/bgm/boss1.ogg"))
					await $OtherBossBirth.animation_finished
					var boss1 = load("res://enemies/orc_mage.tscn").instantiate()
					call_deferred("add_child", boss1)
					boss1.died.connect(_battle_finish)
					$OtherBossBirth.hide()
					Game.is_in_battle = true
				5:
					wave_controler.simple_enemies = [ORC, RAT, ORC_WARRIOR]
					wave_controler.wave_strength = [160, 170, 170, 170, 170, 180]
					wave_controler.start_wave(0)
				4:
					wave_controler.simple_enemies = [ORC, RAT, ORC_WARRIOR]
					wave_controler.wave_strength = [180, 180, 180, 190, 190, 190, 190]
					wave_controler.start_wave(0)
				3:
					$OtherBossBirth.show()
					$OtherBossBirth.play("default")
					SoundManager.play_bgm(load("res://sound/bgm/boss1.ogg"))
					await $OtherBossBirth.animation_finished
					var boss1 = load("res://enemies/elemental_boss.tscn").instantiate()
					call_deferred("add_child", boss1)
					boss1.died.connect(_battle_finish)
					$OtherBossBirth.hide()
					Game.is_in_battle = true
				2:
					wave_controler.simple_enemies = [RAT, ORC_WARRIOR, DEMON]
					wave_controler.wave_strength = [200, 200, 200, 200, 210, 210, 210, 210, 220]
					wave_controler.start_wave(0)
				1:
					drop = false
					if not Game.dialogue_manager.has_seen("2-boss1"):
						Game.is_in_story = true
						Dialogic.start("chapter2", "2-boss1")
						Game.dialogue_manager.mark_seen("2-boss1")
					else:
						_3rd_start()
		3:
			match Game.current_level:
				9:
					wave_controler.simple_enemies = [UNDEAD]
					wave_controler.wave_strength = [60]
					wave_controler.start_wave(0)
					drop = false
				8:
					drop = false
					Game.is_in_story = true
					Dialogic.start("chapter3", "3-8-Lili")
				7:
					wave_controler.simple_enemies = [GOBLIN, ASSASSIN, POT]
					wave_controler.wave_strength = [220, 220, 220, 230]
					wave_controler.start_wave(0)
				6:
					$OtherBossBirth.show()
					$OtherBossBirth.play("default")
					SoundManager.play_bgm(load("res://sound/bgm/boss1.ogg"))
					await $OtherBossBirth.animation_finished
					var boss1 = load("res://enemies/stone_golem.tscn").instantiate()
					call_deferred("add_child", boss1)
					boss1.died.connect(_battle_finish)
					$OtherBossBirth.hide()
					Game.is_in_battle = true
				5:
					wave_controler.simple_enemies = [ASSASSIN, POT, MOOSE]
					wave_controler.wave_strength = [230, 230, 230, 240, 240, 240]
					wave_controler.start_wave(0)
				4:
					wave_controler.simple_enemies = [ASSASSIN, POT, MOOSE]
					wave_controler.wave_strength = [240, 250, 250, 250, 250, 260, 260]
					wave_controler.start_wave(0)
				3:
					$OtherBossBirth.show()
					$OtherBossBirth.play("default")
					SoundManager.play_bgm(load("res://sound/bgm/boss1.ogg"))
					await $OtherBossBirth.animation_finished
					var boss1 = load("res://enemies/mage_skeleton.tscn").instantiate()
					call_deferred("add_child", boss1)
					boss1.died.connect(_battle_finish)
					$OtherBossBirth.hide()
					Game.is_in_battle = true
				2:
					wave_controler.simple_enemies = [POT, MOOSE, SKELETON]
					wave_controler.wave_strength = [260, 260, 270, 270, 270, 270, 280, 280, 280]
					wave_controler.start_wave(0)
				1:
					drop = false

					if not Game.dialogue_manager.has_seen("3-boss1"):
						Game.is_in_story = true
						Dialogic.start("chapter3", "3-boss1")
						Game.dialogue_manager.mark_seen("3-boss1")
					else:
						_1st_start()
		4:
			match Game.current_level:
				3:
					wave_controler.simple_enemies = [UNDEAD, BAT, SPIDER]
					wave_controler.wave_strength = [280, 290, 290, 290, 290, 300, 300, 300]
					wave_controler.start_wave(0)
					drop = false
				2:
					wave_controler.simple_enemies = [UNDEAD, BAT, SPIDER]
					wave_controler.wave_strength = [300, 310, 310, 310, 310, 320, 320, 320, 320]
					wave_controler.start_wave(0)
					drop = false
				1:
					drop = false
					animation_player.play("7th_birth")
					SoundManager.play_bgm(load("res://sound/bgm/7th.ogg"))
					Game.shake_screen(60, 0.15)
					await animation_player.animation_finished
					var v_7th = load("res://enemies/7_th.tscn").instantiate()
					add_child(v_7th)
					v_7th.died.connect(_battle_finish)
					Game.is_in_battle = true


func _3rd_start():
	SoundManager.play_bgm(load("res://sound/bgm/3rd.ogg"))
	var boss1 = load("res://enemies/3_rd.tscn").instantiate()
	call_deferred("add_child", boss1)
	boss1.died.connect(_battle_finish)
	$"3rdBirth".hide()
	Game.is_in_battle = true

func _1st_start():
	SoundManager.play_bgm(load("res://sound/bgm/1st.ogg"))
	var boss1 = load("res://enemies/1_st.tscn").instantiate()
	call_deferred("add_child", boss1)
	boss1.died.connect(_battle_finish)
	$pre1st.hide()
	Game.is_in_battle = true


func _battle_finish():
	Game.is_in_battle = false
	if Game.current_level == 1:
		return
	generate_treasure_box(drop)
	open_the_door(true)
	var summon = get_tree().get_nodes_in_group("Boss2Summon")
	for i in summon:
		i.queue_free()
	await get_tree().process_frame
	var mana_list = get_tree().get_nodes_in_group("mana")
	for mana in mana_list:
		mana.start_auto_collect()



func generate_treasure_box(drop2: bool):
	if drop2:
		var box = load("res://scenes/treasure_box.tscn").instantiate()
		call_deferred("add_child", box)
