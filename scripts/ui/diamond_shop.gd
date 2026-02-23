extends Control

@onready var total_diamonds_lbl = $Panel/TotalDiamondsLabel
@onready var btn_permanant_speed = $Panel/VBoxContainer/UpgSpeedBtn
@onready var btn_permanant_power = $Panel/VBoxContainer/UpgPowerBtn
@onready var close_btn = $Panel/CloseButton

signal closed

func _ready():
	btn_permanant_speed.pressed.connect(func(): _buy_upgrade("speed"))
	btn_permanant_power.pressed.connect(func(): _buy_upgrade("power"))
	close_btn.pressed.connect(_on_close)
	update_ui()

func update_ui():
	# For simplicity, we just use standard level stats here or maybe separate permanent multipliers
	# Let's just say a permanent start level boost
	total_diamonds_lbl.text = "Diamonds: " + str(GameManager.total_diamonds)
	btn_permanant_speed.text = "Speed Base Lv up (Cost: 1) - Current: " + str(GameManager.dig_speed_level)
	btn_permanant_power.text = "Power Base Lv up (Cost: 1) - Current: " + str(GameManager.dig_power_level)
	
	var can_afford = GameManager.total_diamonds >= 1
	btn_permanant_speed.disabled = not can_afford
	btn_permanant_power.disabled = not can_afford

func _buy_upgrade(type: String):
	if GameManager.total_diamonds >= 1:
		GameManager.total_diamonds -= 1
		if type == "speed":
			GameManager.dig_speed_level += 1
		elif type == "power":
			GameManager.dig_power_level += 1
		SaveManager.save_game()
		update_ui()

func _on_close():
	closed.emit()
	hide()
