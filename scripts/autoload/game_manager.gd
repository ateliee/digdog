extends Node

signal stamina_changed(new_value, max_value)
signal coins_changed(new_value)
signal depth_changed(new_value)
signal inventory_changed(current_size, max_size)
signal game_over

var max_stamina: int = 100
var current_stamina: int = 100:
	set(value):
		current_stamina = clamp(value, 0, max_stamina)
		stamina_changed.emit(current_stamina, max_stamina)
		if current_stamina <= 0:
			game_over.emit()

var max_inventory: int = 5
var current_inventory: Array = [] # Stores item ids

var coins: int = 0:
	set(value):
		coins = value
		coins_changed.emit(coins)

var current_depth: int = 0:
	set(value):
		current_depth = value
		depth_changed.emit(current_depth)

# Player Upgrades
var dig_speed_level: int = 1
var dig_power_level: int = 1
var move_speed_level: int = 1
var vision_range_level: int = 1

# Meta Progression
var total_diamonds: int = 0

func reset_run():
	current_stamina = max_stamina
	current_inventory.clear()
	current_depth = 0
	inventory_changed.emit(current_inventory.size(), max_inventory)
	
func add_item_to_inventory(item_id: String) -> bool:
	if current_inventory.size() < max_inventory:
		current_inventory.append(item_id)
		inventory_changed.emit(current_inventory.size(), max_inventory)
		return true
	return false

func sell_all_items():
	for item in current_inventory:
		coins += get_item_value(item)
	current_inventory.clear()
	inventory_changed.emit(current_inventory.size(), max_inventory)

func get_item_value(item_id: String) -> int:
	match item_id:
		"coal": return 10
		"copper": return 25
		"iron": return 50
		"diamond": return 500 # Diamonds are usually kept for meta-progression, but giving a value just in case
	return 0
