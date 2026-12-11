
extends Node
class_name InventoryData

signal item_get(id)
signal money_changed(v)

const initial_items: Dictionary = {
    "body_of_plunder": 0,
    "matter_creation": 0,
    "power_of_maou": 0,
    "eye_of_insight": 0,
    "blessing_of_the_angel": 0,
    "law_of_time": 0,
    "heart_container": 0,
    "old_pendant": 0,
    "ring": 0
}

var items = initial_items.duplicate(true)

var unlimited_money_enabled: bool = false

# UNLIMITED MONEY
var money: = 0:
    set(v):
        money = maxi(v, 999999) if unlimited_money_enabled else v
        money_changed.emit(money)

func add_item(id: String) -> void:
    items[id] += 1
    item_get.emit(id)

func has_item(id: String) -> bool:
    return items[id] != 0

func remove_item(id: String) -> void:
    items[id] -= 1
    if items[id] < 0:
        items[id] = 0

func reset():
    items = initial_items.duplicate(true)
    money = 0

func get_monster_drop_count(id: String) -> int:
    if items == null:
        return 0
    return int(items.get(id, 0))

func consume_monster_drop(id: String, amount: int) -> bool:
    if amount <= 0:
        return true
    var cur := get_monster_drop_count(id)
    if cur < amount:
        return false
    items[id] = cur - amount
    return true
