extends Control

@onready var sell_btn = $Panel/VBoxContainer/SellButton
@onready var heal_btn = $Panel/VBoxContainer/HealButton
@onready var upg_speed_btn = $Panel/VBoxContainer/UpgSpeedButton
@onready var upg_power_btn = $Panel/VBoxContainer/UpgPowerButton
@onready var upg_move_btn = $Panel/VBoxContainer/UpgMoveButton
@onready var upg_vision_btn = $Panel/VBoxContainer/UpgVisionButton
@onready var close_btn = $Panel/CloseButton

@onready var coins_label = $Panel/CoinsLabel
@onready var inv_label = $Panel/InvLabel

signal shop_closed

func _ready():
	sell_btn.pressed.connect(_on_sell)
	heal_btn.pressed.connect(_on_heal)
	upg_speed_btn.pressed.connect(func(): _on_upgrade("speed"))
	upg_power_btn.pressed.connect(func(): _on_upgrade("power"))
	upg_move_btn.pressed.connect(func(): _on_upgrade("move"))
	upg_vision_btn.pressed.connect(func(): _on_upgrade("vision"))
	close_btn.pressed.connect(_on_close)
	update_ui()

func update_ui():
	coins_label.text = "Coins: " + str(GameManager.coins)
	inv_label.text = "Inventory: " + str(GameManager.current_inventory.size()) + "/" + str(GameManager.max_inventory)
	
	sell_btn.disabled = GameManager.current_inventory.is_empty()
	heal_btn.disabled = GameManager.coins < 10 or GameManager.current_stamina >= GameManager.max_stamina
	
	upg_speed_btn.text = "Speed Lv" + str(GameManager.dig_speed_level) + " (" + str(get_upg_cost("speed")) + " C)"
	upg_speed_btn.disabled = GameManager.coins < get_upg_cost("speed")
	
	upg_power_btn.text = "Power Lv" + str(GameManager.dig_power_level) + " (" + str(get_upg_cost("power")) + " C)"
	upg_power_btn.disabled = GameManager.coins < get_upg_cost("power")
	
	upg_move_btn.text = "Move Lv" + str(GameManager.move_speed_level) + " (" + str(get_upg_cost("move")) + " C)"
	upg_move_btn.disabled = GameManager.coins < get_upg_cost("move")
	
	upg_vision_btn.text = "Vision Lv" + str(GameManager.vision_range_level) + " (" + str(get_upg_cost("vision")) + " C)"
	upg_vision_btn.disabled = GameManager.coins < get_upg_cost("vision")

func get_upg_cost(type: String) -> int:
	match type:
		"speed": return 50 * GameManager.dig_speed_level
		"power": return 100 * GameManager.dig_power_level
		"move": return 50 * GameManager.move_speed_level
		"vision": return 75 * GameManager.vision_range_level
	return 9999

func _on_sell():
	GameManager.sell_all_items()
	update_ui()

func _on_heal():
	if GameManager.coins >= 10:
		GameManager.coins -= 10
		GameManager.current_stamina = GameManager.max_stamina
	update_ui()

func _on_upgrade(type: String):
	var cost = get_upg_cost(type)
	if GameManager.coins >= cost:
		GameManager.coins -= cost
		match type:
			"speed": GameManager.dig_speed_level += 1
			"power": GameManager.dig_power_level += 1
			"move": GameManager.move_speed_level += 1
			"vision": GameManager.vision_range_level += 1
		SaveManager.save_game()
	update_ui()

func _on_close():
	shop_closed.emit()
	hide()
