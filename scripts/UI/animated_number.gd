extends Label

var coins: int = 0
var fake_coins: int = 0:
	set(v):
		fake_coins = v
		text = str(fake_coins)

func _ready() -> void :
	Game.inventory_data.money_changed.connect(update_money)
	update_money(Game.inventory_data.money)

func update_money(v):
	coins = v
	coins_set()


func coins_set():
	var tween = get_tree().create_tween()
	tween.tween_property(self, "fake_coins", coins, 1.0)
