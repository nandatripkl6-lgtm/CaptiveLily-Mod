extends Node
class_name PlayerStats


signal health_changed(current, max)
signal died

const MIN_MAX_HEALTH: int = 3
const MAX_MAX_HEALTH: int = 10

@export var max_health: int = 3:
    set(value):
        max_health = clampi(value, MIN_MAX_HEALTH, MAX_MAX_HEALTH)
        if health > effective_max_health:
            health = effective_max_health
        health_changed.emit(health, effective_max_health)

@export var health: int = 3:
    set(value):
        var previous_health: int = health
        health = clampi(value, 0, effective_max_health)
        health_changed.emit(health, effective_max_health)
        if previous_health > 0 and health == 0:
            died.emit()

var noa_bonus_max_health: int = 0

var effective_max_health: int:
    get:
        return mini(MAX_MAX_HEALTH, max_health + noa_bonus_max_health)

func add_noa_vitality_bonus(amount: int = 1) -> void:
    noa_bonus_max_health = mini(MAX_MAX_HEALTH - max_health, noa_bonus_max_health + maxi(0, amount))
    health = mini(effective_max_health, health + amount)
    health_changed.emit(health, effective_max_health)

func clear_noa_vitality_bonus() -> void:
    noa_bonus_max_health = 0
    health = mini(health, max_health)
    health_changed.emit(health, max_health)

var _heart_signal_connected: bool = false

func _ready() -> void :
    call_deferred("_connect_heart_container_signal")

func _connect_heart_container_signal() -> void :
    if _heart_signal_connected:
        return
    if Game != null and Game.inventory_data != null:
        if not Game.inventory_data.item_get.is_connected(_on_item_get_heart_container):
            Game.inventory_data.item_get.connect(_on_item_get_heart_container)
        _heart_signal_connected = true

func _on_item_get_heart_container(item_name: String) -> void :
    if item_name == "heart_container":
        max_health_increase(1)

func is_alive() -> bool:
    return health > 0


func take_damage() -> void :
    health -= 1


func heal(amount: int) -> void :
    health += amount


func full_heal() -> void :
    health = effective_max_health


func reset():
    noa_bonus_max_health = 0
    max_health = MIN_MAX_HEALTH
    health = MIN_MAX_HEALTH


func is_full_heal() -> bool:
    return health == effective_max_health


func max_health_increase(times: int = 1):
    var new_max: int = clampi(max_health + times, MIN_MAX_HEALTH, MAX_MAX_HEALTH)
    var gained: int = new_max - max_health
    if gained > 0:
        max_health = new_max
        health = mini(effective_max_health, health + gained)
        SoundManager.play_sfx("Heal")
        if Game != null and Game.inventory_data != null:
            Game.inventory_data.remove_item("heart_container")
            if times == 2:
                Game.inventory_data.remove_item("heart_container")
    full_heal()
